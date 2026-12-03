# Network policies

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-network-policies

Kartik was a platform engineer at a lending fintech in Chennai that serves about 2 lakh borrowers. Their OpenShift cluster ran 40 projects: production apps, staging, QA sandboxes and a few internal tools. During the yearly security audit, a penetration tester was given access to a single pod in the `qa-sandbox` project. Within 3 minutes the tester had opened a connection from that pod to the production `loans-db` PostgreSQL pod on port 5432. The password still stopped them, but the auditors wrote one line in red: *any workload can reach the production database over the network*.

The team got 30 days to fix it. Kartik's first attempt, on a Saturday in staging, was a single "deny everything" policy in the loans project. It worked a little too well. The route started returning *Application is not available*, Prometheus lost every metric from the project, and it took 12 minutes of confusion to roll back. This lesson walks through what Kartik learned that weekend, and how the second attempt passed the audit without a single minute of downtime.

![Map of this topic. A black header node, Network policies, points to six parts. What a policy is, a firewall for pods. How OVN enforces it, ACLs on every node. Reading a policy, selectors, ports and AND versus OR. The baseline set, deny then allow. Testing and logs, curl and the ACL audit log. Interview questions, what they really ask.](../images/openshift-network-policies/1796025772755-490586623.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Network Policies Are

> 💡 **In one line**
> 
> A NetworkPolicy is a namespaced Kubernetes object that acts as a firewall for pods, choosing which pods it protects with a label selector and listing exactly which sources and destinations, by pod, namespace, IP block and port, are allowed to talk to them.

Out of the box, OpenShift networking is flat. Every pod can reach every other pod in every project, as long as it knows the IP or the Service name. That is convenient for development and dangerous for production, which is exactly what Kartik's auditors found.

Network policies change that one namespace at a time. They use the standard `networking.k8s.io/v1` API, so the same YAML works on OpenShift and on any Kubernetes cluster whose network plugin supports it. On OpenShift 4, the default plugin, OVN-Kubernetes, enforces them.

- **Allow lists only:** a NetworkPolicy can only allow traffic. There is no "deny" rule inside it.
- **Isolation by selection:** the moment any policy selects a pod for Ingress, all other incoming traffic to that pod is blocked. The same goes for Egress.
- **Additive:** if two policies select the same pod, the allowed traffic is the union of both. Order does not matter.
- **Return traffic is fine:** policies track connections, so replies to an allowed connection are never blocked.

> No policy means everything is open. One policy on a pod means only what you listed is open.

---

## 2. How OVN-Kubernetes Enforces Them

Network policies are not a separate firewall box. OVN-Kubernetes turns each policy into **ACLs**, access control rules, on the virtual switch that every pod plugs into on its node. A packet that does not match an allow ACL is dropped right there, before it ever reaches the target pod.

![How a packet is checked, from top to bottom. A pod in qa-sandbox tries to reach 10.129.2.21 on port 5432. NetworkPolicy objects in the loans-prod project are also fed into OVN-Kubernetes, which holds ACLs on the node switch, highlighted in yellow. A yellow decision asks whether the traffic is allowed by any policy. If yes, the packet is delivered to the loans-db pod, shown in black. If no, the packet is dropped and the connection times out, shown in grey.](../images/openshift-network-policies/1796025773787-297549258.png)

*Policies become ACLs on each node. A dropped packet gets no reply, so the client simply times out.*

That last detail matters for debugging. A blocked connection does not get a clear "refused" message. It just hangs until the client gives up. When you see timeouts between pods that used to work, a new policy is one of the first suspects.

#### NetworkPolicy and its relatives on OpenShift

| Tool | Who creates it | What it controls |
|---|---|---|
| NetworkPolicy | Project admins and developers | Pod to pod and pod to IP traffic inside the cluster, allow only |
| AdminNetworkPolicy | Cluster admins | Cluster wide rules that can allow, deny or pass, and override project policies |
| BaselineAdminNetworkPolicy | Cluster admins | Cluster wide defaults that project policies can override |
| EgressFirewall | Cluster admins, one per project | Which outside IPs and DNS names pods may reach |
| Route and router settings | App teams | What reaches the app from outside the cluster over HTTP |

---

## 3. Reading a Policy: Selectors, Ports, AND versus OR

Here is the policy that finally protected Kartik's database. It lives in the `loans-prod` project.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-loans-api-to-db
  namespace: loans-prod
spec:
  podSelector:
    matchLabels:
      app: loans-db
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: loans-api
      ports:
        - protocol: TCP
          port: 5432
```

*Protects pods labelled app=loans-db and allows only pods labelled app=loans-api in the same project, only on TCP 5432.*

- **spec.podSelector:** which pods this policy protects. An empty selector `{}` means every pod in the project.
- **policyTypes:** `Ingress`, `Egress` or both. Listing a type with no rules blocks that direction completely.
- **from and to:** the allowed peers: `podSelector`, `namespaceSelector` or `ipBlock`.
- **ports:** the allowed ports and protocols. Leave it out and all ports are allowed for those peers.

#### The indentation trap

This is the most common bug in real policies. Look at the dash. Both snippets below sit under `ingress.from`.

```yaml
- namespaceSelector:
    matchLabels:
      team: loans
  podSelector:
    matchLabels:
      app: loans-api
```

*One list item with two selectors means AND: pods labelled app=loans-api inside namespaces labelled team=loans.*

```yaml
- namespaceSelector:
    matchLabels:
      team: loans
- podSelector:
    matchLabels:
      app: loans-api
```

*Two list items mean OR: every pod in any team=loans namespace, plus loans-api pods in this namespace.*

One extra dash turned a tight rule into a wide one. Always read `oc describe networkpolicy` to see how the cluster understood your YAML.

---

## 4. The Baseline Set Every Project Needs

Kartik's Saturday outage came from adding deny without the allows that OpenShift itself needs. A production project usually wants these four policies. Order of creation matters during rollout, which section 7 covers.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-same-namespace
  namespace: loans-prod
spec:
  podSelector: {}
  ingress:
    - from:
        - podSelector: {}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-from-openshift-ingress
  namespace: loans-prod
spec:
  podSelector: {}
  policyTypes:
    - Ingress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              policy-group.network.openshift.io/ingress: ""
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-from-openshift-monitoring
  namespace: loans-prod
spec:
  podSelector: {}
  policyTypes:
    - Ingress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              network.openshift.io/policy-group: monitoring
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-by-default
  namespace: loans-prod
spec:
  podSelector: {}
  policyTypes:
    - Ingress
```

*Same project traffic, the router, and monitoring are allowed. Everything else coming in is blocked.*

| Policy | Why it exists | What breaks without it |
|---|---|---|
| deny-by-default | Isolates every pod for incoming traffic | Nothing; it is the policy that creates the protection |
| allow-same-namespace | Pods in the project can still talk to each other | Internal calls between services in the project |
| allow-from-openshift-ingress | Router pods can reach your app | Every route returns 503 |
| allow-from-openshift-monitoring | Prometheus can scrape your metrics | Dashboards go blank and alerts stop |

For the loans project Kartik went one step tighter: instead of allowing all same namespace traffic to the database, the specific `allow-loans-api-to-db` policy from section 3 protects `loans-db`, and the same namespace rule is scoped to `app: loans-api` pods only. Cluster admins can also add these baseline policies to the project request template, so every new project starts protected.

---

## 5. Controlling Egress Without Breaking DNS

Ingress rules protect a pod from callers. Egress rules limit what a pod can call. Kartik added egress rules to the `loans-api` pods so that a compromised API pod could reach only the database and DNS.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: loans-api-egress
  namespace: loans-prod
spec:
  podSelector:
    matchLabels:
      app: loans-api
  policyTypes:
    - Egress
  egress:
    - to:
        - podSelector:
            matchLabels:
              app: loans-db
      ports:
        - protocol: TCP
          port: 5432
    - to:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: openshift-dns
      ports:
        - protocol: UDP
          port: 53
        - protocol: TCP
          port: 53
        - protocol: UDP
          port: 5353
        - protocol: TCP
          port: 5353
```

*The DNS rule allows both the Service port 53 and port 5353, which the OpenShift DNS pods actually listen on.*

> **Note**
> 
> Forgetting DNS is the classic egress mistake. Every lookup like loans-db.loans-prod.svc fails, and the app logs show name resolution errors that look nothing like a network policy problem. The `kubernetes.io/metadata.name` label is added to every namespace automatically, which makes it the safest way to select one namespace by name.

---

## 6. Testing and Debugging Policies

Never trust a policy you have not tested from both sides: a source that should get in and a source that should not. The outputs below are from an OpenShift 4.20 cluster; your names and IPs will differ.

#### See what is applied

```bash
oc get networkpolicy -n loans-prod
```

```plaintext
NAME                              POD-SELECTOR   AGE
allow-from-openshift-ingress      <none>         6d
allow-from-openshift-monitoring   <none>         6d
allow-loans-api-to-db             app=loans-db   6d
allow-same-namespace              <none>         6d
deny-by-default                   <none>         6d
loans-api-egress                  app=loans-api  6d
```

`<none>` in the POD-SELECTOR column means an empty selector, so the policy applies to every pod in the project.

#### Test an allowed path and a blocked path

```bash
oc exec -n loans-prod deploy/loans-api -- \
  timeout 3 bash -c '</dev/tcp/loans-db/5432' && echo open || echo blocked

oc exec -n qa-sandbox deploy/test-tools -- \
  timeout 3 bash -c '</dev/tcp/loans-db.loans-prod.svc/5432' && echo open || echo blocked
```

*Uses bash's built in /dev/tcp, so no extra tools are needed in the image. A 3 second timeout catches silent drops.*

```plaintext
open
command terminated with exit code 124
blocked
```

#### Turn on ACL audit logs

OVN-Kubernetes can log every allowed and dropped connection for a project. Turn it on with a namespace annotation and read the log from the node.

```bash
oc annotate namespace loans-prod \
  k8s.ovn.org/acl-logging='{"deny": "alert", "allow": "notice"}'

oc adm node-logs worker-b2.ocp.lending.internal --path=ovn/acl-audit-log.log | tail -1
```

```plaintext
2026-11-27T10:42:11.312Z|00071|acl_log(ovn_pinctrl0)|INFO|name="NP:loans-prod:Ingress", verdict=drop, severity=alert, direction=to-lport: tcp,nw_src=10.131.0.44,nw_dst=10.129.2.21,tp_src=48812,tp_dst=5432,tcp_flags=syn
```

*Trimmed. The QA pod at 10.131.0.44 tried port 5432 on the database pod and was dropped. Field names can vary a little between releases.*

Remove the annotation when you are done, because audit logging on a busy project writes a lot of lines.

---

## 7. Kartik's Audit, Replayed Properly

The second attempt used the same policies but a different order. The rule is simple: open every needed door first, then lock the building.

![Safe rollout of network policies in two rows. First row, left to right: list real flows, who talks to whom. Apply allow rules for ingress, monitoring and the app, highlighted in yellow. Apply default deny, last and not first, also yellow. Second row, left to right: test both ways, allowed and blocked. Read ACL logs for surprise drops. Audit passed, the database is reachable only by the app, shown in black.](../images/openshift-network-policies/1796025774812-268388206.png)

*Allow rules first, default deny last, then prove it from both sides.*

1. **Map the flows:** list who calls whom: router to loans-web, loans-web to loans-api, loans-api to loans-db, Prometheus to everything.
2. **Label namespaces where needed:** check that `oc get ns --show-labels` shows the labels your selectors expect.
3. **Apply allow policies first:** ingress, monitoring, same namespace and the app specific rules. Nothing breaks, because nothing is denied yet.
4. **Apply deny-by-default last:** now only the listed paths stay open.
5. **Test both ways:** the route returns 200, Prometheus targets stay up, and the QA pod gets *blocked*.
6. **Watch ACL logs for a day:** any drop that is not the QA test is a flow you missed. Add a rule, keep the deny.
7. **Keep it in Git:** the policies ship with the app through the same pipeline, so a new release cannot silently remove them.

This time the change went out on a Tuesday afternoon with no downtime. The tester's pod in `qa-sandbox` could no longer even open a TCP connection to the database, and the red line in the audit report turned green.

> 💡 **What changed**
> 
> The YAML barely changed between the Saturday outage and the clean rollout. What changed was the order, allow first and deny last, and the habit of testing a blocked path as carefully as an allowed one.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift networking is open between projects until a policy selects a pod.
- Reality: policies are additive allow lists; to block, you isolate a pod and simply do not allow the source.
- Reality: a dropped packet times out silently, so blocked traffic looks like a hang, not an error.
- Reality: router and monitoring traffic need explicit allow rules once a project denies by default.

**❌ Cons**

- Myth: projects are isolated from each other by default.
- Myth: you can write a deny rule inside a NetworkPolicy.
- Myth: a blocked connection always returns connection refused.
- Myth: OpenShift's own router and Prometheus bypass network policies.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Applying deny-by-default first | Routes return 503 and metrics vanish | Apply all allow rules first, deny last |
| Egress rules without DNS | Every Service name lookup fails | Allow openshift-dns on ports 53 and 5353 |
| One dash too many under from | AND becomes OR and the rule opens up wide | Check the result with oc describe networkpolicy |
| Selecting namespaces by a label nobody set | The rule silently matches nothing | Use kubernetes.io/metadata.name or check oc get ns --show-labels |
| Testing only the allowed path | A wide open rule passes every test | Always test a source that must be blocked |

---

## 10. Interview Questions on This Topic

Network policies come up in OpenShift, Kubernetes and DevSecOps interviews, often as a scenario about an audit or a breach.

| Question | What a strong answer includes |
|---|---|
| What happens to a pod with no policies? | All traffic allowed; isolation starts when a policy selects it |
| How do you write a deny rule? | You cannot; isolate with an empty rule and allow only what is needed |
| namespaceSelector and podSelector in one item versus two? | One item is AND, two items are OR |
| Default deny broke all routes. Why? | Router namespace not allowed; add the policy-group ingress rule |
| How do you debug a suspected policy drop? | Test with a timeout, then OVN ACL audit logs via namespace annotation |

#### A weak answer and a strong one

> Network policies are firewall rules in Kubernetes that block traffic between pods.

> A NetworkPolicy selects pods and lists the allowed peers and ports, and once a pod is selected everything else is dropped. Policies only allow and they add up. On OpenShift, OVN-Kubernetes turns them into ACLs on each node. In practice I apply the allow rules for the router, monitoring and the app first, then a default deny, and verify with both an allowed and a blocked test plus the ACL audit log. That is how we closed an audit finding where any pod could reach our production database.

The strong answer explains the isolation model, names how OpenShift enforces it, shows a safe rollout order and ties it to a real security outcome. Those are the four things an interviewer is listening for.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or a local cluster with a policy capable plugin, such as kind with Calico. It takes about 30 minutes.

- **Set up two apps:** `oc create deployment db --image=registry.access.redhat.com/ubi9/httpd-24`, `oc expose deployment db --port=8080`, and a second deployment called `client` with the same image.
- **Prove it is open:** `oc exec deploy/client -- curl -s -o /dev/null -w '%{http_code}\n' --max-time 3 http://db:8080/` should print a status code.
- **Isolate the db:** apply a policy with `podSelector: {matchLabels: {app: db}}` and `policyTypes: [Ingress]` and no rules, then run the same curl and watch it time out.
- **Open one door:** add an ingress rule allowing only `app: client` on port 8080, test again, then start a third pod with another label and confirm it stays blocked.

---

## 12. Key Takeaways

- Without policies, every pod can reach every other pod across all projects.
- A NetworkPolicy selects pods and lists allowed peers and ports; once selected, everything else is dropped.
- Policies only allow and are additive; one item with two selectors means AND, two items mean OR.
- On OpenShift, allow the router and monitoring namespaces before applying a default deny, and allow DNS in egress rules.
- Test a blocked path as well as an allowed one, and use OVN ACL audit logs to find surprise drops.
- Next up is **Ingress**, which covers how HTTP traffic from outside the cluster reaches your Services and how it relates to OpenShift routes.
