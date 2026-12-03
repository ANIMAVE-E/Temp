# NetworkPolicy problems

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-networkpolicy-problems

Advik is a platform engineer at a stock broking company in Mumbai. The company runs its trading apps on two OpenShift 4.18 clusters with 38 production namespaces. An audit had flagged that any pod could talk to any other pod, so the security team asked for default deny network policies everywhere. Advik wrote a `default-deny-all` policy plus an `allow-same-namespace` policy, applied both to all 38 namespaces on a Saturday night, saw every pod still *Running*, and went to sleep.

On Monday at 9:02 AM, during the pre-open session, the customer app showed the OpenShift *Application is not available* page. Around 1.4 lakh users could not see their orders. The pricing service was also failing, but with a different error: it could not resolve the hostname of its Redis cache in another namespace. At 9:28 AM Advik deleted every new policy in panic. Traffic came back, the audit finding came back too, and the post mortem asked a simple question: why did nobody know which policy was blocking what?

NetworkPolicy problems are hard because a dropped packet makes no noise. There is no error page from the policy itself, only a timeout somewhere else. This lesson shows how to find the blocking rule in minutes instead of guessing.

![Map of this topic. A black header node reads NetworkPolicy problems and points to six parts. How policies decide, isolation, union and ports. Egress and DNS, the port 5353 trap. First checks, policies, labels and a live test. ACL audit logs, see every drop. Policies every namespace needs, router, monitoring and same namespace. Interview questions, what they really ask.](../images/openshift-networkpolicy-problems/1796028741208-862233598.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a NetworkPolicy Problem Really Is

> 💡 **In one line**
> 
> A NetworkPolicy problem is traffic that the cluster drops, or wrongly allows, because the set of policies selecting a pod does not match what the application really needs: a missing allow rule, a wrong label, a wrong port, or an egress rule that forgot DNS.

A **NetworkPolicy** is a namespaced Kubernetes object that says which traffic may reach selected pods (Ingress) and which traffic those pods may send (Egress). On OpenShift 4.x the default network plugin, **OVN-Kubernetes**, turns every policy into OVN access control lists (ACLs) on each node. The old OpenShift SDN plugin was removed in 4.17, so on current clusters OVN-Kubernetes is what enforces your rules.

The symptoms almost never mention a policy. You see a route returning 503, a connection that hangs until a timeout, a readiness probe that fails only from the router, Prometheus showing a target as down, or `UnknownHostException` in a Java log. Your job is to connect that symptom back to a rule.

---

## 2. How OpenShift Decides: Isolation, Union and Ports

Five rules explain nearly every NetworkPolicy surprise. Learn these and half of the debugging is done in your head.

![Decision flow for a packet. A black node, packet reaches a pod, with source, port and protocol, leads to a yellow node: selected for Ingress by any policy? If no, a white node says allowed, the pod is not isolated. If yes, a second yellow node asks: any rule matches the source and port? If yes, a white node says allowed, rules add up. If no, a grey node says dropped silently, and the client sees a timeout.](../images/openshift-networkpolicy-problems/1796028741933-698755264.png)

*A pod is open until the first policy selects it. After that, only what some rule allows gets through.*

- **Isolation starts with selection:** a pod with no policy selecting it accepts everything. The moment one policy selects it for Ingress, all ingress not explicitly allowed is dropped. Egress works the same way, separately.
- **Policies add up:** there is no deny rule inside a NetworkPolicy. If any policy allows a flow, it is allowed. Order does not matter.
- **Ports are pod ports:** rules match the container port after Service translation. A Service on port 80 that targets 8080 needs a policy that allows 8080.
- **AND versus OR:** `namespaceSelector` and `podSelector` in the same list item mean both must match. In two separate items, either one is enough. One dash changes the meaning.
- **Both ends must agree:** if the client namespace has egress lockdown and the server namespace has ingress lockdown, the flow needs an egress allow on one side and an ingress allow on the other.

On top of namespace policies, cluster admins on OVN-Kubernetes can create **AdminNetworkPolicy** and **BaselineAdminNetworkPolicy** objects. These are cluster scoped. An AdminNetworkPolicy *Deny* rule wins over any NetworkPolicy allow, so always check for them before blaming the namespace.

---

## 3. First Checks: Policies, Labels and a Live Test

Work through the same path every time. It takes about five minutes.

![Troubleshooting flow in two rows. First row: a black node, symptom such as timeout, 503 or DNS failure, then list policies in the namespace and admin policies, then a yellow node, check labels on pods and namespaces. Second row: test from a pod with curl and getent, then a yellow node, read ACL logs to see which policy dropped it, then a black node, fix and retest with one small policy.](../images/openshift-networkpolicy-problems/1796028742666-672946066.png)

*Look at what exists, check the labels it depends on, then prove the path from inside a pod.*

#### What policies select this namespace?

```bash
oc get networkpolicy -n trading
oc describe networkpolicy default-deny-all -n trading
```

*`POD-SELECTOR` shows `<none>` when the selector is empty, which means every pod in the namespace.*

On Advik's cluster the output looked like this; your names and ages will differ.

```plaintext
NAME                   POD-SELECTOR   AGE
allow-same-namespace   <none>         2d10h
default-deny-all       <none>         2d10h

Name:         default-deny-all
Namespace:    trading
Created on:   2026-11-14 23:12:40 +0530 IST
Labels:       <none>
Annotations:  <none>
Spec:
  PodSelector:     <none> (Allowing the specific traffic to all pods in this namespace)
  Allowing ingress traffic:
    <none> (Selected pods are isolated for ingress connectivity)
  Allowing egress traffic:
    <none> (Selected pods are isolated for egress connectivity)
  Policy Types: Ingress, Egress
```

Nothing allows traffic from the router namespace and nothing allows egress outside the namespace. Both failures are already explained.

#### Do the labels match?

```bash
oc get namespace openshift-ingress --show-labels
oc get pods -n trading --show-labels
```

*Selectors only work if the labels exist exactly as written, including empty values.*

#### Prove it from inside a pod

```bash
oc exec -n trading deploy/order-api -- curl -sS -m 3 -o /dev/null -w '%{http_code}\n' http://pricing.trading.svc:8080/health
oc exec -n trading deploy/pricing -- getent hosts redis.cache.svc.cluster.local
```

*`-m 3` stops curl after three seconds. `getent hosts` uses the same resolver as the app.*

```plaintext
200
command terminated with exit code 2
```

The first call works because both pods are in `trading`. The lookup returns nothing with exit code 2, which means the name did not resolve. A blocked TCP connection looks different: curl prints `000` and `curl: (28) Connection timed out after 3001 milliseconds`. A timeout points at a policy. *Connection refused* points at the app or the port, because the packet got through.

| Symptom | Likely policy cause | Check |
|---|---|---|
| Route shows Application is not available | No ingress allow from the router namespace | Look for a namespaceSelector on policy-group.network.openshift.io/ingress |
| Prometheus target down after lockdown | No allow from the monitoring namespace | Allow network.openshift.io/policy-group: monitoring |
| UnknownHostException or getent exit 2 | Egress policy without DNS | Allow UDP and TCP 5353 to openshift-dns |
| Works in dev, times out in prod | Different labels or an AdminNetworkPolicy | Compare labels and run oc get adminnetworkpolicy |
| Connection refused | Usually not a policy | Check the container port and that the app listens |

---

## 4. The Policies Every Locked Down Namespace Needs

Default deny is correct, but on OpenShift it has to come with a few allows. The router pods live in `openshift-ingress`, and the cluster labels that namespace with `policy-group.network.openshift.io/ingress`. The monitoring stack lives in `openshift-monitoring`, labelled `network.openshift.io/policy-group: monitoring`. Here is the set Advik should have shipped on Saturday.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: trading
spec:
  podSelector: {}
  policyTypes:
    - Ingress
    - Egress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-same-namespace
  namespace: trading
spec:
  podSelector: {}
  ingress:
    - from:
        - podSelector: {}
  egress:
    - to:
        - podSelector: {}
  policyTypes:
    - Ingress
    - Egress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-from-openshift-ingress
  namespace: trading
spec:
  podSelector: {}
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              policy-group.network.openshift.io/ingress: ""
  policyTypes:
    - Ingress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-from-openshift-monitoring
  namespace: trading
spec:
  podSelector: {}
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              network.openshift.io/policy-group: monitoring
  policyTypes:
    - Ingress

```

*Four small policies: deny by default, allow pods in the same namespace, allow the router, allow cluster monitoring.*

Notice there is no policy that names the Service or the route. Policies talk about pods and namespaces only. If your ingress controller uses the *HostNetwork* endpoint publishing strategy, common on bare metal, router traffic arrives from the node network instead, and the OpenShift documentation describes an extra allow using the `policy-group.network.openshift.io/host-network` namespace label.

---

## 5. Egress and the DNS Port Trap

The pricing failure came from the egress half of `default-deny-all`. With Egress isolation on, the pod could not even ask DNS where Redis lived. Many engineers then add an egress rule for port 53 and are surprised it still fails.

The reason: the `dns-default` Service in `openshift-dns` listens on port 53, but the DNS pods behind it listen on **5353**. Because policies match the pod port after Service translation, the rule must allow 5353.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-egress-dns
  namespace: trading
spec:
  podSelector: {}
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
  policyTypes:
    - Egress

```

*Allow every pod in the namespace to reach the cluster DNS pods on UDP and TCP 5353.*

```bash
oc get service dns-default -n openshift-dns -o jsonpath='{range .spec.ports[*]}{.name} {.port} -> {.targetPort}{"\n"}{end}'
```

*Confirm the port mapping on your own cluster instead of trusting a blog.*

```plaintext
dns 53 -> dns
dns-tcp 53 -> dns-tcp
metrics 9154 -> metrics
```

The target ports are named, so read the named port on a DNS pod with `oc get pod -n openshift-dns -l dns.operator.openshift.io/daemonset-dns=default -o yaml` and you will find `containerPort: 5353`. Pricing also needs an egress allow to the `cache` namespace on the Redis port, 6379, and the `cache` namespace needs a matching ingress allow if it is locked down too.

---

## 6. See Every Drop With ACL Audit Logs

Guessing stops here. OVN-Kubernetes can log every allow and deny decision for a namespace. You turn it on with one annotation, and the log lands on each node.

```bash
oc annotate namespace trading k8s.ovn.org/acl-logging='{"deny": "alert", "allow": "notice"}'
oc get pods -n trading -o wide | grep pricing
oc adm node-logs worker-2.ocp.example.in --path=ovn/acl-audit-log.log | grep verdict=drop | tail -n 1
```

*Annotate the namespace, find the node of the failing pod, then read that node's audit log.*

On an OpenShift 4.18 worker the drop line looks like this; addresses will differ.

```plaintext
2026-11-17T03:32:08.517Z|00211|acl_log(ovn_pinctrl0)|INFO|name="NP:trading:Egress", verdict=drop, severity=alert, direction=from-lport: udp,vlan_tci=0x0000,dl_src=0a:58:0a:83:02:1c,dl_dst=0a:58:0a:83:02:01,nw_src=10.131.2.28,nw_dst=10.130.0.9,nw_tos=0,nw_ecn=0,nw_ttl=64,nw_frag=no,tp_src=41822,tp_dst=5353
```

Read it left to right: the namespace egress default deny (`NP:trading:Egress`) dropped a UDP packet from the pricing pod to a DNS pod on port 5353. OVN applies egress policy after the Service has translated 53 to 5353, which is why the log shows the pod address and port. The cluster is telling you the exact rule that bit you. Remove the annotation with `oc annotate namespace trading k8s.ovn.org/acl-logging-` when you are done, because allow logging on a busy namespace writes a lot.

---

## 7. Advik's Monday, Replayed Properly

Two weeks later Advik rolled out the same lockdown again, this time with a plan and a check script.

1. **Annotate first:** turn on ACL logging in one namespace, `trading`, before changing anything.
2. **Apply the full set:** default deny, same namespace, router, monitoring and DNS, all from Git through the same pipeline.
3. **Add app specific egress:** pricing to Redis on 6379, order-api to the payments namespace on 8443.
4. **Run the check script** for every deployment and read the ACL log for any drops.
5. **Fix one drop at a time** with the smallest possible allow, then rerun the script.
6. **Repeat namespace by namespace** on weekday evenings, not on a Saturday night before market open.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: np-check.sh <namespace> <deployment> <url>}"
deploy="${2:?usage: np-check.sh <namespace> <deployment> <url>}"
url="${3:?usage: np-check.sh <namespace> <deployment> <url>}"

echo "== NetworkPolicies in $ns =="
oc get networkpolicy -n "$ns"

echo "== Cluster wide admin policies =="
oc get adminnetworkpolicy,baselineadminnetworkpolicy 2>/dev/null || true

echo "== Pod template labels of $deploy =="
oc get deployment "$deploy" -n "$ns" -o jsonpath='{.spec.template.metadata.labels}'
echo

echo "== Namespace labels =="
oc get namespace "$ns" --show-labels

echo "== DNS from inside the pod =="
oc exec -n "$ns" "deploy/$deploy" -- getent hosts kubernetes.default.svc.cluster.local || echo "DNS lookup failed"

echo "== HTTP test to $url =="
oc exec -n "$ns" "deploy/$deploy" -- curl -sS -m 3 -o /dev/null -w '%{http_code}\n' "$url" || echo "connection failed"

```

*np-check.sh: one command that shows the policies, labels and live DNS and HTTP results for one deployment.*

Saved as `np-check.sh` and run as `./np-check.sh trading pricing http://redis-proxy.cache.svc:8080/health`. Across 38 namespaces the ACL logs caught 11 missing flows before any customer did, including a batch job that called an internal NTP service nobody remembered.

> 💡 **What changed**
> 
> The policies were nearly the same. What changed was the order: make drops visible, apply the platform allows that OpenShift itself needs, then prove each path from inside a pod. Monday's market open passed without a single policy incident.

---

## 8. Common Myths

**✅ Pros**

- Reality: a dropped packet produces no error; you see a timeout somewhere else.
- Reality: policies are additive, so the order you apply them in does not matter.
- Reality: OpenShift system traffic such as the router and monitoring needs explicit allows.
- Reality: policies match pod ports, so a Service on 53 can need a rule for 5353.

**❌ Cons**

- Myth: if a policy blocked my traffic, the app would log a clear policy error.
- Myth: a later policy can override an earlier one, like firewall rule order.
- Myth: default deny only affects traffic between my own apps.
- Myth: you write policies against Service ports because clients call the Service.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Default deny with no router allow | Every route returns Application is not available | Ship allow-from-openshift-ingress with the deny |
| Egress rule for port 53 only | DNS still fails because pods listen on 5353 | Allow UDP and TCP 5353 to openshift-dns |
| One dash too many in from | An AND rule turns into an OR and opens access | Read each list item as one condition set |
| Selecting a namespace label that does not exist | The rule matches nothing and traffic drops | Use kubernetes.io/metadata.name or check --show-labels |
| Deleting all policies during an incident | The outage ends but the security gap returns | Read ACL logs and add one targeted allow |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| After a default deny, routes return 503. Why? | Router pods in openshift-ingress need an ingress allow by namespace label |
| Egress allows port 53 but DNS fails. Why? | DNS pods listen on 5353 and policies match pod ports |
| How do you prove a policy is dropping traffic? | Timeout versus refused, then OVN ACL audit logs on the node |
| Can a NetworkPolicy deny a specific source? | No, policies only allow; use AdminNetworkPolicy for cluster deny rules |
| What does an empty podSelector mean? | Every pod in the namespace |

#### A weak answer and a strong one

> I would check the network policy YAML and see if something looks wrong, maybe delete it and test again.

> First I tell timeout from refused, because only a timeout suggests a policy. Then I list NetworkPolicies and any AdminNetworkPolicies, check the labels the selectors depend on, and test from inside the pod with curl and getent. To be certain, I annotate the namespace with k8s.ovn.org/acl-logging and read the node log, which names the policy that dropped the packet. Last month that showed our egress rule allowed 53 while the DNS pods listen on 5353.

The strong answer follows a method, uses OpenShift tools and ends with a real catch.

---

## 11. Try This Today

Use OpenShift Local (it runs a single node cluster on a laptop with enough RAM) or any free Kubernetes cluster whose network plugin enforces NetworkPolicy. The ACL log step needs OVN-Kubernetes, which OpenShift Local uses.

- **Set up:** create a project, deploy two pods with `oc new-app`, and expose one with a route.
- **Break it:** apply `default-deny-all` and watch the route fail and `getent hosts` return exit code 2.
- **Find it:** annotate the namespace for ACL logging and read `ovn/acl-audit-log.log` with `oc adm node-logs`.
- **Fix it:** apply the router, same namespace and DNS policies one at a time, retesting after each.

---

## 12. Key Takeaways

- A pod is open until a policy selects it; after that only explicitly allowed traffic gets in or out.
- Policies are additive and match pod ports, so DNS egress needs 5353, not just 53.
- OpenShift needs explicit allows for the router namespace and the monitoring namespace.
- A timeout suggests a policy; connection refused usually does not.
- OVN ACL audit logs name the exact policy that dropped a packet.
- Next up is **Storage problems**, which shows how to debug PVCs stuck in Pending, volumes that will not attach and permission errors on mounted data.
