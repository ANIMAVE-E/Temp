# Labels

*OpenShift › Projects & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-labels

Yash was the DevOps engineer at an online test prep company in Noida. Their OpenShift cluster ran a `student-portal` deployment with 4 pods, behind a Service called `frontend` and a public route. One week before a big mock exam, a developer built a new `admin-portal` for staff by copying the student portal's YAML, changing the name and image, and deploying it with 2 pods in the same project.

On exam morning, 40,000 students logged in at 9 AM. About one request in three came back with a 404 page that nobody recognised. For 35 minutes the support chat filled with screenshots, and 1,800 students lost time on a timed paper. The pods were healthy, the route was fine and CPU was low. Yash finally ran one command and saw the problem: the admin pods still carried the label `app=frontend`, so the Service sent student traffic to them too.

Nothing was broken in the code. Two small key value tags were the same when they should have been different. This topic is about those tags, called labels, and how almost everything in OpenShift uses them to find everything else.

![Map of this topic. A black header node reads Labels and points to six parts. What labels are, key value tags on objects. Syntax rules, prefixes and 63 characters. Selectors, how objects find each other. Everyday oc commands, add, change, remove and filter. Recommended labels, the app.kubernetes.io keys. And interview questions, what they really ask.](../images/openshift-labels/1796027102301-98857395.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Labels Are

> 💡 **In one line**
> 
> Labels are short key value pairs attached to OpenShift objects such as pods, deployments, services, nodes and namespaces, and selectors use them to pick a group of objects, which is how Services find pods, controllers own pods and oc commands filter results.

Labels live under `metadata.labels` on any object. They carry no behaviour by themselves. Their power comes from **selectors**: a Service, a Deployment, a NetworkPolicy or a single `oc get` command says "give me every object whose labels match this", and OpenShift answers at that moment.

That loose coupling is deliberate. A Service never stores a list of pod names. It stores a selector, so pods can come and go during a rollout and the Service keeps working. The flip side is that any pod with matching labels gets traffic, even one you never meant to include.

> In OpenShift, objects do not point at each other by name. They find each other by labels.

---

## 2. Label Syntax Rules

Labels look simple, but the API server enforces a few rules, and errors here show up as rejected YAML.

| Part | Rule | Example |
|---|---|---|
| Key name | Up to 63 characters; letters, digits, dash, underscore, dot; starts and ends with a letter or digit | tier, cost-centre |
| Key prefix | Optional DNS style name up to 253 characters, followed by a slash | app.kubernetes.io/name |
| Reserved prefixes | kubernetes.io/ and k8s.io/ belong to the platform | kubernetes.io/metadata.name |
| Value | Up to 63 characters, same characters as the name, may be empty | student-portal, 3.4.0 |
| Not allowed in values | Spaces, slashes, colons and long text | Put those in annotations instead |

Numbers like versions must be quoted in YAML, for example `app.kubernetes.io/version: "3.4.0"`, because label values are always strings.

---

## 3. How Selectors Connect Objects

Two kinds of selectors exist. **Equality based** selectors use `=`, `==` and `!=`. **Set based** selectors use `in`, `notin`, and a bare key to test whether it exists. A Service uses a simple equality map. Deployments, ReplicaSets and NetworkPolicies use `matchLabels` and can add `matchExpressions` for set based rules.

![How a Service selector caused Yash's bug, from top to bottom. A yellow node: Service frontend with selector app=frontend. It points to two pod groups: white student-portal pods labelled app=frontend, and grey admin-portal pods labelled app=frontend, copied by mistake. Both feed a white EndpointSlice node holding every matching pod IP. That leads to a black node: traffic split across both, 1 in 3 students hits the wrong app.](../images/openshift-labels/1796027102943-535376809.png)

*A Service sends traffic to every pod its selector matches, wanted or not.*

Deployments use labels in two places, and they must agree. `spec.selector` says which pods the Deployment owns, and `spec.template.metadata.labels` are the labels new pods get. If the selector does not match the template labels, the API server rejects the Deployment. In `apps/v1` the selector is also immutable after creation, so choose it carefully.

---

## 4. Yash's Bug, Found and Fixed

This is the command that ended the search. The output is from an OpenShift 4 project; your pod names will differ.

```bash
oc get pods -n exams --show-labels
oc describe svc frontend -n exams | grep Selector
oc get endpointslices -n exams -l kubernetes.io/service-name=frontend
```

```plaintext
NAME                             READY   STATUS    RESTARTS   AGE   LABELS
admin-portal-5f6b7d9c4-m8zrt     1/1     Running   0          2d    app=frontend,pod-template-hash=5f6b7d9c4
admin-portal-5f6b7d9c4-q2lwd     1/1     Running   0          2d    app=frontend,pod-template-hash=5f6b7d9c4
student-portal-7c9d8b6f5-2xkqp   1/1     Running   0          9d    app=frontend,pod-template-hash=7c9d8b6f5
student-portal-7c9d8b6f5-8hvnr   1/1     Running   0          9d    app=frontend,pod-template-hash=7c9d8b6f5
student-portal-7c9d8b6f5-kd4tz   1/1     Running   0          9d    app=frontend,pod-template-hash=7c9d8b6f5
student-portal-7c9d8b6f5-wp7mx   1/1     Running   0          9d    app=frontend,pod-template-hash=7c9d8b6f5
Selector:          app=frontend
NAME             ADDRESSTYPE   PORTS   ENDPOINTS                                            AGE
frontend-8xk2p   IPv4          8080    10.128.2.41,10.128.4.17,10.131.0.22 + 3 more...      210d
```

Six endpoints for a service that should have four. Two of every six requests went to the admin portal, which had no student pages and returned 404. Yash fixed it in this order:

1. **Stop the bleeding:** `oc scale deployment/admin-portal -n exams --replicas=0`. Staff could wait; students could not. Errors stopped within a minute.
2. **Pick distinct labels:** each app gets its own `app.kubernetes.io/name`, plus a shared `app.kubernetes.io/part-of: exam-platform`.
3. **Recreate admin-portal:** its selector was immutable, so Yash deleted and recreated it from corrected YAML.
4. **Roll student-portal:** add the new labels to its template and Service selector together in one Git change.
5. **Verify:** the EndpointSlice for `frontend` listed exactly 4 IPs, and a route test of 200 requests returned 200 every time.
6. **Prevent it:** a pipeline check rejects any Deployment whose selector only uses the plain `app` key.

---

## 5. Everyday Label Commands

Most label work happens through `oc label` and the `-l` and `-L` flags.

```bash
oc label deployment/student-portal tier=web
oc label deployment/student-portal tier=frontend --overwrite
oc label deployment/student-portal tier-
oc get pods -L app.kubernetes.io/name,app.kubernetes.io/version
oc get pods -l 'app.kubernetes.io/part-of=exam-platform,app.kubernetes.io/component!=database'
oc get pods -l 'environment in (staging,uat)'
oc get pods -l '!canary'
```

*Add a label, change it with --overwrite, remove it with a trailing dash, show labels as columns, then filter with equality and set based selectors.*

```plaintext
deployment.apps/student-portal labeled
deployment.apps/student-portal labeled
deployment.apps/student-portal unlabeled
NAME                             READY   STATUS    RESTARTS   AGE   NAME             VERSION
student-portal-6d8f7b9c5-4mzkq   1/1     Running   0          3h    student-portal   3.4.0
student-portal-6d8f7b9c5-9rtvx   1/1     Running   0          3h    student-portal   3.4.0
```

The first three lines are the outputs of the three `oc label` commands; the table comes from the `-L` command. Labelling a Deployment object does not touch its running pods. To change pod labels, change `spec.template.metadata.labels`, which triggers a rollout.

> **Note**
> 
> Be careful with `oc delete all -l ...`. A selector that is too broad deletes every matching object in the project. Run the same selector with `oc get all -l ...` first and read the list.

---

## 6. Recommended Labels and How OpenShift Uses Them

Kubernetes defines a shared set of `app.kubernetes.io/` labels so that tools and teams speak the same language. The OpenShift console uses some of them directly: the Topology view groups workloads that share `app.kubernetes.io/part-of` into one application, and the `app.openshift.io/runtime` label picks the runtime icon shown on the node.

| Label | Meaning | Example value |
|---|---|---|
| app.kubernetes.io/name | Name of the application | student-portal |
| app.kubernetes.io/instance | This particular installation | student-portal-prod |
| app.kubernetes.io/version | Current version, changes each release | "3.4.0" |
| app.kubernetes.io/component | Role inside the architecture | frontend |
| app.kubernetes.io/part-of | The larger application it belongs to | exam-platform |
| app.kubernetes.io/managed-by | Tool that manages it | Helm |

Here is Yash's corrected student portal. The selector uses only labels that never change, while the version label lives only on the template.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: student-portal
  namespace: exams
  labels:
    app.kubernetes.io/name: student-portal
    app.kubernetes.io/part-of: exam-platform
    app.kubernetes.io/component: frontend
    app.openshift.io/runtime: nodejs
spec:
  replicas: 4
  selector:
    matchLabels:
      app.kubernetes.io/name: student-portal
      app.kubernetes.io/component: frontend
  template:
    metadata:
      labels:
        app.kubernetes.io/name: student-portal
        app.kubernetes.io/part-of: exam-platform
        app.kubernetes.io/component: frontend
        app.kubernetes.io/version: "3.4.0"
    spec:
      containers:
        - name: student-portal
          image: quay.io/prepkart/student-portal:3.4.0
          ports:
            - containerPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: frontend
  namespace: exams
  labels:
    app.kubernetes.io/name: student-portal
    app.kubernetes.io/part-of: exam-platform
spec:
  selector:
    app.kubernetes.io/name: student-portal
    app.kubernetes.io/component: frontend
  ports:
    - port: 8080
      targetPort: 8080
```

*Never put the version in a selector: the selector cannot change, but the version changes every release.*

---

## 7. Labels on Nodes, Namespaces and the Quarantine Trick

- **Nodes:** `oc label node <node> disktype=ssd` lets pods target it with `nodeSelector`. On OpenShift, worker nodes usually come from MachineSets, so put lasting node labels in the MachineSet template; a label added by hand disappears when the machine is replaced.
- **Namespaces:** every namespace gets the automatic label `kubernetes.io/metadata.name`. NetworkPolicies use it, or your own labels such as `team=exams`, in a `namespaceSelector`. Projects are labelled through their namespace with `oc label namespace`.
- **Quarantine:** you can pull one bad pod out of service without killing it, which keeps the evidence for debugging.

![The quarantine trick in two rows. First row, left to right: a misbehaving pod that matches the app label. The yellow step runs oc label --overwrite to set app=quarantine. The yellow result: the pod no longer matches the ReplicaSet and the Service. Second row: the ReplicaSet starts a fresh replacement, and the black outcome: the old pod is kept alive with no traffic, ready to debug.](../images/openshift-labels/1796027103594-78313889.png)

*Changing one label removes a pod from service and from its owner, without deleting it.*

> 💡 **Why the quarantine trick works**
> 
> A ReplicaSet counts pods by selector, and a Service routes by selector. Once the pod's label no longer matches, the ReplicaSet releases it and creates a replacement, and the EndpointSlice drops its IP. The old pod keeps running untouched, so you can exec into it, take a heap dump and read its logs, then delete it yourself.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Service sends traffic to every pod its selector matches, across all deployments.
- Reality: labelling a Deployment object does not change the labels of its running pods.
- Reality: a Deployment's selector is fixed after creation in apps/v1.
- Reality: labels are for short identifying values; long text belongs in annotations.

**❌ Cons**

- Myth: a Service only reaches pods from the deployment it was created with.
- Myth: oc label deployment updates every pod at once.
- Myth: you can edit a Deployment's selector any time.
- Myth: labels are a good place for descriptions and URLs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying YAML without changing labels | Services and policies match the wrong pods | Give every app its own name label |
| Version label in the selector | Next release cannot change the selector | Keep version on the template only |
| Unquoted numbers as values | YAML parses them as numbers and the apply fails | Quote values like "3.4.0" and "true" |
| Very broad oc delete -l | Deletes far more than intended | Run oc get with the same selector first |
| Hand made node labels on MachineSet nodes | Labels vanish when machines are replaced | Set them in the MachineSet template |

---

## 10. Interview Questions on This Topic

Labels come up in nearly every OpenShift interview, often hidden inside a "traffic goes to the wrong pod" scenario.

| Question | What a strong answer includes |
|---|---|
| What are labels used for? | Identifying metadata that selectors use: Services, controllers, policies, oc filters |
| Equality vs set based selectors? | =, != versus in, notin, exists, and where each is allowed |
| Why is a Deployment selector immutable? | Changing it would orphan or adopt pods unexpectedly |
| Labels vs annotations? | Labels are short and selectable; annotations hold larger non identifying data |
| How do you debug wrong traffic? | Service selector, --show-labels, EndpointSlices |

#### A weak answer and a strong one

> Labels are tags you put on pods so you can organise them.

> Labels are key value pairs that selectors use. A Service routes to every pod its selector matches, and a Deployment owns pods through an immutable selector that must match its template labels. I once traced 404s during an exam to an admin app that reused app=frontend; the EndpointSlice showed 6 IPs instead of 4. We moved to distinct app.kubernetes.io/name labels and added a pipeline check.

The strong answer explains how labels drive behaviour and backs it with a real debugging path and a lasting fix.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local to recreate Yash's bug in 15 minutes.

- **Two apps, one label:** `oc create deployment one --image=registry.access.redhat.com/ubi9/httpd-24` and the same for `two`, then `oc label pods -l app=two app=one --overwrite`. The pods of two now match app=one, and the ReplicaSet of two starts replacements.
- **Expose one:** `oc expose deployment one --port=8080` and check `oc get endpointslices -l kubernetes.io/service-name=one`. Count the IPs.
- **Filter:** practise `-l`, `-L` and `--show-labels` on what you made.
- **Quarantine:** relabel one pod with `app=quarantine --overwrite` and watch a replacement appear.
- **Clean up:** `oc delete deployment one two`, `oc delete svc one` and `oc delete pods -l app=quarantine`.

---

## 12. Key Takeaways

- Labels are short key value pairs, and selectors use them to pick groups of objects.
- A Service routes to every pod its selector matches, so duplicate labels send traffic to the wrong app.
- A Deployment's selector must match its template labels and cannot change after creation.
- Use the app.kubernetes.io labels, keep the version out of selectors, and use part-of for console grouping.
- Relabelling a pod removes it from its ReplicaSet and Service, which is a safe way to quarantine it.
- Next up is **Annotations**, which covers the other kind of metadata, used for longer non identifying information that tools read.
