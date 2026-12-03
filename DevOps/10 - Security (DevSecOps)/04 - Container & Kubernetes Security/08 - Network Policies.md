# Network Policies

*Security (DevSecOps) › Container & Kubernetes Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-network-policies

Ruhi was the SRE lead at an online pharmacy in Chennai that delivered medicines to about 60,000 homes a week. Its 22 microservices ran on one Amazon EKS cluster, split across 9 namespaces. The team had done the usual security work: RBAC per team, restricted pod security, image scanning in CI. Ruhi felt the cluster was in good shape.

At 2:15 AM on a Tuesday, a billing alarm fired. EC2 spend had jumped by ₹38,000 in six hours. A small `seo-renderer` service, used only to render product pages for search engines, was running a crypto miner through a vulnerable npm package. The miner was bad enough. The pod's connection logs were worse. In those six hours it had scanned the internal network and opened connections to the Redis instance holding customer sessions, the internal admin API and the payments service. Nothing in the cluster had stopped it, because by default every pod in Kubernetes can talk to every other pod. Ruhi spent the rest of the night proving no data had left, and the next morning started writing **network policies**.

![Map of this topic. A black header node labelled Network Policies points to six parts. Default deny, start from zero. The AND vs OR trap, where one dash changes everything. The flat network, where all pods talk freely. Testing policies, Ruhi's crypto miner. Allow rules for pods, namespaces and IPs. And interview questions, what they really ask.](../images/security-devsecops-network-policies/1796024741878-414072285.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Network Policies Are

> 💡 **In one line**
> 
> A Kubernetes NetworkPolicy is a namespaced object that selects pods by label and lists which incoming and outgoing connections they may make, by pod, namespace, IP range and port, so all other traffic to or from those pods is dropped.

Think of it as a firewall that follows labels instead of IP addresses. Pods come and go and change IPs all the time, so rules like "allow 10.0.3.17" would break within minutes. Rules like "allow pods labelled `app: orders-api` to reach pods labelled `app: redis` on port 6379" keep working however many times pods restart.

Network policies work at layer 3 and 4: IPs, protocols (TCP, UDP, SCTP) and ports. They do not understand HTTP paths or hostnames. For that you need a service mesh or a CNI with its own extended policy types.

---

## 2. The Default Is a Flat Network

Out of the box, a Kubernetes pod is *non isolated*. Any pod in any namespace can open a connection to any other pod. Namespaces organise objects; they do not separate network traffic. That is why one compromised pod could reach Ruhi's Redis, admin API and payments service.

A pod becomes isolated only when at least one NetworkPolicy selects it. From then on, only traffic that some policy allows gets through. Policies are additive: if two policies select the same pod, it accepts the union of what both allow. There is no deny rule in the standard API.

There is one more catch. The API server happily stores NetworkPolicy objects even if nothing enforces them. Enforcement is done by the cluster's CNI plugin.

| Platform or CNI | Enforces NetworkPolicy? | Notes |
|---|---|---|
| Calico | Yes | Also adds its own policy types, including global and deny rules |
| Cilium | Yes | eBPF based, adds layer 7 and DNS aware policies |
| Amazon VPC CNI on EKS | Yes, when turned on | Set enableNetworkPolicy to true in the add on configuration |
| GKE Dataplane V2 | Yes | Built on Cilium |
| AKS | Yes, with a policy engine chosen | Azure CNI powered by Cilium, or Calico |
| Flannel alone | No | Policies are stored but silently ignored |

![How a network policy is enforced, in two rows. Top row: kubectl apply sends the NetworkPolicy YAML to the API server, which stores the policy. A CNI agent on every node, highlighted in yellow, watches for policies. Second row: the agent writes packet rules using eBPF or iptables, highlighted in yellow, and the final black node shows each packet being allowed or dropped.](../images/security-devsecops-network-policies/1796024743737-819352265.png)

*The API server only stores policies. The CNI agent on each node turns them into packet rules.*

---

## 3. Anatomy of a NetworkPolicy

Every policy has the same few parts.

- **podSelector:** which pods in this namespace the policy applies to. An empty selector `{}` means every pod in the namespace.
- **policyTypes:** `Ingress`, `Egress` or both. This decides which direction becomes isolated.
- **ingress.from:** who may connect in: `podSelector`, `namespaceSelector` or `ipBlock`.
- **egress.to:** where pods may connect out, using the same three kinds of peer.
- **ports:** allowed protocol and port, such as TCP 8080. Leaving it out allows all ports for that peer.

Since Kubernetes 1.22, every namespace automatically gets the label `kubernetes.io/metadata.name` set to its own name. That makes it easy to select a namespace without adding labels by hand.

---

## 4. Step One: Default Deny

The safest pattern is to block everything in a namespace, then open only what is needed. This policy selects every pod in `orders` and allows nothing in either direction.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: orders
spec:
  podSelector: {}
  policyTypes:
    - Ingress
    - Egress
```

*No ingress or egress rules are listed, so nothing is allowed. Existing connections may be cut as soon as the CNI applies it.*

Blocking egress also blocks DNS, so pods can no longer resolve service names. Almost every namespace needs this companion policy next.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns
  namespace: orders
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

*CoreDNS pods carry the label `k8s-app: kube-dns` on EKS, GKE, AKS and kubeadm clusters. Check yours with `kubectl get pods -n kube-system --show-labels`.*

---

## 5. Allowing Exactly the Traffic You Need

With the namespace locked, Ruhi opened three paths for the orders service: the storefront may call it, it may call Redis, and it may reach the managed Postgres database outside the cluster.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: orders-api
  namespace: orders
spec:
  podSelector:
    matchLabels:
      app: orders-api
  policyTypes:
    - Ingress
    - Egress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: storefront
          podSelector:
            matchLabels:
              app: web
      ports:
        - protocol: TCP
          port: 8080
  egress:
    - to:
        - podSelector:
            matchLabels:
              app: redis
      ports:
        - protocol: TCP
          port: 6379
    - to:
        - ipBlock:
            cidr: 10.0.20.0/24
      ports:
        - protocol: TCP
          port: 5432
```

*Ingress from web pods in storefront on 8080. Egress to Redis in the same namespace on 6379, and to the database subnet on 5432.*

Traffic needs permission at both ends. The orders-api egress rule lets it send to Redis, and because default deny also isolates Redis for ingress, Redis needs its own policy allowing `app: orders-api` on 6379. Ports in policies are the **pod's** port, not the Service port, because policies see traffic after the Service has been translated to a pod IP.

![Allowed and blocked traffic after the policies. A web pod in the storefront namespace connects to the orders-api pod in the orders namespace, highlighted in yellow, allowed on port 8080. The orders-api pod connects to the Redis pod holding sessions and carts, shown in black, allowed on port 6379. A grey seo-renderer pod marked compromised tries to reach Redis on a dashed line, and that traffic is dropped by the default deny policy.](../images/security-devsecops-network-policies/1796024742984-262570330.png)

*Only labelled, expected paths stay open. Everything else hits default deny.*

---

## 6. The AND vs OR Trap

This is the most common network policy bug, and it hides in a single YAML dash. Compare these two `from` sections.

```yaml
ingress:
  - from:
      - namespaceSelector:
          matchLabels:
            kubernetes.io/metadata.name: storefront
        podSelector:
          matchLabels:
            app: web
```

*One list item with two selectors: pods labelled web AND in the storefront namespace.*

```yaml
ingress:
  - from:
      - namespaceSelector:
          matchLabels:
            kubernetes.io/metadata.name: storefront
      - podSelector:
          matchLabels:
            app: web
```

*Two list items: ANY pod in storefront, OR web pods in the policy's own namespace.*

The second version looks almost the same but allows every pod in the storefront namespace, including any future compromised one. When reviewing policies, count the dashes under `from` and `to`.

---

## 7. Testing Policies Before Trusting Them

A policy you have not tested is a guess. Start a throwaway pod with the right labels and try real connections. The outputs below are from Ruhi's EKS cluster with the VPC CNI network policy agent turned on, with kubectl's own pod messages left out.

```bash
kubectl get networkpolicy -n orders
kubectl run probe -n storefront --rm -it --restart=Never --labels=app=web --image=busybox:1.36 -- wget -qO- -T 3 http://orders-api.orders:8080/health
kubectl run probe -n storefront --rm -it --restart=Never --labels=app=seo-renderer --image=busybox:1.36 -- wget -qO- -T 3 http://orders-api.orders:8080/health
```

```plaintext
NAME               POD-SELECTOR     AGE
allow-dns          <none>           2d
default-deny-all   <none>           2d
orders-api         app=orders-api   2d
redis              app=redis        2d

{"status":"ok"}

wget: download timed out
```

The pod labelled `app=web` gets a reply. The same command with any other label times out, because the packets are silently dropped rather than refused. A timeout, not a connection refused error, is the usual sign that a network policy is blocking you.

> **Note**
> 
> Network policies also become a debugging suspect. When a service suddenly cannot reach another after a deploy, check `kubectl get networkpolicy -A` and whether labels changed. Renaming a label from `app: web` to `app: storefront-web` can silently cut traffic.

---

## 8. Ruhi's Cluster, Fixed Properly

Ruhi rolled out policies over two weeks without a single outage.

1. **Check enforcement:** turned on `enableNetworkPolicy` in the EKS VPC CNI add on and tested a deny policy in a scratch namespace.
2. **Map real traffic:** used a week of VPC flow logs and service owner interviews to list which services talk to which.
3. **Label cleanly:** made sure every workload had a stable `app` label used only for that service.
4. **Deny by default:** added `default-deny-all` and `allow-dns` to every application namespace, one namespace at a time.
5. **Allow lists:** wrote one policy per service for its ingress and egress, reviewed through pull requests.
6. **Lock egress:** only the payments service may reach the payment gateway; nothing else may call the internet directly.
7. **Test in CI:** a smoke job runs probe pods after each deploy and fails if a blocked path ever opens.

Two months later, a red team exercise planted a shell in `seo-renderer` on purpose. From inside it, Redis timed out, the admin API timed out and the internet timed out. The exercise report listed the pod as compromised but contained, with no lateral movement and no outbound traffic for a miner to use.

> 💡 **What changed**
> 
> The vulnerable package could still appear in some future release. What changed is the blast radius. Before, one pod could reach everything. Now it can reach only what its job needs, so a bad night stays a small bad night.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: namespaces separate objects, not traffic; pods talk across them freely.
- Reality: policies only work when the CNI enforces them.
- Reality: standard policies are layer 3 and 4; paths and hostnames need a mesh or CNI extensions.
- Reality: policies are additive, so a later policy can only open more, never block.

**❌ Cons**

- Myth: putting apps in different namespaces isolates them.
- Myth: once applied, a NetworkPolicy always protects you.
- Myth: a NetworkPolicy can allow GET /health but block POST /admin.
- Myth: you can write one policy that blocks what another allows.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Default deny egress without DNS | Every service name lookup fails | Add an allow-dns policy with it |
| Extra dash in from | AND becomes OR and opens a whole namespace | Keep namespace and pod selectors in one item |
| Using the Service port | Traffic is dropped though the rule looks right | Use the container port the pod listens on |
| Allowing only one side | Egress allowed but target's ingress still denied | Allow both directions when both sides are isolated |
| Assuming the CNI enforces | Policies exist but do nothing | Test a deny with a probe pod first |

---

## 10. Interview Questions on This Topic

Network policy questions often come as small YAML puzzles.

| Question | What a strong answer includes |
|---|---|
| What happens with no policies? | Pods are non isolated and all traffic is allowed |
| How do you write default deny? | Empty podSelector with Ingress and Egress policyTypes, then allow DNS |
| Who enforces policies? | The CNI plugin such as Calico, Cilium or the VPC CNI agent, not the API server |
| Selector AND vs OR? | Same list item means AND, separate items mean OR |
| Can you block a URL path? | No, use a service mesh or CNI layer 7 policies |

#### A weak answer and a strong one

> Network policies are like firewalls for Kubernetes that block bad traffic.

> Kubernetes is a flat network by default, so I start each namespace with a default deny for ingress and egress plus a DNS allow, then add label based policies per service with exact ports. I check the CNI actually enforces them, watch the AND vs OR selector trap and test with probe pods in CI. After a crypto miner incident we did this across 9 namespaces, and a later red team shell could not reach Redis or the internet.

---

## 11. Try This Today

About 40 minutes on a laptop, at no cost.

- **Start a cluster with a policy aware CNI:** `minikube start --cni=calico`.
- **Deploy a target:** `kubectl create deployment api --image=nginx` then `kubectl expose deployment api --port=80`.
- **Prove the flat network:** `kubectl run probe --rm -it --restart=Never --image=busybox:1.36 -- wget -qO- -T 3 http://api` returns the nginx page.
- **Lock it down:** apply the `default-deny-all` and `allow-dns` policies to the default namespace and run the probe again.
- **Open one path:** write two policies: ingress to `app=api` only from pods labelled `role=client` on port 80, and egress from `role=client` pods to `app=api` on port 80. Test with and without `--labels=role=client`.

---

## 12. Key Takeaways

- Kubernetes is a flat network by default; namespaces do not separate traffic.
- A NetworkPolicy selects pods by label and allows traffic by pod, namespace, IP range and port.
- Start with default deny for ingress and egress, then allow DNS and each real path.
- Policies are enforced by the CNI, are additive and work at layer 3 and 4 only.
- Watch the AND vs OR trap, use pod ports, and test every policy with probe pods.
- Next up is **Secure Pipelines**, which protects the CI/CD system that builds and deploys everything these policies guard.
