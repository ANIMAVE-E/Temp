# Annotations

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-annotations

Samar was the only platform engineer at a grocery delivery startup in Hyderabad. The company ran 30 services on a small OpenShift cluster, and the busiest one was `cart-api`, which worked out delivery fees. A month earlier the team had moved every app from the old DeploymentConfig objects to plain Kubernetes Deployments, because Red Hat had deprecated DeploymentConfigs. The move looked clean. Pods ran, Routes answered, nobody complained.

Then on a Friday at 7:40 PM, right in the dinner rush, a bug started charging a ₹49 delivery fee on orders that should have been free above ₹199. The developer pushed a fixed image within ten minutes. The build finished, the new image landed on the `cart-api:prod` tag, and nothing happened. The old pods kept running. For 26 minutes, about 3,100 orders paid a fee they should not have paid, and the refund cost the company close to ₹1.5 lakh.

When Samar finally forced a rollout by hand and then tried to check the history, every revision said `<none>` under CHANGE-CAUSE. Nobody could tell which revision was the last good one. Both problems came from the same place: a few missing lines of metadata called **annotations**.

![Map of this topic. A black header node called Annotations points to six parts. What annotations are, notes and not selectors. Image triggers, a rollout on a new image. Who reads them, controllers, the router and people. Rollout history, a change-cause that helps. oc annotate, to add, overwrite and remove. And interview questions, what they really ask, shown in grey.](../images/openshift-annotations/1796033099829-226950411.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Annotations Actually Are

> 💡 **In one line**
> 
> An annotation is a key value pair of plain text stored under `metadata.annotations` on any OpenShift object, used to attach information or instructions that tools and people read, but that can never be used to select objects.

Every object in OpenShift, from a Pod to a Project to a Route, has a `metadata` block. Labels live there and so do annotations. Labels exist so that selectors can find groups of objects. Annotations exist for everything else: who owns the app, why it changed, which image to follow, how long the router should wait.

A few rules apply to every annotation:

- **Keys:** an optional prefix that looks like a DNS name, then a slash, then a name of up to 63 characters. In `image.openshift.io/triggers`, the prefix is `image.openshift.io` and the name is `triggers`.
- **Values:** always strings. They can be long and can hold JSON, URLs, spaces and symbols. Numbers and booleans must be quoted in YAML.
- **Size:** all annotations on one object together must stay under 256 KiB, or the API server rejects the object.
- **Prefixes:** `kubernetes.io`, `k8s.io` and `openshift.io` prefixes belong to the platform. Your own keys should use your company domain, such as `platform.example.com/owner`.

---

## 2. Labels or Annotations: How to Choose

The two look almost the same in YAML, so beginners mix them up. This table settles it.

| Question | Labels | Annotations |
|---|---|---|
| Can a selector match it? | Yes, Services, Deployments and oc get -l use them | No, never |
| Value limits | Up to 63 characters, letters, digits, dash, dot, underscore | Any string, up to 256 KiB in total |
| Typical content | app=cart-api, env=prod, tier=backend | Owner, runbook URL, JSON config, change reason |
| Who mostly reads it | Selectors and the scheduler | Controllers, the router, the console, humans |
| Effect of a typo | A Service may lose its pods | A feature silently does nothing |

A simple test works every time. If you will ever want to say "give me all objects where this is true", use a label. If you only want to read the value once you already have the object, use an annotation.

---

## 3. Who Writes Annotations and Who Reads Them

Annotations are a shared notice board. Three kinds of writers put notes on it, and several readers act on what they find.

![Writers and readers of annotations. On the top row are three writers: you and Git, which add owner and change-cause notes; oc commands such as set triggers and rollout restart; and the platform itself, shown in grey, which writes SCC ranges and revision numbers. All three point to a black node, metadata.annotations, strings stored in etcd. That node points to three readers: the trigger controller, which reads image.openshift.io/triggers, in yellow; the router, which reads haproxy.router.openshift.io keys, in yellow; and people and the console, which read display names and runbook links, in white.](../images/openshift-annotations/1796033100818-59279480.png)

*The API server only stores annotations. Meaning comes from whoever reads them.*

| Annotation key | Usually on | Who acts on it |
|---|---|---|
| image.openshift.io/triggers | Deployment, StatefulSet | Trigger controller updates the container image |
| kubernetes.io/change-cause | Deployment | Shown by oc rollout history |
| kubectl.kubernetes.io/restartedAt | Pod template | Written by oc rollout restart, causes a new rollout |
| haproxy.router.openshift.io/timeout | Route | Router sets the HAProxy server timeout |
| openshift.io/display-name | Project | Web console shows a friendly name |
| openshift.io/sa.scc.uid-range | Namespace | Set by the platform, used by SCCs to pick user IDs |
| deployment.kubernetes.io/revision | Deployment, ReplicaSet | Written by the Deployment controller |

Notice that some are yours to set and some are set by the platform. Never edit platform owned ones like the SCC ranges or the revision number. Controllers will either overwrite your change or, worse, act on a wrong value.

---

## 4. Working With oc annotate

The main command is `oc annotate`, and the same syntax works with `kubectl annotate`. The outputs below are from an OpenShift 4 cluster; your names will differ.

#### Add an annotation

```bash
oc annotate deployment/cart-api platform.example.com/owner=checkout-team -n grocery-prod
```

```plaintext
deployment.apps/cart-api annotated
```

#### Change an existing value

If the key already exists, `oc annotate` refuses to change it unless you pass `--overwrite`. That protects you from replacing a value by accident.

```bash
oc annotate deployment/cart-api platform.example.com/owner=payments-team -n grocery-prod
```

```plaintext
error: --overwrite is false but found the following declared annotation(s): 'platform.example.com/owner' already has a value (checkout-team)
```

```bash
oc annotate deployment/cart-api platform.example.com/owner=payments-team --overwrite -n grocery-prod
```

#### Read one value and remove a key

```bash
oc get deployment cart-api -n grocery-prod -o jsonpath='{.metadata.annotations.platform\.example\.com/owner}{"\n"}'
oc annotate deployment/cart-api platform.example.com/owner- -n grocery-prod
```

*Dots inside the key must be escaped with a backslash in jsonpath. A trailing dash after the key removes it.*

```plaintext
payments-team
deployment.apps/cart-api annotated
```

#### Annotations the platform wrote

Projects are a good place to see both kinds side by side. Samar created the project with `oc new-project grocery-prod --display-name="Grocery Production" --description="Cart and checkout APIs"`, which turns those flags into annotations. The SCC lines were added by OpenShift.

```bash
oc get namespace grocery-prod -o yaml | grep -A6 'annotations:'
```

```plaintext
  annotations:
    openshift.io/description: Cart and checkout APIs
    openshift.io/display-name: Grocery Production
    openshift.io/requester: samar
    openshift.io/sa.scc.mcs: s0:c27,c19
    openshift.io/sa.scc.supplemental-groups: 1000740000/10000
    openshift.io/sa.scc.uid-range: 1000740000/10000
```

---

## 5. Annotations That Drive Behaviour: Image Triggers

This is the part that hurt Samar. A DeploymentConfig had image change triggers built into its spec. A plain Kubernetes Deployment has no such field. OpenShift fills the gap with one annotation, `image.openshift.io/triggers`, which the trigger controller inside the OpenShift controller manager watches.

![Image trigger flow in two rows. Top row: a build pushes a new image so the cart-api:prod tag moves; the ImageStream tag now points to a new sha256 digest; the trigger controller reads the annotation, highlighted in yellow. Bottom row: the controller patches the image in the pod template, highlighted in yellow; the Deployment creates a new ReplicaSet and does a rolling update; and the fix is live in about 90 seconds, shown in black.](../images/openshift-annotations/1796033101629-704306781.png)

*With the annotation in place, a new image on the tag starts a rollout without anyone running a command.*

The easy way to add it is `oc set triggers`, which writes the annotation for you:

```bash
oc set triggers deployment/cart-api --from-image=cart-api:prod -c cart-api -n grocery-prod
oc get deployment cart-api -n grocery-prod -o jsonpath='{.metadata.annotations.image\.openshift\.io/triggers}{"\n"}'
```

*`--from-image` names the ImageStream tag to follow and `-c` names the container whose image should change.*

```plaintext
[{"from":{"kind":"ImageStreamTag","name":"cart-api:prod"},"fieldPath":"spec.template.spec.containers[?(@.name==\"cart-api\")].image"}]
```

In a GitOps setup the annotation belongs in the manifest itself. Here is the Deployment Samar committed after the incident, with the trigger, the change reason and two team annotations.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cart-api
  namespace: grocery-prod
  labels:
    app: cart-api
  annotations:
    image.openshift.io/triggers: >-
      [{"from":{"kind":"ImageStreamTag","name":"cart-api:prod"},"fieldPath":"spec.template.spec.containers[?(@.name==\"cart-api\")].image"}]
    kubernetes.io/change-cause: "free delivery above 199, fixes fee bug"
    platform.example.com/owner: checkout-team
    platform.example.com/runbook: https://wiki.example.com/runbooks/cart-api
spec:
  replicas: 4
  selector:
    matchLabels:
      app: cart-api
  template:
    metadata:
      labels:
        app: cart-api
    spec:
      containers:
        - name: cart-api
          image: image-registry.openshift-image-registry.svc:5000/grocery-prod/cart-api:prod
          ports:
            - containerPort: 8080
```

*The value of the trigger annotation is a JSON array written as one YAML string. `fieldPath` picks the container by name.*

> **Note**
> 
> When the trigger fires, the controller replaces the image field with the resolved registry address and digest. If Argo CD or another GitOps tool also manages that field, the two will fight. Teams using GitOps usually let the pipeline update the image tag in Git instead and skip the trigger.

---

## 6. Rollout History With change-cause

The Deployment controller copies the Deployment's annotations to the ReplicaSet of the current revision. `oc rollout history` then prints the `kubernetes.io/change-cause` value next to each revision. Without it, the history looks like this:

```bash
oc rollout history deployment/cart-api -n grocery-prod
```

*The output below is trimmed to the last three revisions.*

```plaintext
deployment.apps/cart-api 
REVISION  CHANGE-CAUSE
7         <none>
8         <none>
9         <none>
```

The old `--record` flag that used to fill this column is deprecated, so set the annotation yourself, right after the change or in the same manifest. Order matters. If you annotate first and change the image later, the note lands on the old revision.

```bash
oc set image deployment/cart-api cart-api=image-registry.openshift-image-registry.svc:5000/grocery-prod/cart-api@sha256:4be1c7d9e2a0 -n grocery-prod
oc annotate deployment/cart-api kubernetes.io/change-cause="free delivery above 199, fixes fee bug" --overwrite -n grocery-prod
oc rollout history deployment/cart-api -n grocery-prod
```

*The digest is shortened here for reading; a real one has 64 hex characters. The history output below is trimmed to the last three revisions.*

```plaintext
deployment.apps/cart-api image updated
deployment.apps/cart-api annotated
deployment.apps/cart-api 
REVISION  CHANGE-CAUSE
8         <none>
9         <none>
10        free delivery above 199, fixes fee bug
```

Now a rollback is a decision, not a guess: `oc rollout undo deployment/cart-api --to-revision=9 -n grocery-prod`.

---

## 7. Samar's Evening, Replayed Properly

Here is the same Friday once the annotations are in place. The whole fix takes under five minutes.

1. **Push the fix:** the developer's build pushes a new image, and `cart-api:prod` moves to the new digest.
2. **Let the trigger work:** the trigger controller sees the tag change and patches the Deployment. A rolling update starts on its own.
3. **Record the reason:** the pipeline runs `oc annotate` with a clear change-cause right after the rollout begins.
4. **Watch it finish:** `oc rollout status deployment/cart-api -n grocery-prod` ends with *successfully rolled out* in about 90 seconds.
5. **Know the way back:** `oc rollout history` shows every revision with a reason, so a rollback target is obvious.
6. **Find the owner fast:** `platform.example.com/owner` and the runbook link tell the on call engineer whom to call.

Samar also wrote a small script for the weekly review that lists every Deployment without an owner annotation:

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:-grocery-prod}"

oc get deployments -n "$ns" -o json \
  | jq -r '.items[]
      | select(.metadata.annotations["platform.example.com/owner"] == null)
      | .metadata.name'
```

*Pass a project name, or it checks grocery-prod. It needs jq installed.*

```plaintext
coupon-worker
sms-notifier
```

> 💡 **What changed**
> 
> No new tools and no new code in the app. The cluster already had a controller waiting for instructions. Samar simply wrote those instructions down as annotations, and the next fix went live in 90 seconds instead of 26 minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: annotations change real behaviour when a controller or the router reads them.
- Reality: selectors can only use labels, so annotations cannot route traffic or group pods.
- Reality: the change-cause column stays empty unless you or your pipeline set it.
- Reality: Deployments need the image.openshift.io/triggers annotation to follow ImageStreams.

**❌ Cons**

- Myth: annotations are only comments, so a typo in one is harmless.
- Myth: you can select pods by annotation if you write the selector carefully.
- Myth: OpenShift fills in the rollout history for you.
- Myth: a Deployment follows ImageStream tags the same way a DeploymentConfig did.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Migrating DeploymentConfigs without the trigger annotation | New images never roll out | Run oc set triggers or add image.openshift.io/triggers in Git |
| Putting owner or runbook URLs in labels | Values hit the 63 character limit or are rejected | Keep long text in annotations |
| Annotating change-cause before the change | The note lands on the old revision | Annotate after the change or in the same manifest |
| Misspelling an annotation key | No error, the feature just does nothing | Copy keys from the docs and read them back with jsonpath |
| Editing platform annotations like SCC ranges | Pods fail to start or get odd user IDs | Leave openshift.io and kubernetes.io keys you did not set alone |

---

## 10. Interview Questions on This Topic

Annotations come up in OpenShift and Kubernetes interviews, often right after a question on labels.

| Question | What a strong answer includes |
|---|---|
| Labels vs annotations? | Labels for selection with strict limits, annotations for any string data, never selectable |
| How does a Deployment follow an ImageStream? | The image.openshift.io/triggers annotation, set with oc set triggers |
| How do you record why a rollout happened? | kubernetes.io/change-cause, visible in oc rollout history, --record is deprecated |
| What does oc rollout restart change? | It sets kubectl.kubernetes.io/restartedAt on the pod template, which starts a rollout |
| Give a platform written annotation | openshift.io/sa.scc.uid-range on a namespace, used by SCCs |

#### A weak answer and a strong one

> Annotations are like labels but for extra information. They are not very important.

> Annotations are string key value pairs in metadata that can never be selected, so they hold things like owners, runbook URLs and JSON. Controllers act on some of them. On OpenShift, the image.openshift.io/triggers annotation makes a Deployment roll out when an ImageStream tag moves. We lost 26 minutes once because that annotation was missing after a DeploymentConfig migration, so now we add it in Git and set change-cause on every rollout.

The strong answer draws the line with labels, names a real annotation that changes behaviour and ends with a concrete story. That last part invites follow up questions the candidate can actually answer.

---

## 11. Try This Today

You can practise all of this for free in the Developer Sandbox for Red Hat OpenShift, or on OpenShift Local on your laptop. Plan for about 30 minutes.

- **Create an app:** `oc create deployment hello --image=registry.access.redhat.com/ubi9/httpd-24` in your project.
- **Annotate it:** add an owner key with your own prefix, try to change it without `--overwrite`, read the error, then overwrite it.
- **Restart and look:** run `oc rollout restart deployment/hello`, then `oc get deployment hello -o yaml` and find `restartedAt` in the pod template.
- **Record a cause:** set `kubernetes.io/change-cause`, restart again and check `oc rollout history deployment/hello`.
- **Bonus:** import an image with `oc import-image hello:prod --from=registry.access.redhat.com/ubi9/httpd-24 --confirm`, run `oc set triggers` and read the annotation back with jsonpath.

---

## 12. Key Takeaways

- Annotations are string key value pairs in metadata that hold information and instructions, and selectors can never use them.
- Use labels for grouping and selection, and annotations for owners, runbooks, JSON and change reasons.
- Some annotations drive behaviour: image.openshift.io/triggers makes a Deployment follow an ImageStream tag.
- Set kubernetes.io/change-cause after each change so oc rollout history tells you where to roll back.
- Leave platform owned keys like openshift.io/sa.scc.uid-range and deployment.kubernetes.io/revision alone.
- Next up is **Control Plane**, which opens Module 2 and shows the nodes and components that store all this metadata and act on it.
