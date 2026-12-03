# DNS problems

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-dns-problems

Charvi is a platform engineer at an online grocery delivery company in Hyderabad. On a Saturday the team moved the order service from six old virtual machines to an OpenShift 4.18 cluster on AWS in the Mumbai region. Tests passed, the route worked, and the old VMs were switched off at 6 PM. At 8:40 PM, right in the dinner rush, every order started failing at the stock check step. The logs were full of `java.net.UnknownHostException: stock.corp.example.in`.

The stock service lives in the company data centre and is reachable over AWS Direct Connect. From Charvi's laptop on the VPN, the name resolved instantly. Charvi restarted the CoreDNS pods, which changed nothing. Then a NetworkPolicy in the namespace looked suspicious, so it was deleted in a panic, which also changed nothing and opened the namespace up. After 52 minutes and about 2,300 stuck orders, a network engineer asked one question: "Which DNS server does the cluster ask?"

The answer was the AWS VPC resolver, which had never heard of `corp.example.in`. The old VMs had the corporate DNS servers in their own `/etc/resolv.conf`. The cluster did not. This lesson shows how to find that kind of problem in five minutes instead of fifty.

![Map of this topic. A black header node reads DNS problems and points to six parts. How pod DNS works, resolv.conf and CoreDNS. Testing from inside, dig, getent and debug pods. Reading the error, NXDOMAIN, SERVFAIL and timeout. Forwarding and ndots, private zones and the search list. First checks, operator, pods and logs. Interview questions, what they really ask.](../images/openshift-dns-problems/1796028852141-40566985.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a DNS Problem Looks Like in OpenShift

> 💡 **In one line**
> 
> A DNS problem in OpenShift is any failure in the chain that turns a name into an IP address for a pod: the pod's resolv.conf, the network path to the cluster DNS service, CoreDNS itself, or the upstream DNS servers CoreDNS forwards to.

Applications rarely say "DNS problem". They say it in their own language, and you have to translate.

| What the app says | Language or tool | What it usually means |
|---|---|---|
| java.net.UnknownHostException | Java | Name could not be resolved at all |
| dial tcp: lookup orders on 172.30.0.10:53: no such host | Go | CoreDNS answered NXDOMAIN |
| dial tcp: lookup orders on 172.30.0.10:53: i/o timeout | Go | No answer from CoreDNS, a path problem |
| getaddrinfo ENOTFOUND | Node.js | Name not found |
| socket.gaierror: [Errno -2] Name or service not known | Python | Name not found |
| Temporary failure in name resolution | glibc tools, curl | DNS server unreachable or returned SERVFAIL |

One rule saves a lot of time. If the error mentions an IP address and says *connection refused* or *no route to host*, DNS already worked. That is a Service or network problem, and the next lesson covers it.

---

## 2. How Pod DNS Works Under the Hood

The **DNS Operator** runs CoreDNS as the `dns-default` DaemonSet in the `openshift-dns` namespace, one pod per node. A Service, also called `dns-default`, sits in front of those pods. On a default install its cluster IP is `172.30.0.10`, the tenth address of the 172.30.0.0/16 service network.

![Pod DNS lookup in two rows. Top row from left to right: an app in a pod looks up a name. The pod resolv.conf, highlighted in yellow, adds the search list and ndots 5. The dns-default Service at 172.30.0.10 on port 53. An arrow drops to the bottom row: the CoreDNS pod, highlighted in yellow, which listens on port 5353. From CoreDNS one arrow goes to cluster.local names, answered from the Kubernetes API, shown in black. Another arrow goes to everything else, forwarded upstream.](../images/openshift-dns-problems/1796028852896-764229687.png)

*Cluster names are answered inside CoreDNS. Everything else depends on the upstream servers.*

Every pod gets a `/etc/resolv.conf` written by the kubelet. This one is from a pod in the `orders` namespace on an AWS cluster in ap-south-1; your search domains will differ.

```bash
oc exec -n orders deploy/order-service -- cat /etc/resolv.conf
```

```plaintext
search orders.svc.cluster.local svc.cluster.local cluster.local ap-south-1.compute.internal
nameserver 172.30.0.10
options ndots:5
```

- **nameserver:** every query goes to the `dns-default` Service, which sends it to a CoreDNS pod listening on port 5353, because CoreDNS runs without root.
- **search:** suffixes added to short names. `stock-api` works inside `orders`, but other namespaces must use `stock-api.orders`.
- **ndots:5:** names with fewer than five dots try every search suffix first.
- **cluster.local:** answered from Services and EndpointSlices. Anything else goes upstream, by default to the node's own `/etc/resolv.conf`.

> **Note**
> 
> Image pulls do not use CoreDNS. CRI-O uses the node's resolver, so *no such host* in an ImagePullBackOff is a node DNS problem.

---

## 3. First Checks: Operator, Pods and Logs

Start with the platform, because if CoreDNS is broken every namespace is affected. The outputs below are from an OpenShift 4.18 cluster; names, ages and IPs will differ on yours.

```bash
oc get clusteroperator dns
oc get pods -n openshift-dns -o wide
oc get svc dns-default -n openshift-dns
```

```plaintext
NAME   VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
dns    4.18.12   True        False         False      9d

NAME                  READY   STATUS    RESTARTS   AGE   IP            NODE
dns-default-4kx9p     2/2     Running   0          9d    10.128.0.12   master-0
dns-default-8wq2n     2/2     Running   0          9d    10.131.0.7    worker-a1
dns-default-tz6mr     2/2     Running   0          9d    10.129.2.5    worker-b1
node-resolver-2lzqv   1/1     Running   0          9d    10.0.1.21     master-0
node-resolver-hf8xd   1/1     Running   0          9d    10.0.2.34     worker-a1
node-resolver-x7c4m   1/1     Running   0          9d    10.0.3.18     worker-b1

NAME          TYPE        CLUSTER-IP    EXTERNAL-IP   PORT(S)                  AGE
dns-default   ClusterIP   172.30.0.10   <none>        53/UDP,53/TCP,9154/TCP   212d
```

Each `dns-default` pod runs `dns` (CoreDNS) and `kube-rbac-proxy`. In Charvi's incident everything here was green, which is a clue: when the platform is healthy and one name fails, look at the name and where it is forwarded.

#### Reading CoreDNS logs

At the default `Normal` log level CoreDNS logs only errors, such as upstream timeouts. Set `spec.logLevel` to `Debug` on the DNS operator to also log NXDOMAIN answers, reproduce the problem, then set it back.

```bash
oc patch dns.operator/default --type=merge -p '{"spec":{"logLevel":"Debug"}}'
oc logs -n openshift-dns daemonset/dns-default -c dns --since=10m | grep stock
```

```plaintext
[INFO] 10.131.0.45:53722 - 14012 "A IN stock.corp.example.in.orders.svc.cluster.local. udp 74 false 512" NXDOMAIN qr,aa,rd 167 0.000134s
[INFO] 10.131.0.45:41905 - 22871 "A IN stock.corp.example.in.svc.cluster.local. udp 67 false 512" NXDOMAIN qr,aa,rd 160 0.000098s
[INFO] 10.131.0.45:58810 - 30104 "A IN stock.corp.example.in.cluster.local. udp 63 false 512" NXDOMAIN qr,aa,rd 156 0.000087s
[INFO] 10.131.0.45:36277 - 61530 "A IN stock.corp.example.in. udp 50 false 512" NXDOMAIN qr,rd,ra 125 0.003911s
```

The search list attempts are answered locally in microseconds with the `aa` flag. The real name went upstream and came back NXDOMAIN in about 4 ms. CoreDNS is fine; the upstream does not know the zone.

#### A small triage script

```bash
#!/usr/bin/env bash
set -euo pipefail

name="${1:?usage: dns-triage.sh <name> <namespace>}"
ns="${2:?usage: dns-triage.sh <name> <namespace>}"

echo "== DNS operator =="
oc get clusteroperator dns

echo "== CoreDNS pods =="
oc get pods -n openshift-dns -o wide

echo "== Forward zones =="
oc get dns.operator/default -o jsonpath='{range .spec.servers[*]}{.name}{"\t"}{.zones}{"\t"}{.forwardPlugin.upstreams}{"\n"}{end}'

echo "== Recent CoreDNS errors =="
oc logs -n openshift-dns daemonset/dns-default -c dns --since=30m | tail -n 20 || true

echo "== Lookup from ${ns} =="
oc run dns-check -n "${ns}" --rm -i --restart=Never \
  --image=registry.access.redhat.com/ubi9/ubi -- getent hosts "${name}" || echo "lookup failed"

```

*Run it as a cluster admin, for example `./dns-triage.sh stock.corp.example.in orders`. It checks the platform first, then the name from inside the failing namespace.*

---

## 4. Testing DNS From Inside the Cluster

Your laptop is the wrong place to test. It uses a different resolver, different search domains and often a VPN. Always test from a pod in the same namespace, and when possible with the same pod spec.

#### Quick check with getent

```bash
oc exec -n orders deploy/order-service -- getent hosts stock-api
oc exec -n orders deploy/order-service -- getent hosts stock.corp.example.in
```

*`getent` uses the same resolver library as most applications, and it exists in almost every glibc based image.*

```plaintext
172.30.88.141   stock-api.orders.svc.cluster.local
command terminated with exit code 2
```

Exit code 2 from `getent` means the name was not found. The cluster name works, the corporate name does not.

#### Full answers with dig

Application images rarely ship `dig`. `oc debug` copies the pod spec, keeping the namespace and DNS settings, and can swap in Red Hat's `support-tools` image, which has `dig` and `tcpdump`.

```bash
oc debug deployment/order-service -n orders --image=registry.redhat.io/rhel9/support-tools
dig stock.corp.example.in | grep -E 'status|SERVER'
dig @10.20.0.10 stock.corp.example.in +short
```

```plaintext
;; ->>HEADER<<- opcode: QUERY, status: NXDOMAIN, id: 40211
;; SERVER: 172.30.0.10#53(172.30.0.10)
10.20.14.37
```

This pair is the most useful DNS test you will learn. Through cluster DNS the answer is NXDOMAIN. The corporate server `10.20.0.10` returns `10.20.14.37`. The path works and the record exists; CoreDNS simply does not know where to ask.

---

## 5. Fixing Private Zones With Forwarding

You never edit the CoreDNS ConfigMap by hand. The DNS operator owns it and would overwrite your change. Instead you edit the cluster scoped `DNS` resource named `default`.

```yaml
apiVersion: operator.openshift.io/v1
kind: DNS
metadata:
  name: default
spec:
  servers:
    - name: corp-dns
      zones:
        - corp.example.in
      forwardPlugin:
        policy: Random
        upstreams:
          - 10.20.0.10
          - 10.20.0.11
  upstreamResolvers:
    policy: Sequential
    upstreams:
      - type: SystemResolvConf
  cache:
    positiveTTL: 30s
    negativeTTL: 10s
  logLevel: Normal

```

*Apply with `oc apply -f dns.yaml` or `oc edit dns.operator/default`. Only queries for `corp.example.in` go to the corporate servers; everything else still uses the node's resolv.conf.*

- **servers:** one entry per private zone, each with its own upstreams. `policy` can be `Random` (the default), `RoundRobin` or `Sequential`.
- **upstreamResolvers:** where all other names go. `SystemResolvConf` means the node's `/etc/resolv.conf`.
- **cache:** a short `negativeTTL` means a fixed NXDOMAIN clears quickly.

The operator renders this into the `dns-default` ConfigMap and CoreDNS reloads it in about a minute without restarting pods:

```bash
oc get configmap dns-default -n openshift-dns -o jsonpath='{.data.Corefile}' | head -12
```

```plaintext
corp.example.in:5353 {
    prometheus 127.0.0.1:9153
    forward . 10.20.0.10 10.20.0.11 {
        policy random
    }
    errors
    log . {
        class error
    }
    bufsize 1232
    cache 30 {
        denial 9984 10
```

---

## 6. The ndots Trap and Slow Lookups

With `ndots:5`, a lookup for `api.paygate.example.com` (three dots) tries four search suffixes before the real name. With A and AAAA records asked in parallel, one call can become ten queries, adding latency and CPU load on CoreDNS.

Two clean fixes: write external names with a trailing dot, such as `api.paygate.example.com.`, or lower `ndots` for that workload:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service
  namespace: orders
spec:
  replicas: 3
  selector:
    matchLabels:
      app: order-service
  template:
    metadata:
      labels:
        app: order-service
    spec:
      dnsConfig:
        options:
          - name: ndots
            value: "2"
      containers:
        - name: app
          image: quay.io/example/order-service:2.14.0
          ports:
            - containerPort: 8080

```

*With ndots set to 2, any name with two or more dots is tried as written first. Short names like `stock-api` still use the search list.*

| Name looked up | Dots | Queries with ndots:5 | Queries with ndots:2 |
|---|---|---|---|
| stock-api | 0 | Search list, found on first try | Same |
| stock-api.orders.svc | 2 | Search list first, then as written | As written first |
| api.paygate.example.com | 3 | 4 suffixes, then as written | As written first |
| api.paygate.example.com. | Trailing dot | As written only | As written only |

---

## 7. Timeouts and NetworkPolicy

If lookups hang for five seconds and then fail, the pod cannot reach CoreDNS. The usual cause is a default deny egress NetworkPolicy that forgot DNS. The catch: the Service listens on 53, but CoreDNS pods listen on **5353**, and NetworkPolicy matches the pod port. Allow both.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns-egress
  namespace: orders
spec:
  podSelector: {}
  policyTypes:
    - Egress
  egress:
    - to:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: openshift-dns
      ports:
        - protocol: UDP
          port: 5353
        - protocol: TCP
          port: 5353
        - protocol: UDP
          port: 53
        - protocol: TCP
          port: 53

```

*Add this next to any default deny egress policy. It lets every pod in `orders` reach CoreDNS and nothing else.*

---

## 8. Charvi's Incident, Replayed Properly

Here is the same Saturday night once Charvi knows the chain. The whole fix takes about six minutes.

1. **Translate the error:** `UnknownHostException` on one external name, while cluster names work, points away from CoreDNS health.
2. **Check the platform:** `oc get co dns` and the `openshift-dns` pods are healthy, so nothing is restarted.
3. **Test from inside:** `oc debug` with `support-tools` in the `orders` namespace shows NXDOMAIN through `172.30.0.10`.
4. **Ask the source directly:** `dig @10.20.0.10` returns the right IP, proving the record and the Direct Connect path are fine.
5. **Add a forward zone:** a `servers` entry for `corp.example.in` on `dns.operator/default`.
6. **Verify:** within a minute `getent hosts stock.corp.example.in` returns `10.20.14.37` and orders flow again.
7. **Clean up:** restore the deleted NetworkPolicy, add the DNS egress rule, set ndots to 2 and put the DNS resource in Git.

> 💡 **What changed**
> 
> Charvi did not need a new tool. The change was knowing that the laptop is not the cluster, that two dig commands separate a CoreDNS problem from an upstream problem, and that private zones belong in the DNS operator, not in someone's memory of how the old VMs were set up.

![Decision tree for DNS failures. A black node at the top says name lookup fails, read the exact error. It points to a yellow question: which error? If timeout, check the path to CoreDNS: NetworkPolicy and the dns pods. If NXDOMAIN, check the name itself: namespace, zone and forwarding. If SERVFAIL, check the upstream: the corporate or VPC resolver.](../images/openshift-dns-problems/1796028853659-709475813.png)

*The type of error tells you which part of the chain to debug.*

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: restarting CoreDNS reloads the same config, so it rarely fixes anything.
- Reality: a name that works on your laptop proves nothing about the cluster resolver.
- Reality: private zones are added with forward servers in dns.operator/default.
- Reality: NXDOMAIN is an answer; CoreDNS is up and talking.

**❌ Cons**

- Myth: when DNS breaks, restart the dns-default pods first.
- Myth: if nslookup works on my laptop, the pod should resolve it too.
- Myth: you fix forwarding by editing the CoreDNS ConfigMap.
- Myth: NXDOMAIN means CoreDNS is down.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing the dns-default ConfigMap | The operator overwrites it within minutes | Edit dns.operator/default |
| Default deny egress without a DNS rule | Every lookup times out after 5 seconds | Allow UDP and TCP 5353 to openshift-dns |
| Using short names across namespaces | stock-api only resolves in its own namespace | Use stock-api.orders or the full svc name |
| Leaving logLevel on Trace | Huge log volume and CPU on CoreDNS | Use Debug briefly, then go back to Normal |
| Testing from a pod with different dnsPolicy | Results do not match the real app | Use oc debug on the real deployment |

---

## 10. Interview Questions on This Topic

A favourite senior question is: "A pod cannot resolve a name. Walk me through it."

| Question | What a strong answer includes |
|---|---|
| How does a pod resolve names? | resolv.conf from the kubelet, dns-default Service, CoreDNS in openshift-dns, kubernetes plugin, forwarding |
| NXDOMAIN versus timeout? | NXDOMAIN is an answer about the name; a timeout means the path to DNS is broken |
| How do you resolve an on premises zone? | A servers entry with forwardPlugin upstreams on dns.operator/default |
| What does ndots:5 do? | Names with fewer than five dots try the search list first, causing extra queries |
| Why does a DNS NetworkPolicy need 5353? | Policies match the CoreDNS pod port after Service translation |

#### A weak answer and a strong one

> I would restart the CoreDNS pods and check if nslookup works.

> I read the exact error and test from a pod in the same namespace with oc debug and the support-tools image. If cluster names fail too, I check the dns cluster operator and the dns-default pods. If one external name fails, I dig it through 172.30.0.10 and then straight at the authoritative server. NXDOMAIN through the cluster but a real answer from the corporate server means a missing forward zone on dns.operator/default. Timeouts point me to NetworkPolicy on port 5353. We fixed exactly this after a VM migration.

---

## 11. Try This Today

Break and fix DNS in about 30 minutes. The Developer Sandbox for Red Hat OpenShift is free but has no cluster admin, so the last step needs OpenShift Local, which is also free and runs on a laptop with 16 GB of RAM or more.

- **Look:** deploy any app and run `oc exec deploy/<name> -- cat /etc/resolv.conf`. Find the nameserver, search list and ndots.
- **Resolve:** create a Service and run `getent hosts <service>` and `getent hosts <service>.<namespace>.svc.cluster.local` from the pod.
- **Break it:** apply a deny all egress NetworkPolicy and time the lookup. Then add the policy from section 7 and watch it recover.
- **Forward:** on OpenShift Local, add a `servers` entry for a test zone and read the new block in the `dns-default` ConfigMap.

---

## 12. Key Takeaways

- Pods ask the dns-default Service at 172.30.0.10, which sends queries to CoreDNS pods on port 5353 in openshift-dns.
- Cluster names are answered from the API; everything else is forwarded upstream, by default to the node's resolv.conf.
- NXDOMAIN is an answer about the name, SERVFAIL points upstream, and a timeout means the path to CoreDNS is broken.
- Test from inside the namespace, and compare dig through cluster DNS with dig straight to the authoritative server.
- Add private zones on dns.operator/default, allow port 5353 in egress policies, and lower ndots for chatty external lookups.
- Next up is **Service problems**, which covers what to do when the name resolves fine but the Service still refuses, hangs or sends traffic nowhere.
