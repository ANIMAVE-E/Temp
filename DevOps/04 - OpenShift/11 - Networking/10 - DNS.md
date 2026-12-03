# DNS

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-dns

Ishita was a platform engineer at a health insurance company in Gurugram. The claims platform ran on OpenShift on AWS in Mumbai, but the policy system that held every customer's cover details still lived in the company's own data centre, reachable over a private link. Its hostname, `policy-admin.corp.example.in`, only existed in the corporate DNS servers, so pods on OpenShift got `NXDOMAIN` when they looked it up.

A year earlier someone had worked around this with `hostAliases`, pasting the IP `10.50.4.21` into the pod spec of 14 Deployments. Then the data centre team ran its yearly disaster recovery drill, moved the policy system to the standby site at `10.60.4.21` and updated corporate DNS, as planned. Corporate laptops followed the change in seconds. The OpenShift pods kept calling the old IP. For 45 minutes about 1,800 claims sat stuck at the approval step, and hospital desks across three states were told to wait.

The real fix was not another `hostAliases` edit. It was teaching the cluster's own DNS where to send corporate names, and understanding how lookups work inside a pod in the first place.

![Map of this topic. A black header node reads DNS and points to six parts. The DNS Operator: CoreDNS on every node. Inside a pod: resolv.conf and dnsPolicy. The ndots trap: ten queries for one name. Forwarding zones: reach corporate DNS. Debugging lookups: dig, logs and metrics. Interview questions: what they really ask.](../images/openshift-dns/1796025809341-7740093.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What DNS Does Inside OpenShift

> 💡 **In one line**
> 
> OpenShift DNS is the cluster's own name service, CoreDNS managed by the DNS Operator, which answers names for Services and pods under cluster.local and forwards every other name to the right upstream DNS servers.

In the last topic you used names like `payment.payments.svc`. This topic goes under the hood. Three pieces work together:

- **DNS Operator:** runs in `openshift-dns-operator` and owns a single cluster wide resource called `dns.operator/default`.
- **CoreDNS:** the `dns-default` DaemonSet in `openshift-dns`, so there is a DNS pod on every node, behind the Service `dns-default` at `172.30.0.10`.
- **node-resolver:** a second DaemonSet that adds the internal image registry name to each node's `/etc/hosts`, so nodes can pull images from it.

![How a lookup is handled. A black node, the DNS Operator, reads dns.operator/default and manages CoreDNS dns-default, shown in yellow, a pod on every node. A pod lookup sent to 172.30.0.10 also arrives at CoreDNS. From CoreDNS three arrows lead out. Names under cluster.local are answered locally from Services and pods. Names under corp.example.in are forwarded to 10.50.0.10 and 10.50.0.11. Anything else goes to the upstream resolvers from the node resolv.conf, shown in grey.](../images/openshift-dns/1796025809970-23483356.png)

*One DNS Service, three possible paths for every question.*

---

## 2. Looking at the DNS Stack with oc

These read only commands need a cluster admin or a role that can read cluster operators. The outputs are from an OpenShift 4.18 cluster on AWS; your versions, names and ages will differ.

```bash
oc get clusteroperator dns
oc get pods -n openshift-dns
oc get svc dns-default -n openshift-dns
```

*Is DNS healthy, what is running, and where is it listening.*

```plaintext
NAME   VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
dns    4.18.9    True        False         False      41d

NAME                  READY   STATUS    RESTARTS   AGE
dns-default-4kq7x     2/2     Running   0          41d
dns-default-9vfr2     2/2     Running   0          41d
dns-default-wl8nd     2/2     Running   0          41d
node-resolver-2tm5c   1/1     Running   0          41d
node-resolver-hx9qb   1/1     Running   0          41d
node-resolver-r6pzd   1/1     Running   0          41d

NAME          TYPE        CLUSTER-IP    EXTERNAL-IP   PORT(S)                  AGE
dns-default   ClusterIP   172.30.0.10   <none>        53/UDP,53/TCP,9154/TCP   212d
```

Each `dns-default` pod has two containers: CoreDNS itself and a small proxy that protects the metrics port 9154. If the cluster operator ever shows `DEGRADED True`, start with `oc describe clusteroperator dns`; the conditions usually name the node or pod at fault.

---

## 3. Inside a Pod: resolv.conf and dnsPolicy

The kubelet writes `/etc/resolv.conf` for every pod based on its `dnsPolicy`.

```plaintext
search claims.svc.cluster.local svc.cluster.local cluster.local ap-south-1.compute.internal
nameserver 172.30.0.10
options ndots:5
```

- **search:** suffixes tried for short names, starting with the pod's own namespace.
- **nameserver:** the cluster DNS Service. Every lookup goes there first.
- **ndots:5:** a name with fewer than five dots is treated as relative, so the search list is tried before the name itself.

| dnsPolicy | What the pod gets | When to use it |
|---|---|---|
| ClusterFirst (default) | Cluster DNS with the search list above | Almost every workload |
| Default | The node's own resolv.conf, no cluster names | Rare tools that must ignore cluster DNS |
| ClusterFirstWithHostNet | Cluster DNS for a pod on the host network | Pods with hostNetwork: true |
| None | Only what you set in dnsConfig | Fully custom resolvers and options |

> **Note**
> 
> The name `Default` trips people up. It is *not* the default policy. A pod set to `dnsPolicy: Default` cannot resolve any Service names.

---

## 4. The ndots Trap

When Ishita looked at the claims service more closely, there was a second problem hiding in plain sight. Every claim called an outside partner API, `partner-api.example.in`. That name has only two dots, fewer than five, so the resolver walked the whole search list before trying the real name.

![Lookup flow from top to bottom. A black node: the app asks for partner-api.example.in. A yellow question: fewer than ndots dots? It has 2 dots and ndots is 5. If yes, try search domains first, such as claims.svc.cluster.local and more, which return NXDOMAIN four times, for both A and AAAA, shown in grey, and then the name is asked as is. If no, or if the name ends with a trailing dot, the name is asked as is straight away, in one lookup. Both paths end at the real answer, the partner IP, in black.](../images/openshift-dns/1796025810726-480523525.png)

*With ndots:5, one outside name can cost up to ten DNS queries.*

With Debug logging turned on (Section 7), the CoreDNS logs showed the waste clearly. This is an excerpt, trimmed to the first two lines of the walk:

```plaintext
[INFO] 10.129.2.14:51023 - 4721 "A IN partner-api.example.in.claims.svc.cluster.local. udp 76 false 512" NXDOMAIN qr,aa,rd 169 0.000213s
[INFO] 10.129.2.14:51023 - 5102 "AAAA IN partner-api.example.in.claims.svc.cluster.local. udp 76 false 512" NXDOMAIN qr,aa,rd 169 0.000198s
```

Two fixes exist, and Ishita used both. In config, write external names as fully qualified with a trailing dot, like `partner-api.example.in.`, which skips the search list. For workloads that mostly call outside services, lower `ndots` per pod:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-service
  namespace: claims
spec:
  replicas: 4
  selector:
    matchLabels:
      app: claims-service
  template:
    metadata:
      labels:
        app: claims-service
    spec:
      dnsConfig:
        options:
          - name: ndots
            value: "2"
      containers:
        - name: app
          image: quay.io/example/claims-service:3.1.0
          ports:
            - containerPort: 8080
```

*`dnsConfig` is merged into the generated resolv.conf. With ndots 2, any name with two or more dots is tried as is first.*

Short Service names like `payment.payments` still work with ndots 2, because a name with one dot is still relative and walks the search list.

---

## 5. Forwarding Corporate Names: The Real Fix

The DNS Operator lets you add `servers`: zones that CoreDNS forwards to specific upstream servers instead of the default path. This is conditional forwarding, and it replaced all 14 `hostAliases` blocks.

```yaml
spec:
  servers:
    - name: corp-dns
      zones:
        - corp.example.in
      forwardPlugin:
        policy: Random
        upstreams:
          - 10.50.0.10
          - 10.50.0.11
  upstreamResolvers:
    policy: Sequential
    upstreams:
      - type: SystemResolvConf
```

*Saved as `dns-patch.yaml`. Names under corp.example.in go to the two corporate DNS servers; everything else keeps using the node's resolvers.*

```bash
oc patch dns.operator/default --type=merge --patch-file=dns-patch.yaml
oc get configmap dns-default -n openshift-dns -o jsonpath='{.data.Corefile}' | head -12
```

*Apply the change, then look at the Corefile the operator generated.*

The operator rewrites the CoreDNS configuration and the pods reload it on their own, with no restart. The start of the generated Corefile looks like this; the exact lines vary by release:

```plaintext
# corp-dns
corp.example.in:5353 {
    prometheus 127.0.0.1:9153
    forward . 10.50.0.10 10.50.0.11 {
        policy random
    }
    errors
    log . {
        class error
    }
    bufsize 1232
    cache 900 {
```

Now the same lookup from a test pod returns the live answer from corporate DNS:

```bash
oc run dnscheck -n claims --rm -i --restart=Never \
  --image=nicolaka/netshoot:v0.13 -- dig +short policy-admin.corp.example.in
```

```plaintext
10.60.4.21
```

- **zones:** the domains this server block owns. Do not list `cluster.local` here.
- **forwardPlugin.policy:** `Random`, `RoundRobin` or `Sequential` across the upstreams.
- **upstreamResolvers:** the default path for all other names. `SystemResolvConf` uses the node's resolv.conf; a `Network` entry with an `address` sends them to a server you choose.
- **cache:** `spec.cache.positiveTTL` and `negativeTTL` tune how long answers are kept.

---

## 6. The DR Drill, Replayed Properly

1. **Confirm the failure:** `dig policy-admin.corp.example.in` from a netshoot pod shows `status: NXDOMAIN` without forwarding.
2. **Check the network path:** the corporate DNS servers 10.50.0.10 and 10.50.0.11 must allow UDP and TCP port 53 from the worker node subnets.
3. **Add the forwarding zone:** patch `dns.operator/default` and confirm the Corefile changed.
4. **Remove the workarounds:** delete `hostAliases` from all 14 Deployments and roll them out.
5. **Lower ndots where it helps:** claims-service gets `ndots: 2`, and outside names gain a trailing dot.
6. **Repeat the drill:** fail the policy system over to the standby site and watch the pods follow.

Three months later the data centre team ran the next drill. Corporate DNS switched the record to the standby IP, CoreDNS picked up the new answer once the old one expired from its cache, and claims kept flowing. DNS queries from the claims project also dropped by about 70%, which cut the p99 latency of the partner call by 40 milliseconds.

> 💡 **Why it works now**
> 
> There is one source of truth for every name. Cluster names come from the cluster, corporate names come from corporate DNS, and nothing is copied into pod specs where it can quietly go stale.

---

## 7. Debugging DNS Problems

| Symptom | First check | Likely cause |
|---|---|---|
| NXDOMAIN for a Service | dig service.namespace.svc.cluster.local | Wrong namespace or Service name |
| NXDOMAIN for a corporate name | oc get dns.operator/default -o yaml | No forwarding zone for that domain |
| Timeouts on every lookup | oc get pods -n openshift-dns | DNS pods down, or a NetworkPolicy blocks port 53 |
| Slow outside calls | CoreDNS logs at Debug level | ndots walking the search list |
| Old IP after a change | The record TTL and cache settings | Answer still cached by CoreDNS or the app |

```bash
oc patch dns.operator/default --type=merge -p '{"spec":{"logLevel":"Debug"}}'
oc logs -n openshift-dns ds/dns-default -c dns --since=5m | grep NXDOMAIN | head
```

*`Normal` logs errors, `Debug` adds NXDOMAIN answers and `Trace` logs every query. Set it back to Normal when you are done.*

Remember that `dig` ignores the search list unless you add `+search`, while most apps use it. When a test with `dig` works and the app fails, that difference is often the reason.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift runs CoreDNS on every node, managed by an operator, and you configure it through dns.operator/default.
- Reality: conditional forwarding sends corporate zones to corporate DNS without touching pods.
- Reality: a short outside name can trigger up to ten queries because of ndots:5.
- Reality: dnsPolicy Default means the node's resolvers, not the cluster default.

**❌ Cons**

- Myth: you edit the CoreDNS ConfigMap by hand to change cluster DNS.
- Myth: pods can only resolve internal names through hostAliases.
- Myth: one name in your code means one DNS query.
- Myth: dnsPolicy Default is the setting every pod gets.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| hostAliases for internal names | IPs go stale after failover | Add a forwarding zone to dns.operator/default |
| Editing the dns-default ConfigMap | The operator overwrites it | Change the DNS operator resource |
| Ignoring ndots for outside calls | Extra queries and slower requests | Trailing dots or a lower ndots per pod |
| Default deny NetworkPolicy without DNS | Every lookup times out | Allow egress to openshift-dns on port 53 and 5353 |
| Leaving logLevel on Trace | Huge log volume from every query | Return it to Normal after debugging |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does DNS work in OpenShift? | DNS Operator, CoreDNS DaemonSet, Service 172.30.0.10, resolv.conf |
| How do pods resolve corporate names? | spec.servers forwarding zones on dns.operator/default |
| What is ndots and why does it matter? | Search list walk, extra NXDOMAIN queries, trailing dot or dnsConfig |
| What dnsPolicy values exist? | ClusterFirst, Default, ClusterFirstWithHostNet, None |
| Lookups time out after adding a policy. Why? | Default deny egress blocks DNS; allow openshift-dns |

#### A weak answer and a strong one

> OpenShift has CoreDNS inside it, and pods use it to look up Services.

> The DNS Operator manages CoreDNS as the dns-default DaemonSet in openshift-dns, behind 172.30.0.10. Pods get a resolv.conf with a search list and ndots:5, so short outside names cause extra lookups, which I fix with trailing dots or a lower ndots. For corporate domains I add forwarding zones on dns.operator/default instead of hostAliases. That change once let our pods follow a DR failover with no manual edits.

The strong answer names the operator, the place you configure it, a performance trap and a real problem it solved.

---

## 11. Try This Today

Use OpenShift Local (CRC), which is free and gives you cluster admin as `kubeadmin`. Plan for about 30 minutes.

- **Inspect:** run `oc get clusteroperator dns`, `oc get dns.operator/default -o yaml` and `oc get pods -n openshift-dns`.
- **Read resolv.conf:** start a netshoot pod and run `cat /etc/resolv.conf` inside it.
- **See the ndots walk:** set `logLevel` to Debug, run `getent hosts example.com` from the pod and find the NXDOMAIN lines in the CoreDNS logs.
- **Fix it:** repeat with `example.com.` (trailing dot) and compare the logs.
- **Clean up:** set `logLevel` back to Normal.

---

## 12. Key Takeaways

- OpenShift DNS is CoreDNS run by the DNS Operator as the dns-default DaemonSet, reachable at 172.30.0.10.
- Configure it through dns.operator/default, never by editing the generated ConfigMap.
- Forwarding zones send corporate domains to corporate DNS, so failovers need no pod changes.
- ndots:5 makes short outside names walk the search list; use trailing dots or a lower ndots.
- dnsPolicy ClusterFirst is the real default; Default means the node's resolvers.
- Next up is **Endpoints**, which shows the list of pod addresses that sits behind every Service name you have just learned to resolve.
