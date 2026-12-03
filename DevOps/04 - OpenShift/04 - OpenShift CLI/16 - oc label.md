# oc label

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-label

Om worked as a platform engineer at a general insurance company in Pune. The claims team ran `claims-api` on an on premises OpenShift 4.16 cluster: six pods behind one Service, handling about 900 claim uploads an hour during the monsoon season. One Tuesday afternoon the support desk reported that roughly one upload in six was failing with a 500 error. Om checked the logs and found every failure came from the same pod, `claims-api-6d9f7c8b5-x7k2p`.

Om did the obvious thing and deleted the pod. A fresh one came up, errors stopped, and everyone relaxed. Three hours later the same 500s returned on a different pod, and this time there was nothing left to inspect. The broken pod, with its heap, its open connections and its temp files, had been thrown away along with the evidence. The fix took two more days. The second time it happened, Om pulled the bad pod out of traffic with a single `oc label` command and debugged it calmly while users saw zero errors. This lesson shows how.

![Map of this topic. A black header node reads oc label and points to six parts. What a label is, key value tags on objects. Labels drive traffic, Services and ReplicaSets. Add, change, remove, overwrite and the minus sign. Om's quarantine, pull one bad pod out. Selectors with -l, find and act on groups. Interview questions, what they really ask.](../images/openshift-oc-label/1796026930033-80002959.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Label Is

> 💡 **In one line**
> 
> A label is a short key value pair stored in an object's `metadata.labels`, and `oc label` is the command that adds, changes or removes those pairs on live objects so that selectors, tools and people can find and group them.

Every object in OpenShift, whether a pod, Deployment, Service, Route, node or project namespace, can carry labels. They look like `app=claims-api`, `tier=backend` or `env=prod`. On their own labels do nothing. Their power comes from **selectors**: a Service picks its pods by label, a ReplicaSet counts its pods by label, a NetworkPolicy chooses which pods it protects by label, and you filter `oc get` output by label.

The rules are strict. A key has an optional prefix such as `app.kubernetes.io/` followed by a name of up to 63 characters. A value is up to 63 characters, may be empty, and may only use letters, numbers, dashes, underscores and dots, starting and ending with a letter or number. That means no spaces, no slashes and no long descriptions. Long free text belongs in annotations, the topic after this one.

> Labels are for selecting. If nothing will ever select on it, it probably belongs somewhere else.

---

## 2. Adding, Changing and Removing Labels

The syntax is `oc label TYPE NAME key=value`. You can pass several pairs at once. The outputs below are from an OpenShift 4.16 cluster; pod names on your cluster will differ.

#### Add a label

```bash
oc label pod claims-api-6d9f7c8b5-x7k2p team=claims -n claims-prod
```

*Adds `team=claims` to one pod. `-n` picks the project.*

```plaintext
pod/claims-api-6d9f7c8b5-x7k2p labeled
```

#### Change a label that already exists

```bash
oc label pod claims-api-6d9f7c8b5-x7k2p tier=frontend -n claims-prod
oc label pod claims-api-6d9f7c8b5-x7k2p tier=frontend --overwrite -n claims-prod
```

*The first command fails on purpose. Changing an existing value needs `--overwrite`.*

```plaintext
error: 'tier' already has a value (backend), and --overwrite is false
pod/claims-api-6d9f7c8b5-x7k2p labeled
```

#### Remove a label

```bash
oc label pod claims-api-6d9f7c8b5-x7k2p team- -n claims-prod
```

*A trailing minus after the key removes it. No value and no `--overwrite` needed.*

```plaintext
pod/claims-api-6d9f7c8b5-x7k2p unlabeled
```

#### See what is there

```bash
oc label pod claims-api-6d9f7c8b5-x7k2p --list -n claims-prod
oc get pods --show-labels -n claims-prod
oc get pods -L app,tier -n claims-prod
```

*`--list` prints one pod's labels. `--show-labels` adds a LABELS column. `-L` turns chosen keys into their own columns.*

```plaintext
app=claims-api
pod-template-hash=6d9f7c8b5
tier=frontend
NAME                         READY   STATUS    RESTARTS   AGE   LABELS
claims-api-6d9f7c8b5-4mzqd   1/1     Running   0          2d    app=claims-api,pod-template-hash=6d9f7c8b5,tier=backend
claims-api-6d9f7c8b5-x7k2p   1/1     Running   0          2d    app=claims-api,pod-template-hash=6d9f7c8b5,tier=frontend
NAME                         READY   STATUS    RESTARTS   AGE   APP          TIER
claims-api-6d9f7c8b5-4mzqd   1/1     Running   0          2d    claims-api   backend
claims-api-6d9f7c8b5-x7k2p   1/1     Running   0          2d    claims-api   frontend
```

> **Note**
> 
> If you run the same label command twice, the second run prints `not labeled`. Nothing is wrong; the object already had that exact value.

---

## 3. Selectors: Acting on Many Objects at Once

The `-l` flag, short for `--selector`, picks objects by their labels. It works with `oc get`, `oc delete`, `oc logs` and `oc label` itself, which is where label work becomes fast.

```bash
oc get pods -l app=claims-api -n claims-prod
oc get pods -l 'env in (staging,uat)' -A
oc get pods -l 'app=claims-api,!quarantine' -n claims-prod
oc label pods -l app=claims-api cost-centre=cc-4102 -n claims-prod
oc label pods --all release=r42 -n claims-staging
```

*Equality, set based and does not exist selectors, then labelling every matching pod, then every pod in a project.*

Set based selectors like `env in (staging,uat)` and `!quarantine` need quotes, or your shell will try to interpret the brackets and the exclamation mark. `-A` searches every project you are allowed to read.

| Selector | Matches | Typical use |
|---|---|---|
| app=claims-api | Key equals value | Find all pods of one app |
| tier!=frontend | Key missing or a different value | Everything except the web tier |
| env in (staging,uat) | Value is one of a set | Pre production pods across projects |
| env notin (prod) | Key missing or value outside the set | Safe cleanup targets |
| quarantine | Key exists, any value | Pods someone pulled out of traffic |
| !quarantine | Key does not exist | Healthy pods only |

Before any bulk change, run the same selector with `oc get` first and count the rows. Running `oc label` or `oc delete` with a selector that is wider than you think is one of the fastest ways to cause an outage.

---

## 4. How Labels Drive Traffic and Replicas

Two selectors decide what happens to a pod in a normal Deployment. The Service sends traffic to every ready pod whose labels match its `spec.selector`. The ReplicaSet keeps the replica count right by counting pods that match its own selector. Here is the shape of the claims app, which Om keeps in Git.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims-prod
  labels:
    app: claims-api
    team: claims
spec:
  replicas: 6
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
        tier: backend
    spec:
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/claims-prod/claims-api:2.4.1
          ports:
            - containerPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: claims-api
  namespace: claims-prod
spec:
  selector:
    app: claims-api
  ports:
    - port: 80
      targetPort: 8080
```

*Both the Deployment selector and the Service selector use `app: claims-api`. That single label decides traffic and replica count.*

Now the key insight. If you **remove** `app=claims-api` from one running pod, both selectors stop matching it at the same moment. The Service drops it from its endpoints, so it gets no new requests. The ReplicaSet sees only five matching pods out of six, releases the old pod and creates a fresh one. The old pod keeps running, untouched, for as long as you need.

![Flow of a quarantine. A yellow node shows the command oc label pod claims-api-x7k2p with app- and quarantine=true. It points to the API server, which updates only the pod metadata. The API server feeds two nodes. Service selector: no match, so traffic stops, which leads to a black node, old pod keeps running, ready for debugging. ReplicaSet selector: sees 5 of 6 pods, which leads to a black node, new pod created, back to 6 healthy replicas.](../images/openshift-oc-label/1796026930913-232439343.png)

*Removing the selector label takes a pod out of both the Service and the ReplicaSet in one step.*

---

## 5. Where Your Label Actually Lands

Beginners often label a Deployment and expect its pods to change. They do not. `oc label` only touches the `metadata.labels` of the exact object you name.

![Three stacked rows. First: oc label deployment with team=claims lands on the Deployment metadata, and pods do not change. Second: oc label pod with debug=true lands on that one pod only, and it is gone when the pod is replaced. Third, in yellow: edit the pod template labels in Git or with oc patch, which reaches every new pod on the next rollout, shown in black.](../images/openshift-oc-label/1796026931765-47404544.png)

*oc label changes one object. Only the pod template reaches future pods.*

- **Deployment labels:** useful for grouping, cost reports and `oc get deploy -l team=claims`. Pods are not affected.
- **Pod labels:** change instantly but vanish when the pod is replaced by a rollout, a node drain or a crash.
- **Pod template labels:** under `spec.template.metadata.labels`. Changing them triggers a rollout and every new pod carries them. Do this in Git, or with `oc patch`, which you will meet soon.
- **Selector labels:** the Deployment's `spec.selector` is immutable in `apps/v1`. To change it you recreate the Deployment.

---

## 6. Labels OpenShift Uses for You

OpenShift itself reads and writes labels in many places. Knowing the common ones saves a lot of guessing.

| Label | Where you see it | What it does |
|---|---|---|
| app.kubernetes.io/name, part-of, instance | Objects created by oc new-app and the console | Grouping in the Topology view of the web console |
| pod-template-hash | Pods from a Deployment | Lets each ReplicaSet tell its own pods apart; never edit it |
| node-role.kubernetes.io/infra | Nodes | Marks infra nodes for routers, registry and monitoring |
| kubernetes.io/metadata.name | Every namespace, set automatically | Lets NetworkPolicy select a project by name |
| kubernetes.io/service-name | EndpointSlices | Ties each EndpointSlice to its Service |
| openshift.io/cluster-monitoring | Namespaces | Opts a namespace into platform monitoring |

```bash
oc label node worker-3.ocp.example.in node-role.kubernetes.io/infra=""
oc get nodes -l node-role.kubernetes.io/infra
```

*An empty value is allowed. Labelling nodes needs cluster admin rights.*

Namespace labels follow the same pattern with `oc label namespace`, but a normal project admin usually cannot update the namespace object itself. Expect to ask a cluster admin for those.

---

## 7. Om's Quarantine, Done Properly

When the 500s came back, Om followed a runbook the team had written after the first incident.

1. **Confirm the selector:** `oc get svc claims-api -o jsonpath='{.spec.selector}'` prints `{"app":"claims-api"}`, so `app` is the label to remove.
2. **Quarantine the pod:** remove `app` and add `quarantine=true` in one command.
3. **Check traffic is gone:** the EndpointSlice for the Service no longer lists the pod's IP.
4. **Check capacity:** `oc get pods -l app=claims-api` shows six running pods again within a minute.
5. **Debug at leisure:** `oc rsh` into the old pod, take a heap dump and copy files out with `oc cp`.
6. **Clean up:** `oc delete pod -l quarantine=true` once the root cause is found.

```bash
#!/usr/bin/env bash
set -euo pipefail

POD="${1:?usage: quarantine.sh POD [NAMESPACE]}"
NS="${2:-claims-prod}"

oc label pod "$POD" -n "$NS" app- quarantine=true
oc get endpointslices -n "$NS" -l kubernetes.io/service-name=claims-api
oc get pods -n "$NS" -L app,quarantine
```

*quarantine.sh: the whole runbook step in three commands. It passes shellcheck.*

```plaintext
pod/claims-api-6d9f7c8b5-x7k2p modified
NAME               ADDRESSTYPE   PORTS   ENDPOINTS                                                  AGE
claims-api-8xq2v   IPv4          8080    10.128.2.41,10.129.0.77,10.130.1.19 + 2 more...            41d
NAME                         READY   STATUS              RESTARTS   AGE   APP          QUARANTINE
claims-api-6d9f7c8b5-4mzqd   1/1     Running             0          2d    claims-api   
claims-api-6d9f7c8b5-9tdbn   0/1     ContainerCreating   0          3s    claims-api   
claims-api-6d9f7c8b5-x7k2p   1/1     Running             0          2d                 true
```

The output is trimmed to three pods. The quarantined pod has lost its APP value and gained `quarantine=true`, and a replacement is already starting. Older `oc` builds print `labeled` instead of `modified` when one command both adds and removes labels.

> 💡 **What changed**
> 
> Om stopped treating a broken pod as rubbish to throw away and started treating it as evidence. With the pod alive and out of traffic, the heap dump showed a connection pool leak in the PDF library within 40 minutes, and users never saw another 500.

---

## 8. Common Myths

**✅ Pros**

- Reality: labelling a Deployment changes only the Deployment object, not its pods.
- Reality: removing a selector label is a clean, reversible way to pull one pod out of traffic.
- Reality: changing an existing value always needs --overwrite, which protects you from typos.
- Reality: labels must be short; free text, URLs and JSON go in annotations.

**❌ Cons**

- Myth: oc label deployment reaches every pod it manages.
- Myth: the only way to stop a bad pod is to delete it.
- Myth: oc label silently replaces any value that is already there.
- Myth: labels are a good place for descriptions and ticket links.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Labelling pods to make a change permanent | The label disappears on the next rollout | Change the pod template in Git |
| Running oc label pods --all in the wrong project | Every pod in the current project gets the label | Pass -n every time and check oc project first |
| Removing pod-template-hash | The pod is orphaned and an extra pod is created | Never touch labels the platform manages |
| Unquoted set selectors | The shell breaks on brackets or the exclamation mark | Wrap selectors like 'env in (uat)' in single quotes |
| Putting a version like 2.4.1/hotfix in a value | invalid label value error | Use only letters, numbers, dashes, dots and underscores |

---

## 10. Interview Questions on This Topic

Labels come up in almost every OpenShift or Kubernetes interview, usually right after Services.

| Question | What a strong answer includes |
|---|---|
| Labels vs annotations? | Labels are short and selectable; annotations hold free text and tool metadata |
| How does a Service find its pods? | Its selector matches pod labels, and ready matching pods go into EndpointSlices |
| How do you change an existing label? | oc label with --overwrite; a trailing minus removes a key |
| How do you take one pod out of rotation? | Remove the selector label; the ReplicaSet replaces it and the old pod stays for debugging |
| Why did my Deployment label not reach the pods? | oc label touches one object; pods get labels from the template |

#### A weak answer and a strong one

> Labels are tags. I use oc label to add them and then I can search for pods.

> Labels are key value pairs in metadata that selectors use. A Service and a ReplicaSet both pick pods by label, so when one claims pod was returning 500s I removed its app label with oc label pod NAME app- and added quarantine=true. Traffic stopped, the ReplicaSet created a replacement, and I took a heap dump from the old pod. For permanent labels I change the pod template, because oc label on a Deployment never reaches the pods.

The second answer shows the candidate understands selectors, the minus syntax and the difference between object labels and template labels, all through one real story.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox, which gives you a free OpenShift project for a limited period, or OpenShift Local on your laptop. About 20 minutes.

- **Create an app:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=3` then `oc expose deployment web --port=8080`.
- **Explore:** run `oc get pods --show-labels` and note which label the Service selects on with `oc get svc web -o jsonpath='{.spec.selector}'`.
- **Quarantine:** remove that label from one pod and add `quarantine=true`. Watch `oc get pods -w` create a fourth pod.
- **Clean up:** run `oc delete pod -l quarantine=true`, then `oc delete all -l app=web`.

---

## 12. Key Takeaways

- `oc label TYPE NAME key=value` adds a label, `--overwrite` changes one and `key-` removes one.
- Labels are short, strictly formatted and made for selecting with `-l`.
- Services and ReplicaSets choose pods by label, so removing the selector label pulls a pod out of both.
- oc label changes one object; only the pod template reaches future pods.
- Always run the selector with oc get before a bulk label or delete.
- Next up is **oc annotate**, which covers where the long, non selectable metadata goes and how tools like routers and pipelines read it.
