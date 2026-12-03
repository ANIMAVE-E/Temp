# Labels & Selectors

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-labels-selectors

Harsh was a DevOps engineer at a food delivery startup in Gurugram. On a Friday evening a developer wanted to test a new payment flow against the payment gateway's sandbox. To save time, the developer copied the checkout Deployment YAML, renamed it to `checkout-test`, pointed it at sandbox API keys and applied it to the production project. The labels were copied too: `app: checkout`.

At 8:10 PM, right in the dinner rush, failed payment alerts started. About one in three checkout requests was going to the test pod, which sent real customer cards to a sandbox gateway that declined them. In 25 minutes 1,140 orders failed, worth about ₹4.6 lakh. Nobody had touched the checkout Service, so the first 15 minutes went into staring at the payment gateway's status page.

The Service had done exactly what it was told. Its selector said *send traffic to any pod labelled app=checkout*, and there were now three such pods. Labels and selectors are tiny pieces of YAML, but they decide which pods get traffic, which pods a Deployment owns and which pods a network policy protects.

![Map of this topic. A black header node reads Labels and Selectors and points to six parts. What labels are, key value tags. Selectors, equality and set based. Syntax rules, 63 characters and prefixes. Who uses selectors, Services, Deployments and policies. Everyday commands, oc label, -l and -L. And interview questions, what they really ask.](../images/openshift-labels-selectors/1796033528713-273241487.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Labels and Selectors Are

> 💡 **In one line**
> 
> Labels are key value tags you attach to OpenShift objects, and selectors are queries that pick objects by those tags, which is how Services, Deployments, ReplicaSets and network policies find the pods they work with.

A **label** lives in `metadata.labels` of any object: a pod, a node, a project, a Service. It has no meaning to OpenShift on its own. A **selector** gives it meaning. When a Service says `app: checkout`, it is not pointing at a named pod. It is asking the cluster, again and again, which pods carry that label right now.

This loose coupling is what makes OpenShift flexible. Pods come and go with new names and IPs, but their labels stay the same because they come from the Deployment's pod template. The selector keeps finding the right pods without anyone updating a list. The same loose coupling is what bit Harsh: any pod with the right label joins in, whether you meant it to or not.

> A selector does not know which pods you meant. It only knows which labels they have.

---

## 2. Label Syntax Rules

| Part | Rule | Example |
|---|---|---|
| Key prefix (optional) | A DNS subdomain up to 253 characters, followed by / | app.kubernetes.io/ |
| Key name | Up to 63 characters, letters, digits, dash, underscore and dot, starting and ending with a letter or digit | name, track, tier |
| Value | Up to 63 characters, same characters as the name, can be empty | checkout, stable, v2.4.1 |
| Reserved prefixes | kubernetes.io/ and k8s.io/ belong to Kubernetes itself | kubernetes.io/hostname |
| Case | Keys and values are case sensitive | Prod and prod are different |

Values cannot contain spaces, slashes or colons, so put long text like a Git URL or a description in an **annotation** instead, which is the next topic. Labels are for things you want to select and filter on.

---

## 3. Two Kinds of Selectors

**Equality based** selectors use `=`, `==` or `!=`. **Set based** selectors use `in`, `notin` and existence checks. A comma means AND: every condition must match. There is no OR between keys.

```bash
oc get pods -l app=checkout
oc get pods -l 'app=checkout,track!=test'
oc get pods -l 'env in (prod,staging)'
oc get pods -l 'track notin (test,canary)'
oc get pods -l canary
oc get pods -l '!canary'
```

*Plain key checks that the label exists, and `!key` checks that it does not. Quote set based selectors so the shell does not read the brackets or the exclamation mark.*

In YAML the same two styles appear as `matchLabels`, a simple map where every pair must match, and `matchExpressions`, a list of rules with the operators `In`, `NotIn`, `Exists` and `DoesNotExist`.

```yaml
selector:
  matchLabels:
    app: checkout
  matchExpressions:
    - key: track
      operator: In
      values: ["stable", "canary"]
    - key: quarantine
      operator: DoesNotExist
```

*This selector picks pods labelled app=checkout whose track is stable or canary and that have no quarantine label.*

---

## 4. Who Uses Selectors

| Object | Field | What it selects | Selector style |
|---|---|---|---|
| Service | spec.selector | Pods that receive traffic | Equality only, a simple map |
| Deployment and ReplicaSet | spec.selector | Pods it owns and counts | matchLabels and matchExpressions, immutable after create |
| NetworkPolicy | podSelector and namespaceSelector | Pods the policy applies to and allowed peers | matchLabels and matchExpressions |
| Pod spec | nodeSelector | Nodes the pod may run on | Equality only, a simple map |
| PodDisruptionBudget | spec.selector | Pods protected during drains | matchLabels and matchExpressions |
| oc commands | -l or --selector | Objects to list, label, delete or watch | Both styles |

Two of these deserve special care. A Service selector only supports the simple map, so you cannot say *not test* in a Service. And a Deployment's `spec.selector` cannot be changed once the Deployment exists. Its pod template labels must always include everything the selector asks for, but they may carry extra labels.

---

## 5. Harsh's Outage, Seen Through the Selector

![A black node for the Service checkout with selector app=checkout points to three pods. Two white nodes are checkout pod 1 and checkout pod 2, both labelled app=checkout. A yellow node is the checkout-test pod, also labelled app=checkout but using sandbox keys. All three point to a white EndpointSlice node: 3 pod IPs get traffic.](../images/openshift-labels-selectors/1796033530258-887501800.png)

*The Service selects by label, so a copied label quietly adds the test pod to production traffic.*

These are the commands that showed Harsh the real problem in under a minute. The outputs are from the production project on an OpenShift 4.x cluster; your names will differ.

```bash
oc get pods --show-labels
oc get endpointslices -l kubernetes.io/service-name=checkout
```

```plaintext
NAME                            READY   STATUS    RESTARTS   AGE   LABELS
checkout-5f7d9c6b8-kq2xz        1/1     Running   0          6d    app=checkout,pod-template-hash=5f7d9c6b8
checkout-5f7d9c6b8-zp7rt        1/1     Running   0          6d    app=checkout,pod-template-hash=5f7d9c6b8
checkout-test-84c6d7f9b-m2vxl   1/1     Running   0          31m   app=checkout,pod-template-hash=84c6d7f9b
NAME             ADDRESSTYPE   PORTS   ENDPOINTS                             AGE
checkout-7xq2m   IPv4          8080    10.128.2.41,10.129.0.77,10.131.1.19   214d
```

Three pods, three endpoints, and one of them only 31 minutes old. EndpointSlices are created by the control plane from the Service selector and carry the label `kubernetes.io/service-name`, which is why that query works.

---

## 6. The Fix, Step by Step

1. **Stop the bleeding:** `oc scale deployment checkout-test --replicas=0`. Endpoints drop to two within seconds.
2. **Add a distinguishing label to stable pods:** patch the checkout Deployment's pod template to add `track: stable`. The selector stays as it is, so this is allowed, and a normal rolling update follows.
3. **Wait for the rollout:** `oc rollout status deployment/checkout` until every pod carries the new label.
4. **Tighten the Service:** change its selector to `app: checkout` plus `track: stable`.
5. **Label test workloads differently:** test copies get `track: test` and live in a separate project.

```bash
oc scale deployment checkout-test --replicas=0
oc patch deployment checkout --type=merge -p '{"spec":{"template":{"metadata":{"labels":{"track":"stable"}}}}}'
oc rollout status deployment/checkout
oc patch service checkout --type=merge -p '{"spec":{"selector":{"app":"checkout","track":"stable"}}}'
```

*The order matters. If you tighten the Service before the pods carry the new label, the Service matches nothing and every request fails.*

![A white node, a pod in the project with its own labels, leads to a yellow question: has app=checkout? If no, it goes to a grey node, ignored by the Service, gets no traffic. If yes, it goes to a second yellow question: has track=stable? If no, it also goes to ignored by the Service. If yes, it goes to a black node, added to EndpointSlice, receives traffic.](../images/openshift-labels-selectors/1796033531535-755763221.png)

*Every key in the selector must match. One missing label is enough to keep a pod out.*

Harsh first tried to add `track` to the Deployment's selector as well, and the API refused:

```plaintext
The Deployment "checkout" is invalid: spec.selector: Invalid value: v1.LabelSelector{MatchLabels:map[string]string{"app":"checkout", "track":"stable"}, MatchExpressions:[]v1.LabelSelectorRequirement(nil)}: field is immutable
```

That error is normal. Adding labels to the template is enough for the Service. Changing a Deployment's selector means creating a new Deployment.

> 💡 **What changed**
> 
> No code changed and no pod was rebuilt. Harsh made the labels say precisely which pods are production checkout, and made the Service ask for exactly that. A copied YAML file can no longer join live traffic by accident.

---

## 7. Everyday Label Commands

| Command | What it does |
|---|---|
| oc get pods --show-labels | Shows every label in a LABELS column |
| oc get pods -L app,track | Adds one column per chosen label key |
| oc label pod NAME track=test | Adds a label |
| oc label pod NAME track=canary --overwrite | Changes an existing label value |
| oc label pod NAME track- | Removes the label, note the trailing dash |
| oc label namespace shop env=prod | Labels a project for namespaceSelector rules |
| oc get nodes -L topology.kubernetes.io/zone | Shows which zone each node is in |

> **Note**
> 
> Removing a label that a ReplicaSet selects on takes the pod out of that ReplicaSet. The ReplicaSet then creates a replacement, while the old pod keeps running alone for debugging. This is a known trick for quarantining a misbehaving pod, but remember to delete it afterwards.

Kubernetes also recommends a shared set of keys: `app.kubernetes.io/name`, `app.kubernetes.io/instance`, `app.kubernetes.io/version`, `app.kubernetes.io/component`, `app.kubernetes.io/part-of` and `app.kubernetes.io/managed-by`. The OpenShift web console Topology view uses `app.kubernetes.io/part-of` to group workloads into one application box.

---

## 8. Common Myths

**✅ Pros**

- Reality: Services pick pods by labels every time, so new pods with matching labels join automatically.
- Reality: a comma in a selector means AND; every listed label must match.
- Reality: you can add labels to a Deployment's pod template, but its selector is fixed after creation.
- Reality: labels are for selecting; long free text belongs in annotations.

**❌ Cons**

- Myth: a Service is linked to the specific pods that existed when it was created.
- Myth: a pod only needs to match one of the selector's labels.
- Myth: you can edit a Deployment's selector like any other field.
- Myth: labels are a good place to store descriptions and URLs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying YAML without changing labels | The copy joins the original's Service | Change labels and selectors on every copy |
| Using only app as the Service selector | Any pod with that app label gets traffic | Add a second key such as track or component |
| Tightening a Service before relabelling pods | No endpoints, every request fails | Label pods first, then change the selector |
| Editing a Deployment's selector | The API rejects it as immutable | Add template labels or create a new Deployment |
| Mixing Prod, prod and production | Selectors silently miss pods | Agree on a small set of lowercase values |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between labels and annotations? | Labels are short and selectable, annotations hold non identifying metadata |
| How does a Service find its pods? | Its selector matches pod labels, the control plane writes matching IPs to EndpointSlices |
| Equality versus set based selectors? | =, != versus in, notin, exists, and where each is allowed |
| Can you change a Deployment's selector? | No, it is immutable in apps/v1, template labels can grow |
| A Service sends traffic to the wrong pods. How do you debug it? | show-labels, describe the Service, list EndpointSlices, compare |

#### A weak answer and a strong one

> Labels are tags on pods and selectors are used to select them.

> Labels are key value pairs in metadata, and selectors query them. Services use equality selectors, while Deployments and network policies also allow set based ones. Every key must match, and a Deployment's selector is immutable. I once traced failed payments to a test Deployment copied with app=checkout, which joined the production Service. We added track=stable to the pods and to the Service selector.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local. It takes about 25 minutes.

- **Create:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=2` and `oc expose deployment web --port=8080`.
- **Look:** run `oc get pods --show-labels` and `oc get endpointslices -l kubernetes.io/service-name=web`.
- **Break it:** run a single pod with `oc run stray --image=registry.access.redhat.com/ubi9/httpd-24 --labels=app=web` and watch the endpoints grow to three.
- **Quarantine:** remove the label from one Deployment pod with `oc label pod NAME app-` and watch the ReplicaSet create a new pod.
- **Clean up:** delete the stray pods, the Service and the Deployment.

---

## 12. Key Takeaways

- Labels are short key value tags; selectors are queries over them, and every key in a selector must match.
- Services, ReplicaSets, Deployments, network policies and nodeSelectors all find their targets through labels.
- Service selectors are equality only; Deployment selectors allow set based rules but cannot change after creation.
- Debug traffic problems with --show-labels and the Service's EndpointSlices, and relabel pods before tightening a Service.
- Next up is **Annotations**, which covers the other kind of metadata, the free text notes that tools and people attach to objects without using them for selection.
