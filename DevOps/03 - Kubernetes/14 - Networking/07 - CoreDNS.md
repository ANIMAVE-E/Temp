# CoreDNS

*Kubernetes › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-coredns

Harsh ran the Kubernetes platform at an edtech company in Pune. The cluster was built with kubeadm on 60 virtual machines in a colocation data centre, and it carried everything from the mobile app API to the exam engine. Once a year came results day: about 4 lakh students refreshing the same page within minutes of 11 AM.

At 11:02 AM the alerts started. Around 3% of API requests were failing with `could not resolve host`. The app Pods were healthy. The database was healthy. The problem was the two CoreDNS Pods, still on their install day defaults, being OOMKilled again and again, 14 restarts in 40 minutes. Every restart meant a few seconds where half the cluster could not resolve any name. On top of that, the results database lived on a company name, `results-db.campus.internal`, that Pods had never been able to resolve, so the team had hardcoded its IP. Nobody in the war room knew how to read the CoreDNS config. By the end of this lesson, you will.

![Map of this topic. At the top is CoreDNS. Below it are six parts: the Corefile, its blocks and plugins. Debugging with logs, health and metrics. How it runs, as Pods behind the kube-dns Service. Scaling it with replicas and a node cache. Custom zones for company names. And interview questions, what they really ask.](../images/kubernetes-coredns/1796029086938-576307446.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CoreDNS Is

> 💡 **In one line**
> 
> CoreDNS is a small, fast DNS server written in Go that is built from plugins and configured by one file called the Corefile; in Kubernetes it runs as Pods that watch the API and answer every cluster name.

CoreDNS replaced the older kube-dns as the default cluster DNS years ago and graduated in the CNCF in 2019. kubeadm, Amazon EKS and Azure AKS all install it by default. Outside Kubernetes it is a normal DNS server too, which is why it can forward, cache, rewrite and serve zone files.

The key idea is that CoreDNS does almost nothing by itself. Every feature, from answering Service names to caching to exposing metrics, is a **plugin**. You turn features on by listing plugins in the Corefile.

---

## 2. How CoreDNS Runs in a Cluster

On a kubeadm cluster, CoreDNS is four ordinary objects in `kube-system`:

- **Deployment coredns:** usually 2 replicas, label `k8s-app=kube-dns`.
- **ConfigMap coredns:** holds the Corefile, mounted into the Pods as a file.
- **Service kube-dns:** the stable ClusterIP that every Pod's resolv.conf points at.
- **ServiceAccount and ClusterRole:** let CoreDNS list and watch Services, EndpointSlices and namespaces.

```bash
kubectl -n kube-system get pods -l k8s-app=kube-dns -o wide
kubectl -n kube-system get deploy coredns -o jsonpath='{.spec.template.spec.containers[0].resources}'
```

```plaintext
NAME                       READY   STATUS    RESTARTS      AGE    IP             NODE        NOMINATED NODE   READINESS GATES
coredns-7c65d6cfc9-4xk2p   1/1     Running   7 (3m ago)    418d   10.244.11.7    worker-14   <none>           <none>
coredns-7c65d6cfc9-rq8lm   1/1     Running   7 (90s ago)   418d   10.244.37.12   worker-41   <none>           <none>

{"limits":{"memory":"170Mi"},"requests":{"cpu":"100m","memory":"70Mi"}}
```

*What Harsh saw at 11:05 AM on results day. The restart counts are climbing and the memory limit is the kubeadm default of 170Mi.*

---

## 3. Reading the Corefile

Open it with `kubectl -n kube-system get configmap coredns -o yaml`. A typical kubeadm Corefile looks like this; your version may add a few small extras.

```plaintext
.:53 {
    errors
    health {
       lameduck 5s
    }
    ready
    kubernetes cluster.local in-addr.arpa ip6.arpa {
       pods insecure
       fallthrough in-addr.arpa ip6.arpa
       ttl 30
    }
    prometheus :9153
    forward . /etc/resolv.conf {
       max_concurrent 1000
    }
    cache 30
    loop
    reload
    loadbalance
}
```

*`.:53` starts a server block for the root zone, meaning every name, on port 53.*

| Plugin | What it does | Why it matters |
|---|---|---|
| errors | Logs errors to stdout | First place to look when lookups fail |
| health / ready | HTTP on 8080 /health and 8181 /ready | Used by the liveness and readiness probes |
| kubernetes | Answers cluster.local and reverse lookups from API data | The heart of cluster DNS |
| prometheus | Metrics on port 9153 | Query rate, errors, cache hits, latency |
| forward | Sends other names to upstream servers | Here it reuses the node's /etc/resolv.conf |
| cache 30 | Caches answers for up to 30 seconds | Cuts upstream traffic and latency |
| loop | Stops if it detects a forwarding loop | Prevents a crash loop eating CPU |
| reload | Reloads the Corefile when the ConfigMap changes | No restart needed for config edits |
| loadbalance | Shuffles the order of A records | Spreads clients across multiple IPs |

Inside the kubernetes block, `pods insecure` enables Pod records like `10-244-1-5.ns.pod.cluster.local`, `fallthrough` passes unanswered reverse lookups to the next plugin, and `ttl 30` sets the TTL on answers.

---

## 4. The Path of One Query

Here is a detail that surprises people. The order of plugins in the Corefile does not decide the order they run. That order is fixed when CoreDNS is compiled, in a file called `plugin.cfg`. So `cache` always runs before `kubernetes` and `forward`, wherever you write it.

![Plugin chain for one query, in two rows. Top row: a query on port 53 from a Pod goes to the cache plugin, highlighted in yellow, where a hit returns at once. On a miss it reaches the kubernetes plugin, which answers cluster.local names. Bottom row: names outside that zone go to the forward plugin, which asks the upstream resolver, shown as the final outcome, and the answer is cached on the way back.](../images/kubernetes-coredns/1796029088025-937793444.png)

*Every query walks the same chain. Most of the time the cache answers before anything else runs.*

This is also why caching matters so much for load. On Harsh's cluster, about 70% of queries were cache hits on a normal day. During the results spike, cache memory grew with the number of unique names, which is exactly what pushed the Pods past their 170Mi limit.

---

## 5. Custom Zones: Forwarding Company Names

Pods could not resolve `results-db.campus.internal` because the nodes forwarded to a public resolver, which has never heard of the company zone. The fix is a second server block, often called a stub domain, that sends only that zone to the company DNS servers.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: coredns
  namespace: kube-system
data:
  Corefile: |
    .:53 {
        errors
        health {
           lameduck 5s
        }
        ready
        kubernetes cluster.local in-addr.arpa ip6.arpa {
           pods insecure
           fallthrough in-addr.arpa ip6.arpa
           ttl 30
        }
        prometheus :9153
        forward . /etc/resolv.conf {
           max_concurrent 1000
        }
        cache 30
        loop
        reload
        loadbalance
    }
    campus.internal:53 {
        errors
        cache 30
        forward . 10.20.0.53 10.20.0.54
    }
```

*The original block stays as it was. The new block handles only names ending in campus.internal.*

![How CoreDNS picks a server block. A query reaches CoreDNS from any Pod. CoreDNS picks the server block whose zone is the longest match for the name, highlighted in yellow. Three outcomes: cluster.local names are answered by the kubernetes plugin, shown as the final outcome. campus.internal names are forwarded to the company DNS server at 10.20.0.53. Everything else is forwarded to the node's upstream resolver.](../images/kubernetes-coredns/1796029088867-869061439.png)

*The most specific zone wins, so company names never reach the public resolver.*

```bash
kubectl apply -f coredns-configmap.yaml
kubectl -n kube-system logs -l k8s-app=kube-dns --since=2m | grep -i reload
```

*The reload plugin checks the file every 30 seconds or so, with some jitter, so give it up to a minute.*

```plaintext
[INFO] Reloading
[INFO] plugin/reload: Running configuration SHA512 = 439b1d0827beb62cde6023f1f04397dc22eacc53f886bbb93eba3db921b569f808317fb7a5dfccfe0f99b93cca097bec0f4696b32466b7d79bce49ded7359017
[INFO] Reloading complete
```

> **Note**
> 
> On managed clusters, check the provider's rules before editing the coredns ConfigMap. AKS overwrites edits to it and reads custom config from a ConfigMap named `coredns-custom`, and the EKS CoreDNS add on can overwrite manual edits unless you pass changes through its configuration values.

---

## 6. Watching and Debugging CoreDNS

Start with logs and resource usage, then go to metrics.

```bash
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=20
kubectl -n kube-system top pods -l k8s-app=kube-dns
kubectl -n kube-system describe pod coredns-7c65d6cfc9-4xk2p | grep -A3 'Last State'
```

```plaintext
[ERROR] plugin/errors: 2 otp.smsprovider.in. A: read udp 10.244.11.7:52114->1.1.1.1:53: i/o timeout

NAME                       CPU(cores)   MEMORY(bytes)
coredns-7c65d6cfc9-4xk2p   612m         166Mi
coredns-7c65d6cfc9-rq8lm   587m         158Mi

    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Tue, 24 Nov 2026 10:58:41 +0530
```

*From Harsh's cluster during the incident. Memory sits just under the 170Mi limit, and the last restart was an OOM kill.*

For numbers over time, read the metrics on port 9153. In production Prometheus scrapes them; for a quick look you can port forward.

```bash
kubectl -n kube-system port-forward deploy/coredns 9153:9153
curl -s localhost:9153/metrics | grep -E '^coredns_dns_responses_total'
```

*Run the port forward in one terminal and curl in another.*

```plaintext
coredns_dns_responses_total{plugin="kubernetes",rcode="NOERROR",server="dns://:53",view="",zone="."} 1.820441e+06
coredns_dns_responses_total{plugin="kubernetes",rcode="NXDOMAIN",server="dns://:53",view="",zone="."} 3.12877e+06
coredns_dns_responses_total{plugin="forward",rcode="SERVFAIL",server="dns://:53",view="",zone="."} 41208
```

Watch four things: `coredns_dns_requests_total` for load, `coredns_dns_responses_total` by rcode for NXDOMAIN and SERVFAIL, `coredns_cache_hits_total` for cache health, and `coredns_dns_request_duration_seconds` for latency. A big NXDOMAIN share usually means the ndots search list problem from the previous topic. To see individual queries, add the `log` plugin to the Corefile for a few minutes, then remove it, because it logs every single query.

---

## 7. Scaling CoreDNS

| Option | What it does | When to use it |
|---|---|---|
| More replicas | Spreads queries across more Pods | Load grows with nodes and Pods |
| Higher memory limit | Room for a bigger cache under load | OOMKilled restarts during spikes |
| cluster-proportional-autoscaler | Sets replicas from node and core counts | Clusters that grow and shrink |
| NodeLocal DNSCache | A caching agent on every node, at 169.254.20.10 by default | Large clusters, heavy DNS traffic |
| PodDisruptionBudget | Keeps a minimum number running during drains | Any production cluster |

The cluster-proportional-autoscaler reads its rules from a ConfigMap. With the linear mode, replicas are the larger of nodes divided by `nodesPerReplica` and cores divided by `coresPerReplica`, rounded up.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: dns-autoscaler
  namespace: kube-system
data:
  linear: '{"coresPerReplica":256,"nodesPerReplica":10,"min":3,"preventSinglePointFailure":true}'
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: coredns
  namespace: kube-system
spec:
  minAvailable: 2
  selector:
    matchLabels:
      k8s-app: kube-dns
```

*With 60 nodes of 8 cores each: 60 / 10 = 6 and 480 / 256 = 2, so the autoscaler sets 6 replicas.*

---

## 8. Harsh's Results Day, Fixed Properly

After the incident, Harsh wrote down the fix as a runbook and did all of it a week later, in a quiet window.

1. **Raise memory:** `kubectl -n kube-system set resources deploy coredns -c coredns --requests=cpu=200m,memory=128Mi --limits=memory=512Mi`.
2. **Scale with the cluster:** deploy the cluster-proportional-autoscaler with the ConfigMap from section 7, giving 6 replicas.
3. **Protect during drains:** apply the PodDisruptionBudget so node maintenance never leaves fewer than 2 running.
4. **Add the company zone:** apply the campus.internal server block, then remove the hardcoded database IP from the app config.
5. **Alert on it:** add Prometheus alerts for SERVFAIL rate, CoreDNS restarts and p99 request duration.
6. **Load test:** replay results day traffic in staging and watch memory stay under 60% of the limit.

The next results day, traffic was 15% higher. CoreDNS ran 6 Pods at about 220Mi each, there were zero restarts, and SERVFAIL stayed under 0.01%. When the results database moved to a new server, nobody touched an app config; the company DNS record changed and Pods followed.

> 💡 **What changed**
> 
> CoreDNS was never broken. It was running with install day settings on a cluster that had grown ten times. Treating cluster DNS as a production service, with sizing, alerts and config in Git, is what made results day boring.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: plugin order is fixed at build time in plugin.cfg, not by the order in the Corefile.
- Reality: the reload plugin picks up ConfigMap changes without restarting the Pods.
- Reality: two replicas is a starting point, not a size for every cluster.
- Reality: company zones belong in their own server block with their own forward.

**❌ Cons**

- Myth: moving cache to the top of the Corefile makes it run first.
- Myth: every Corefile edit needs a rollout restart of CoreDNS.
- Myth: the default two CoreDNS Pods are enough for any cluster.
- Myth: you must change every node's resolver to reach a company domain.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving default memory limits on a big cluster | OOMKilled during traffic spikes | Size from metrics and load tests |
| Forwarding to a node resolver that points back at CoreDNS | The loop plugin detects it and CoreDNS stops | Forward to real upstream servers |
| Leaving the log plugin on in production | Huge log volume and extra CPU | Enable it for minutes while debugging |
| Editing the coredns ConfigMap on AKS | Changes are overwritten | Use the coredns-custom ConfigMap |
| Typos in the Corefile | The reload is rejected and the old config keeps running | Check logs for errors after every change |

---

## 10. Interview Questions on This Topic

CoreDNS questions come up in Kubernetes admin and SRE interviews, usually right after a cluster DNS question.

| Question | What a strong answer includes |
|---|---|
| Where is CoreDNS configured? | The Corefile in the coredns ConfigMap in kube-system |
| Which plugin answers Service names? | kubernetes, which watches Services and EndpointSlices |
| How do you resolve a company domain from Pods? | A separate server block with forward to company DNS |
| Does plugin order in the Corefile matter? | No, execution order comes from plugin.cfg |
| CoreDNS restarts under load. What do you do? | Check OOMKilled, raise memory, scale replicas, add NodeLocal DNSCache |

#### A weak answer and a strong one

> CoreDNS is the DNS of Kubernetes. If it has problems I restart the Pods.

> CoreDNS runs as a Deployment behind the kube-dns Service and is configured by the Corefile in a ConfigMap. The kubernetes plugin answers cluster.local from API data, cache sits in front, and forward sends the rest upstream. On a 60 node cluster our two default Pods were OOMKilled on a traffic spike, so we raised the memory limit, used the proportional autoscaler for 6 replicas, added a PDB and a stub domain for our company zone, and alerted on SERVFAIL.

The strong answer shows how CoreDNS is built, how it is operated, and a real incident with the exact changes that fixed it.

---

## 11. Try This Today

Use a free kind cluster on your laptop. It runs CoreDNS exactly like kubeadm. About 25 minutes.

- **Read the config:** `kubectl -n kube-system get configmap coredns -o yaml` and match each plugin to the table in section 3.
- **Turn on query logs:** `kubectl -n kube-system edit configmap coredns`, add a line `log` inside the `.:53` block, and wait for the Reloading lines in the logs.
- **Make some queries:** run the dnsutils Pod from the previous topic and look up `kubernetes.default` and `example.com`.
- **Read the logs:** `kubectl -n kube-system logs -l k8s-app=kube-dns --tail=20` and spot the NXDOMAIN answers from the search list.
- **Clean up:** remove the `log` line and confirm the reload again.

---

## 12. Key Takeaways

- CoreDNS is a plugin based DNS server and the default cluster DNS on kubeadm, EKS and AKS.
- It runs as the coredns Deployment behind the kube-dns Service, configured by the Corefile in a ConfigMap.
- The kubernetes plugin answers cluster names, cache runs first, and forward sends the rest upstream.
- Plugin execution order comes from plugin.cfg, not from the Corefile.
- Add a server block with forward to resolve company zones from every Pod.
- Size CoreDNS like any production service: memory, replicas, PDB, alerts and NodeLocal DNSCache for big clusters.
- Next up is **RBAC**, which moves into security and shows how Roles, ClusterRoles and bindings decide who can do what in the cluster.
