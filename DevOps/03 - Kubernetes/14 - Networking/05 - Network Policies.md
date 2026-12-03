# Network Policies

*Kubernetes › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-network-policies

Yuvan was a DevOps engineer at a health tech company in Chennai that stored lab reports for 40 hospitals. A large hospital chain was about to sign a contract worth ₹1.2 crore a year, but first its security team ran an audit on the Kubernetes cluster. The tester was given a Pod in the `dev-tools` namespace, nothing more. Within ten minutes they connected to the PostgreSQL database in the `records` namespace on port 5432 and listed 2,000 test patient rows using a leaked dev password.

The finding was simple: any Pod could talk to any other Pod. The hospital gave the team ten days. Yuvan's first fix was a quick default deny policy on the `records` namespace on a Tuesday evening. Within a minute all 18 Pods in that namespace failed every DNS lookup, the lab report API returned errors to doctors for 15 minutes, and the change was rolled back. Network policies were clearly the right tool. Using them without breaking production needed a proper understanding.

![Map of this topic. A black header node reads Network Policies and points to six parts. How rules are applied, isolated Pods and allow lists. Writing a policy with podSelector, from and ports. Default deny safely, never forgetting DNS. Selectors and traps, the AND versus OR mistake. Yuvan at work, an audit and a DNS outage. And interview questions, what they really ask.](../images/kubernetes-network-policies/1796029076986-682241663.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Network Policy Is

> 💡 **In one line**
> 
> A NetworkPolicy is a namespaced Kubernetes object that selects Pods by label and lists which other Pods, namespaces or IP ranges may connect to them (ingress) or be reached by them (egress), and on which ports, with the CNI plugin doing the actual blocking.

By default, Kubernetes networking is flat and open. Any Pod can reach any other Pod in any namespace. That is convenient while building, and dangerous in production. A **NetworkPolicy** works like a firewall written in labels instead of IP addresses, so it keeps working when Pods restart and get new IPs.

One fact surprises many people: the API server stores NetworkPolicy objects, but it does not enforce them. Enforcement comes from the CNI plugin, as you saw in the previous topic. Calico, Cilium, the AWS VPC CNI with its network policy agent, Azure CNI and OVN-Kubernetes enforce them. Flannel on its own does not, and the policies silently do nothing.

---

## 2. How Policies Are Applied

The rules are short, but each one matters.

![Decision flow for one connection. A connection to or from a Pod is checked separately for each direction. First question, in yellow: is the Pod selected by any policy for this direction? If no, the connection is allowed because Pods are open by default. If yes, the second question, also yellow: does any rule allow it, with both the peer and the port matching? If yes, the connection is allowed, shown in black, because rules add up as allow lists. If no, the connection is dropped by the CNI plugin, shown in grey.](../images/kubernetes-network-policies/1796029077753-775490765.png)

*A Pod becomes isolated only for the directions a policy selects it for. After that, only listed traffic gets in or out.*

- **Isolation:** a Pod is isolated for ingress once any policy with `Ingress` in `policyTypes` selects it. Egress works the same way on its own.
- **Allow lists only:** standard policies cannot write a deny rule. They only allow. Multiple policies on the same Pod are added together.
- **Both ends count:** for a connection from Pod A to Pod B, A's egress rules and B's ingress rules must both allow it, if each side is isolated.
- **Replies are fine:** policies are stateful. If a connection is allowed, its reply packets flow back without a separate rule.

---

## 3. Writing Your First Policy

Yuvan started with the most important rule: only the records API may reach PostgreSQL, and only on 5432.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: postgres-allow-api
  namespace: records
spec:
  podSelector:
    matchLabels:
      app: postgres
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: records-api
      ports:
        - protocol: TCP
          port: 5432
```

*Applies to Pods labelled app=postgres in the records namespace.*

- **spec.podSelector:** the Pods this policy protects. An empty selector `{}` means every Pod in the namespace.
- **policyTypes:** which directions the policy isolates. Listing only Ingress leaves egress open.
- **ingress.from:** the allowed peers. A `podSelector` alone here means Pods in the same namespace.
- **ports:** the allowed destination ports and protocols. Leave it out and every port is allowed for those peers.

```bash
kubectl apply -f postgres-allow-api.yaml
kubectl get networkpolicy -n records
```

```plaintext
networkpolicy.networking.k8s.io/postgres-allow-api created
NAME                 POD-SELECTOR   AGE
postgres-allow-api   app=postgres   3s
```

---

## 4. Default Deny Without Breaking DNS

A single allow policy protects one workload. The stronger pattern is **default deny** for the whole namespace, then allow each real flow. This is exactly where Yuvan's Tuesday outage came from.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: records
spec:
  podSelector: {}
  policyTypes:
    - Ingress
    - Egress
```

*Selects every Pod and lists no rules, so nothing gets in or out.*

With egress denied, Pods can no longer reach CoreDNS, so every name lookup fails, including `postgres` itself. Always ship a DNS egress policy together with default deny.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns-egress
  namespace: records
spec:
  podSelector: {}
  policyTypes:
    - Egress
  egress:
    - to:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: kube-system
          podSelector:
            matchLabels:
              k8s-app: kube-dns
      ports:
        - protocol: UDP
          port: 53
        - protocol: TCP
          port: 53
```

*Every namespace gets the kubernetes.io/metadata.name label automatically. CoreDNS Pods keep the k8s-app=kube-dns label on most distributions; check yours.*

Then allow each real flow in both directions. The records API accepts traffic from the frontend in the `web` namespace and may call PostgreSQL.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: records-api
  namespace: records
spec:
  podSelector:
    matchLabels:
      app: records-api
  policyTypes:
    - Ingress
    - Egress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: web
          podSelector:
            matchLabels:
              app: frontend
      ports:
        - protocol: TCP
          port: 8080
  egress:
    - to:
        - podSelector:
            matchLabels:
              app: postgres
      ports:
        - protocol: TCP
          port: 5432
```

![Safe rollout order in two rows. Top row: label namespaces and Pods clearly, then allow DNS egress to kube-dns on port 53, highlighted in yellow, then allow the real flows, web to api to postgres. Bottom row: apply default deny for ingress and egress, also yellow, then test every path before rolling out widely, shown in black as the final step.](../images/kubernetes-network-policies/1796029078508-34817502.png)

*Allow first, deny last. The deny policy should be the final piece, not the first.*

---

## 5. Selectors and the AND Versus OR Trap

Inside `from` or `to`, each list item is one peer, and items are joined with OR. Selectors inside the same item are joined with AND. One dash changes everything.

#### AND: frontend Pods in the web namespace only

```yaml
ingress:
  - from:
      - namespaceSelector:
          matchLabels:
            kubernetes.io/metadata.name: web
        podSelector:
          matchLabels:
            app: frontend
```

#### OR: every Pod in web, plus frontend Pods in this namespace

```yaml
ingress:
  - from:
      - namespaceSelector:
          matchLabels:
            kubernetes.io/metadata.name: web
      - podSelector:
          matchLabels:
            app: frontend
```

| Peer in from or to | Matches |
|---|---|
| podSelector only | Pods with those labels in the policy's own namespace |
| namespaceSelector only | Every Pod in namespaces with those labels |
| namespaceSelector and podSelector in one item | Pods with those labels inside those namespaces |
| ipBlock with cidr and except | IP ranges, usually for traffic outside the cluster |
| Empty from or to list item {} | Everything, in that direction |

> **Note**
> 
> ipBlock is meant for addresses outside the cluster. Pod IPs change, and some plugins see traffic after NAT, so do not use ipBlock to pick Pods. Use labels.

---

## 6. Testing That Policies Really Work

Never trust a policy until you test it from both a Pod that should get through and one that should not. Netshoot is a popular debugging image with nc, curl and dig. The outputs below are from a cluster running Calico; IPs will differ.

```bash
kubectl run probe -n records --labels=app=records-api --image=nicolaka/netshoot:v0.13 --command -- sleep 3600
kubectl run probe -n dev-tools --image=nicolaka/netshoot:v0.13 --command -- sleep 3600
kubectl exec -n records probe -- nc -zv -w 3 postgres 5432
kubectl exec -n dev-tools probe -- nc -zv -w 3 postgres.records 5432
```

*The first probe carries the api label, so it should pass. The second has no allowed labels, so it should fail.*

```plaintext
Connection to postgres (10.96.33.20) 5432 port [tcp/postgresql] succeeded!
nc: connect to postgres.records (10.96.33.20) port 5432 (tcp) timed out: Operation in progress
command terminated with exit code 1
```

A blocked connection usually times out rather than being refused, because the plugin drops packets silently. That is why `-w 3` matters: without it you wait a long time to learn the answer. Delete the probe Pods after testing.

> 💡 **Read before you guess**
> 
> When traffic is blocked and you are not sure why, run `kubectl get networkpolicy -A` and `kubectl describe networkpolicy` on both the source and target namespaces. Cilium's Hubble and Calico's flow logs can show exactly which policy dropped a packet.

---

## 7. Network Policies Compared With Other Controls

| Control | Layer | Who manages it | Best for |
|---|---|---|---|
| Kubernetes NetworkPolicy | L3 and L4, Pods by label | App or platform team per namespace | Default deny and allowed flows |
| Calico or Cilium policy CRDs | L3 to L7, cluster wide options | Platform team | Explicit deny, global rules, DNS based egress |
| AdminNetworkPolicy CRDs | Cluster wide, admin priority | Cluster admins | Guardrails teams cannot override, where supported |
| Cloud security groups | Node or ENI level | Cloud team | Traffic into and out of the VPC |
| Service mesh authorization | L7 with mTLS identity | Platform team | Which service identity may call which API path |

These layers work together. NetworkPolicy is the base layer every cluster should have, and the others add depth.

---

## 8. Yuvan's Audit, Replayed Properly

1. **Map the flows:** Yuvan listed every real connection from logs: frontend to records API, records API to PostgreSQL, Prometheus to every Pod on its metrics port.
2. **Label well:** each workload got a clear `app` label, and Pods were checked with `kubectl get pods --show-labels`.
3. **Allow first:** DNS egress, the three real flows and the monitoring scrape were applied before any deny.
4. **Deny last:** `default-deny-all` went into records at 11 PM on a quiet night, with a test script ready.
5. **Test both sides:** probes from records passed; probes from dev-tools timed out on 5432.
6. **Keep it in Git:** policies now live in the same Helm chart as each app, so a new service ships with its own rules.

When the hospital's tester returned, the Pod in `dev-tools` could resolve the database name but every connection to 5432 timed out. The finding was closed, the contract was signed, and the lab report API had zero downtime during the change.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Pods are open to everything until a policy selects them.
- Reality: enforcement depends on the CNI plugin.
- Reality: standard policies only allow; isolation comes from being selected.
- Reality: a namespace boundary alone blocks nothing on the network.

**❌ Cons**

- Myth: Kubernetes blocks traffic between namespaces by default.
- Myth: once applied, a NetworkPolicy always works.
- Myth: you write deny rules to block bad traffic.
- Myth: putting the database in its own namespace isolates it.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Default deny egress without DNS | Every name lookup fails in the namespace | Ship allow DNS egress with the deny policy |
| Wrong dash in from | AND becomes OR and too much is allowed | Check whether selectors share one list item |
| Only ingress on the target | Source namespace egress deny still blocks it | Allow both ends when both are isolated |
| Forgetting monitoring | Prometheus scrapes fail and alerts go quiet | Allow the metrics port from the monitoring namespace |
| Using a plugin without policy support | Policies exist but block nothing | Confirm enforcement with a failing probe |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the default traffic behaviour? | All Pods open until selected by a policy for that direction |
| Who enforces NetworkPolicy? | The CNI plugin; Flannel alone does not |
| How do you do default deny safely? | Allow DNS and real flows first, deny last, test from both sides |
| AND versus OR in from? | Same list item means AND, separate items mean OR |
| How do you debug a blocked call? | nc with a timeout from a probe Pod, describe policies on both ends, flow logs |

#### A weak answer and a strong one

> Network policies are firewalls for Kubernetes that block traffic between Pods.

> A NetworkPolicy selects Pods by label and lists allowed peers and ports for ingress or egress. Pods are open until a policy selects them, rules only allow, and the CNI plugin enforces them, so Flannel alone will not. In production I applied DNS egress and the real flows first, then default deny last, and tested with netshoot from an allowed and a blocked namespace. That closed an audit finding without any downtime.

---

## 11. Try This Today

Practise on a free local cluster in about 30 minutes.

- **Start a cluster with policy support:** `minikube start --cni=calico`.
- **Deploy a target:** `kubectl create namespace records`, `kubectl create deployment postgres -n records --image=postgres:17 --port=5432`, `kubectl set env deploy/postgres -n records POSTGRES_PASSWORD=lab`, then `kubectl expose deployment postgres -n records`.
- **Test open access:** run `kubectl create namespace dev-tools`, start the two netshoot probes from section 6 and confirm both can connect.
- **Lock it down:** apply default deny, allow DNS and the api to postgres policy, then test again and see one pass and one time out.
- **Break it on purpose:** move the namespaceSelector to its own list item and see what extra traffic is allowed.

---

## 12. Key Takeaways

- Pods are open by default; a NetworkPolicy isolates the Pods it selects for the directions it lists.
- Standard policies are allow lists, and the CNI plugin does the enforcement.
- Ship DNS egress with every default deny, allow real flows first and deny last.
- Selectors in one list item mean AND; separate items mean OR.
- Test from an allowed and a blocked Pod with a short timeout before trusting any policy.
- Next up is **Cluster DNS**, which explains how CoreDNS turns Service names into IPs and why DNS is the first thing to check when calls fail.
