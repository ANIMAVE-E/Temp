# Network isolation

*OpenShift › Security & Compliance Advanced*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-network-isolation

Ayaan was a platform engineer at a payment aggregator in Chennai. The company ran one large OpenShift cluster with about 60 projects and 340 pods: the card vault that stored tokenised card data, the UPI switch, internal dashboards and even the marketing team's content site. Once a year a PCI DSS assessor tested the setup, and this year the assessor asked for a pod in the marketing project to try a few connections.

From inside the content site pod, one `curl` to `card-vault.card-vault.svc:8443` returned a 200 in 40 milliseconds. A second `curl` to a random server on the internet worked too. The assessor wrote it up as a critical finding: a compromised marketing website could reach the card vault directly and send data anywhere. The company had 30 days to fix it or lose its compliance status, and with it the right to process card payments.

Nothing was misconfigured. OpenShift, like Kubernetes, starts with a flat network where every pod can reach every other pod. Isolation is something you add, layer by layer.

![Map of this topic. A black header node reads Network isolation and points to six parts. The flat default: every pod reaches every pod. NetworkPolicy basics: default deny, then allow. Testing isolation: prove it with curl. AdminNetworkPolicy: cluster wide guardrails. EgressFirewall: control traffic leaving. Interview questions: what they really ask.](../images/openshift-network-isolation/1796022959358-227403153.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Network Isolation Means on OpenShift

> 💡 **In one line**
> 
> Network isolation is controlling which pods, projects and outside addresses are allowed to talk to each other, so that a breach in one workload cannot spread to the rest of the cluster or send data anywhere it likes.

OpenShift 4 uses **OVN-Kubernetes** as its default network plugin; the older OpenShift SDN plugin has been removed from current releases. OVN-Kubernetes gives every pod an IP on the cluster network, by default from `10.128.0.0/14`, and routes traffic between any two pods unless a policy says otherwise.

That default is great for getting started and bad for a shared cluster. Isolation has two directions:

- **Ingress:** who is allowed to connect *to* a pod. Stops the content site from reaching the card vault.
- **Egress:** where a pod is allowed to connect *out* to. Stops a compromised pod from sending data to the internet.

---

## 2. The Tools and Who Owns Them

| Tool | Scope | Who writes it | Typical use |
|---|---|---|---|
| NetworkPolicy | One namespace | Project owners | Default deny, allow app to database |
| AdminNetworkPolicy | Whole cluster | Cluster admins | Rules that project owners cannot override |
| BaselineAdminNetworkPolicy | Whole cluster, one object named default | Cluster admins | A fallback for namespaces with no policies |
| EgressFirewall | One namespace, one object named default | Cluster admins | Allow only listed outside hosts or CIDRs |
| EgressIP | Selected namespaces or pods | Cluster admins | A fixed source IP for partner allow lists |
| UserDefinedNetwork | One namespace or a group of them | Cluster admins | A separate pod network per tenant on newer releases |

The first three are evaluated in tiers. Knowing the order is what lets a platform team set guardrails while app teams keep control of their own rules.

![Evaluation order for traffic to a pod, from top to bottom. Traffic to a pod, card-vault on port 8443, first meets AdminNetworkPolicy in yellow, set by the cluster admin and checked by priority. If it matches Allow or Deny, the decision is final and lower tiers are skipped, shown in black. If it matches Pass or nothing, traffic moves to NetworkPolicy in yellow, the project owner rules. If no NetworkPolicy selects the pod, traffic moves to BaselineAdminNetworkPolicy, the cluster wide fallback. If nothing matches there either, the traffic is allowed, the flat default shown in grey.](../images/openshift-network-isolation/1796022960079-97678068.png)

*Admin rules first, project rules in the middle, the baseline last.*

---

## 3. A Baseline Set of NetworkPolicies

NetworkPolicies are allow lists. The moment any policy selects a pod for ingress, only traffic that some policy allows can reach it. The usual pattern is to deny everything, then open exactly what the project needs.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: card-vault
spec:
  podSelector: {}
  policyTypes:
    - Ingress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-same-namespace
  namespace: card-vault
spec:
  podSelector: {}
  ingress:
    - from:
        - podSelector: {}
```

*An empty `podSelector` means every pod in the namespace. The second policy lets pods in card-vault talk to each other.*

On OpenShift you almost always need two more. Without them, routes stop working and Prometheus can no longer scrape your metrics. OpenShift labels its own router and monitoring namespaces with policy groups so you can select them cleanly.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-from-openshift-ingress
  namespace: card-vault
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
  namespace: card-vault
spec:
  podSelector: {}
  policyTypes:
    - Ingress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              network.openshift.io/policy-group: monitoring
```

*Traffic through a Route arrives from the router pods, so it needs its own allow rule.*

```bash
oc apply -f card-vault-policies.yaml
oc get networkpolicy -n card-vault
```

```plaintext
NAME                              POD-SELECTOR   AGE
allow-from-openshift-ingress      <none>         12s
allow-from-openshift-monitoring   <none>         12s
allow-same-namespace              <none>         12s
default-deny-all                  <none>         12s
```

`<none>` in POD-SELECTOR means the policy applies to every pod in the namespace. Policies add up: a connection is allowed if any one of them allows it.

---

## 4. Testing Isolation with curl

A policy you have not tested is a guess. Run the same check the assessor ran, from a pod in another project.

```bash
oc exec -n marketing-cms deploy/cms -- \
  curl -sk -m 3 -o /dev/null -w '%{http_code}\n' \
  https://card-vault.card-vault.svc:8443/health
```

*`-m 3` gives up after three seconds. `-w '%{http_code}'` prints only the HTTP status.*

Before the policies, the output was `200`. After them, on Ayaan's cluster it looked like this:

```plaintext
000
command terminated with exit code 28
```

Status `000` means no HTTP response at all, and curl exit code 28 is a timeout. Blocked traffic is silently dropped, so you see a timeout, not a "connection refused". Now check the allowed path still works:

```bash
oc exec -n card-vault deploy/tokenizer -- \
  curl -sk -m 3 -o /dev/null -w '%{http_code}\n' \
  https://card-vault.card-vault.svc:8443/health
```

```plaintext
200
```

> **Note**
> 
> A pod whose image has no curl is common. Use `oc debug` or a small test pod with a network tools image in the same namespace, and delete it afterwards.

---

## 5. Cluster Guardrails with AdminNetworkPolicy

NetworkPolicies live inside a project, so anyone with admin rights on that project can delete them. For PCI scoped namespaces, Ayaan needed rules a project admin could not undo. That is what `AdminNetworkPolicy` (ANP) is for. It is cluster scoped, supported with OVN-Kubernetes, and only cluster admins can create it.

```yaml
apiVersion: policy.networking.k8s.io/v1alpha1
kind: AdminNetworkPolicy
metadata:
  name: protect-pci-namespaces
spec:
  priority: 10
  subject:
    namespaces:
      matchLabels:
        compliance: pci
  ingress:
    - name: allow-from-router
      action: Allow
      from:
        - namespaces:
            matchLabels:
              policy-group.network.openshift.io/ingress: ""
    - name: allow-from-monitoring
      action: Allow
      from:
        - namespaces:
            matchLabels:
              network.openshift.io/policy-group: monitoring
    - name: allow-between-pci
      action: Pass
      from:
        - namespaces:
            matchLabels:
              compliance: pci
    - name: deny-everything-else
      action: Deny
      from:
        - namespaces: {}
```

*Rules are checked top to bottom. `Pass` hands the decision to the project's own NetworkPolicies, so PCI teams still control traffic among themselves.*

- **priority:** 0 to 99 in practice; a lower number wins when two ANPs match the same traffic.
- **subject:** the namespaces (and optionally pods) this policy protects; here every namespace labelled `compliance=pci`.
- **action:** `Allow` and `Deny` are final; `Pass` skips to the NetworkPolicy tier.

```bash
oc label namespace card-vault compliance=pci
oc label namespace upi-switch compliance=pci
```

---

## 6. Controlling Egress with EgressFirewall

The second finding was egress: the content site could reach any address on the internet. OVN-Kubernetes has a dedicated resource for traffic leaving the cluster. Each namespace can have one `EgressFirewall`, and it must be named `default`.

```yaml
apiVersion: k8s.ovn.org/v1
kind: EgressFirewall
metadata:
  name: default
  namespace: card-vault
spec:
  egress:
    - type: Allow
      to:
        dnsName: api.partnerbank.example.com
    - type: Allow
      to:
        cidrSelector: 10.20.0.0/16
    - type: Deny
      to:
        cidrSelector: 0.0.0.0/0
```

*Rules are evaluated in order and the first match wins. The partner bank API and the internal data centre range are allowed; everything else outside the cluster is dropped.*

![Egress decision from top to bottom. A pod in the payments namespace opens a connection out. The EgressFirewall in yellow checks its rules in order. If the destination matches an Allow rule, the connection goes out to the partner bank API, shown in black. If it matches a Deny rule, the traffic is dropped and curl times out, shown in grey.](../images/openshift-network-isolation/1796022960785-723510813.png)

*Egress rules are an allow list for the outside world.*

If the partner bank also needs to allow list your traffic, pair this with an `EgressIP` so connections from that namespace leave with one fixed source address instead of whichever node the pod is on.

---

## 7. Making It the Default for Every New Project

Policies written by hand get forgotten on the next project. OpenShift lets you change the template used when someone runs `oc new-project`.

```bash
oc adm create-bootstrap-project-template -o yaml > template.yaml
```

*Writes the built in template. Add the four NetworkPolicies from section 3 to its `objects` list, without a namespace field, then create it in openshift-config.*

```bash
oc create -f template.yaml -n openshift-config
oc patch project.config.openshift.io/cluster --type=merge \
  -p '{"spec":{"projectRequestTemplate":{"name":"project-request"}}}'
```

Here is how Ayaan's team closed the finding in 30 days.

1. **Map the traffic:** listed which services each PCI app really called, using flow data from the Network Observability Operator and the app configs.
2. **Roll out the baseline:** applied default deny plus same namespace, router and monitoring policies to every project, starting with non production.
3. **Add allow rules:** wrote narrow policies for the real flows, such as the API gateway to the UPI switch on port 8080.
4. **Lock PCI namespaces:** labelled them `compliance=pci` and applied the AdminNetworkPolicy.
5. **Restrict egress:** EgressFirewall on PCI and marketing namespaces, with an EgressIP for the bank.
6. **Prove it:** reran the assessor's curl tests and saved the outputs as evidence.

> 💡 **Ayaan's result**
> 
> On the retest, the curl from the content site to the card vault returned 000 with exit code 28, and the call to a random internet server timed out too. The assessor closed the finding. New projects now start with default deny, so the fix does not depend on anyone remembering it.

---

## 8. Common Myths

**✅ Pros**

- Reality: by default every pod can reach every other pod across all projects.
- Reality: NetworkPolicies only allow; denial comes from a pod being selected with no matching rule.
- Reality: project admins can delete their own NetworkPolicies, so guardrails belong in AdminNetworkPolicy.
- Reality: a NetworkPolicy without Egress in policyTypes leaves outbound traffic fully open.

**❌ Cons**

- Myth: separate projects are already isolated from each other on the network.
- Myth: you can write a NetworkPolicy rule that explicitly denies one source.
- Myth: NetworkPolicies set by the platform team are safe from project admins.
- Myth: once a namespace has a default deny policy, nothing can leave it either.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Default deny without the router policy | Every Route returns a 503 from the router | Add allow-from-openshift-ingress with the policy group label |
| Default deny without the monitoring policy | Metrics vanish and alerts go quiet | Add allow-from-openshift-monitoring |
| Denying egress and forgetting DNS | Every hostname lookup fails inside the pod | Allow egress to the openshift-dns namespace on TCP and UDP 5353 |
| Testing only the blocked path | A typo silently breaks the allowed path | Test both what should fail and what should work |
| Creating namespaces with oc create namespace | The project template, and its policies, is skipped | Use oc new-project or apply policies in GitOps |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Are OpenShift projects isolated by default? | No, the pod network is flat until policies are applied |
| How do you set up isolation for a new project? | Default deny, same namespace, router and monitoring policies, via the project template |
| NetworkPolicy vs AdminNetworkPolicy? | Namespace scoped and owned by teams vs cluster scoped, prioritised, owned by admins |
| How do you restrict traffic to the internet? | EgressFirewall named default, ordered Allow and Deny rules, EgressIP if needed |
| How do you prove a policy works? | curl from allowed and blocked pods, expect a timeout for blocked traffic |

#### A weak answer and a strong one

> Every project in OpenShift is separate, and you can add network policies if you want more security.

> The pod network is flat by default, so I start every project with default deny, allow same namespace, and allow from the ingress and monitoring policy groups, baked into the project template. For guardrails teams cannot remove, I use an AdminNetworkPolicy on namespaces labelled for PCI, with Pass for flows the teams own. Egress goes through an EgressFirewall that only allows the partner APIs. I verify with curl from both sides; that is how we closed a PCI finding in 30 days.

The strong answer corrects the false assumption, names the exact policies, shows the tiers and ends with proof and a result.

---

## 11. Try This Today

You can do this in about 30 minutes on the free Developer Sandbox for Red Hat OpenShift, which lets you create NetworkPolicies in your own projects.

- **Deploy two apps:** run `oc new-app --name=web registry.access.redhat.com/ubi9/httpd-24` and a second one called `client` with the same image.
- **Test the flat network:** `oc exec deploy/client -- curl -s -m 3 -o /dev/null -w '%{http_code}\n' http://web:8080` should print 200.
- **Apply default deny:** apply the default-deny-all policy from section 3 and run the same curl; expect 000 and exit code 28.
- **Open one path:** write a policy that allows only pods labelled `deployment=client` to reach `web` on port 8080, and confirm it works again.

---

## 12. Key Takeaways

- OpenShift starts with a flat pod network; isolation is something you add.
- Default deny plus same namespace, router and monitoring policies is the standard baseline.
- AdminNetworkPolicy gives cluster admins guardrails that project admins cannot remove; BaselineAdminNetworkPolicy is the fallback.
- EgressFirewall controls traffic leaving the cluster, with ordered Allow and Deny rules.
- Always prove isolation with curl from both the blocked and the allowed side.
- Next up is **Pod security**, which covers how OpenShift controls what a pod is allowed to do on its node, through security context constraints and pod security admission.
