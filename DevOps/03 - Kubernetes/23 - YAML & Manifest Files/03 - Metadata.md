# Metadata

*Kubernetes › YAML & Manifest Files*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-metadata

Aadhya was a platform engineer at an insurance tech startup in Pune. The claims API ran on a Kubernetes cluster on EKS and handled photo uploads from about 60,000 policyholders a day. One Tuesday a teammate opened a tidy looking pull request: replace the old `app: claims-api` label with the recommended `app.kubernetes.io/name` labels everywhere. The pipeline failed with `spec.selector: Invalid value ... field is immutable`, so the teammate deleted the Deployment by hand and applied the new file.

The Pods came back in 40 seconds and every one of them was Running. Yet the ingress started returning 503 to every request. The Service still selected `app: claims-api`, and no Pod carried that label any more. For 22 minutes the Service had zero endpoints and 3,100 claim uploads failed. Nothing was wrong with the code, the image or the nodes. The whole outage lived in a few lines of `metadata`, and Aadhya was asked to make sure the team understood that block properly.

![Map of this topic. A black header node reads Metadata and points to a dashed box with six parts. What it is, who the object is. Fields you write, name and labels. Server fields, uid and versions. Labels, selectors, how objects link. Owners, finalizers, Aadhya's outage. And interview questions, what they ask.](../images/kubernetes-metadata/1796029416233-44875128.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Metadata Actually Is

> 💡 **In one line**
> 
> Metadata is the block in every Kubernetes object that says which object this is and how it relates to others: its name, namespace, labels and annotations that you write, plus fields like uid and resourceVersion that the API server writes.

Every manifest has four top level parts. `apiVersion` and `kind` say what type of object it is. `spec` says what you want. `status` says what is actually happening. `metadata` sits in between and answers a simpler question: *which* object is this, and who is connected to it?

The shape of metadata is the same for every kind, from a Pod to a Namespace to a custom resource. In the API it is a type called `ObjectMeta`. Learn it once and you can read the top of any manifest in the cluster.

```bash
kubectl explain deployment.metadata
```

*Lists every metadata field with a short description, straight from the API server's schema.*

---

## 2. The Fields You Write

Only a handful of metadata fields belong in the YAML you keep in Git. Here is the claims API Deployment after Aadhya's fix.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims
  labels:
    app: claims-api
    app.kubernetes.io/name: claims-api
    app.kubernetes.io/component: api
    app.kubernetes.io/part-of: claims
    app.kubernetes.io/version: "4.2.0"
  annotations:
    kubernetes.io/change-cause: "4.2.0 from pipeline run 1287"
    team.example.in/owner: "claims-platform"
spec:
  replicas: 4
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
        app.kubernetes.io/name: claims-api
        app.kubernetes.io/component: api
        app.kubernetes.io/part-of: claims
    spec:
      containers:
        - name: api
          image: registry.example.in/claims-api:4.2.0
          ports:
            - containerPort: 8080
```

*The old app label stays because the selector depends on it. The recommended labels sit next to it.*

| Field | Rules | What it is for |
|---|---|---|
| name | Lowercase letters, digits, hyphens and dots, at most 253 characters. Services and Namespaces are stricter: at most 63, no dots | Unique per kind inside one namespace |
| generateName | A prefix; the API server adds 5 random characters | Jobs or test runs created with kubectl create |
| namespace | An existing namespace; left out means the one kubectl points at | Scope for names, RBAC and quotas |
| labels | Key: optional DNS prefix plus a name of up to 63 characters. Value: up to 63 characters | Selecting and grouping objects |
| annotations | Any string values; all annotations together under 256 KiB | Notes for tools and people, never selected |

A name with a capital letter or an underscore is rejected before anything is stored. On a Kubernetes 1.34 cluster the error looks like this:

```plaintext
The Deployment "Claims_API" is invalid: metadata.name: Invalid value: "Claims_API": a lowercase RFC 1123 subdomain must consist of lower case alphanumeric characters, '-' or '.', and must start and end with an alphanumeric character (e.g. 'example.com', regex used for validation is '[a-z0-9]([-a-z0-9]*[a-z0-9])?(\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*')
```

> **Note**
> 
> The labels starting with `app.kubernetes.io/` are the recommended common labels: name, instance, version, component, part-of and managed-by. Tools like Helm, Argo CD and many dashboards understand them, which is why the pull request in the story was a good idea done the wrong way.

---

## 3. The Fields Kubernetes Writes

Run `kubectl get -o yaml` on a live object and the metadata block grows. These extra fields are written by the API server and controllers. The output below is from an EKS cluster on Kubernetes 1.34; your values will differ.

```bash
kubectl get deployment claims-api -n claims -o yaml | sed -n '1,20p'
```

```plaintext
apiVersion: apps/v1
kind: Deployment
metadata:
  annotations:
    deployment.kubernetes.io/revision: "9"
    kubernetes.io/change-cause: 4.2.0 from pipeline run 1287
    team.example.in/owner: claims-platform
  creationTimestamp: "2026-10-19T06:12:44Z"
  generation: 11
  labels:
    app: claims-api
    app.kubernetes.io/component: api
    app.kubernetes.io/name: claims-api
    app.kubernetes.io/part-of: claims
    app.kubernetes.io/version: 4.2.0
  name: claims-api
  namespace: claims
  resourceVersion: "48211937"
  uid: 3f6d2c1a-9b7e-4d52-8a61-0c4e5f7b2d90
spec:
```

- **uid:** a unique id for this exact object. Delete claims-api and create it again with the same name, and it gets a brand new uid.
- **resourceVersion:** an opaque string that changes on every write. Kubernetes uses it for optimistic locking and for watches. Never compare it as a number.
- **generation:** goes up when the spec changes. Controllers report `status.observedGeneration` so you can tell if your change has been seen yet.
- **creationTimestamp:** when the object was first stored, in UTC.
- **managedFields:** which tool owns which field, used by server side apply. kubectl hides it unless you add `--show-managed-fields`.

resourceVersion is what stops two people overwriting each other. If your copy is stale, the write is refused:

```plaintext
Error from server (Conflict): error when replacing "claims-api.yaml": Operation cannot be fulfilled on deployments.apps "claims-api": the object has been modified; please apply your changes to the latest version and try again
```

---

## 4. Labels and Selectors: How Objects Find Each Other

Kubernetes has no hidden list saying "these Pods belong to this Service". The link is made fresh every time, by matching a selector against the labels in each Pod's metadata.

![A top to bottom flow. The Deployment, with selector app: claims-api, creates a ReplicaSet, which adds a pod-template-hash label. The ReplicaSet creates Pods, shown in yellow, whose labels live in their metadata. Separately, the Service, with the same selector app: claims-api, also points at the Pods. From the matching Pods comes the EndpointSlice, in black, which lists the ready Pod IPs that receive traffic.](../images/kubernetes-metadata/1796029417068-728594997.png)

*Two different selectors read the same Pod labels. Change the labels and both links can break.*

```yaml
apiVersion: v1
kind: Service
metadata:
  name: claims-api
  namespace: claims
  labels:
    app.kubernetes.io/name: claims-api
    app.kubernetes.io/part-of: claims
spec:
  selector:
    app: claims-api
  ports:
    - port: 80
      targetPort: 8080
```

*The Service never names a Deployment. It only asks for Pods with app: claims-api.*

A few commands make labels visible and searchable:

```bash
kubectl get pods -n claims --show-labels
kubectl get pods -n claims -l 'app.kubernetes.io/part-of=claims,app.kubernetes.io/component in (api,worker)'
kubectl get pods -n claims -L app.kubernetes.io/version
kubectl get endpointslices -n claims -l kubernetes.io/service-name=claims-api
```

*Show all labels, filter with a set based selector, add a label as a column, and check what the Service actually found.*

During the outage, the first and last commands told the whole story. The output came from the claims namespace that Tuesday:

```plaintext
NAME                          READY   STATUS    RESTARTS   AGE   LABELS
claims-api-6c9f7d8b5d-4kq2m   1/1     Running   0          9m    app.kubernetes.io/name=claims-api,app.kubernetes.io/part-of=claims,pod-template-hash=6c9f7d8b5d

NAME               ADDRESSTYPE   PORTS     ENDPOINTS   AGE
claims-api-x7k2p   IPv4          <unset>   <unset>     41d
```

Running Pods, no `app` label, and an EndpointSlice with no endpoints. That combination always means a selector and labels have drifted apart.

---

## 5. Owners and Finalizers: Metadata That Controls Deletion

Two more metadata fields decide what happens when something is deleted. `ownerReferences` records who created an object. Every Pod made by a ReplicaSet points back to it, and every ReplicaSet points to its Deployment.

```bash
kubectl get pod claims-api-6c9f7d8b5d-4kq2m -n claims -o jsonpath='{.metadata.ownerReferences}{"\n"}'
```

```plaintext
[{"apiVersion":"apps/v1","blockOwnerDeletion":true,"controller":true,"kind":"ReplicaSet","name":"claims-api-6c9f7d8b5d","uid":"8b1e4f20-5c3a-4d7e-9f61-2a0b7c9d4e13"}]
```

`finalizers` is a list of keys that must be removed before the object can disappear. A PersistentVolumeClaim, for example, carries `kubernetes.io/pvc-protection` so it is not removed while a Pod still uses it. Deleting such an object only sets `deletionTimestamp`; the object stays visible as Terminating until its controllers clear the list.

![Two rows. First row from left to right: kubectl delete on the Deployment. The API server sets deletionTimestamp. Finalizers, in yellow, must be empty first. Second row: the owner, the Deployment, is removed and gone from etcd. The garbage collector controller, in yellow, reads owner references. Dependents go, in black, the ReplicaSets and their Pods.](../images/kubernetes-metadata/1796029417885-446490378.png)

*Deletion is a process driven by metadata, not a single instant. This is the default background cascade.*

This is why the teammate's `kubectl delete deployment` also wiped out every Pod: the garbage collector followed the ownerReferences down the chain. With `--cascade=orphan` the Pods would have stayed and kept serving.

---

## 6. Aadhya's Outage, Fixed Properly

Aadhya rewrote the label change so it could go out in the middle of the day with zero downtime.

1. **Never touch the selector:** keep `app: claims-api` in the Deployment selector, the Pod template and the Service selector.
2. **Add, do not replace:** put the `app.kubernetes.io/*` labels next to the old one in both the Deployment and the Pod template.
3. **Apply and watch:** `kubectl apply -f claims-api.yaml`, then `kubectl rollout status deployment/claims-api -n claims`.
4. **Check the link:** the EndpointSlice shows 4 endpoints before anyone calls the change done.
5. **Guard the pipeline:** run `kubectl diff -f` in CI, and fail the build if it shows a change under `spec.selector`.
6. **Strip server fields:** manifests in Git never contain uid, resourceVersion, creationTimestamp or status.

```plaintext
NAME               ADDRESSTYPE   PORTS   ENDPOINTS                                     AGE
claims-api-x7k2p   IPv4          8080    10.0.41.17,10.0.42.88,10.0.43.5 + 1 more...   41d
```

> 💡 **What changed**
> 
> The labels Aadhya wanted were the same ones the teammate wanted. The difference was treating the selector label as a contract between objects. New labels can be added freely; the one a selector depends on stays until every selector has moved.

The new labels went live at 2 PM on a busy weekday. Not one upload failed, and the dashboards could finally group every claims component by `part-of`.

---

## 7. Common Myths

**✅ Pros**

- Reality: a Service finds Pods only through labels, every time, with no other link.
- Reality: uid changes when an object is recreated, even with the same name.
- Reality: resourceVersion is an opaque string used for locking and watches.
- Reality: Deployment selectors are immutable once created.

**❌ Cons**

- Myth: a Service remembers which Deployment it was created for.
- Myth: the name is the permanent identity of an object.
- Myth: resourceVersion is a counter you can compare across objects.
- Myth: you can rename selector labels with a normal kubectl apply.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Replacing a selector label | Apply fails as immutable, or a recreate leaves the Service empty | Add new labels alongside and keep the selector label |
| Putting a commit URL in a label | Value is over 63 characters or has a slash, so it is rejected | Store it in an annotation |
| Hardcoding namespace in shared YAML | kubectl refuses when -n points elsewhere | Leave namespace out, or set it per environment with Kustomize |
| Committing output of kubectl get -o yaml | Stale resourceVersion causes conflicts on apply | Keep only name, namespace, labels and annotations |
| Removing finalizers to unstick deletion | Cloud volumes or load balancers are left behind | Fix or restart the controller that owns the finalizer |

---

## 9. Interview Questions on This Topic

Metadata questions come up whenever an interviewer wants to see if you have debugged a real cluster rather than only read about one.

| Question | What a strong answer includes |
|---|---|
| What lives in metadata? | name, namespace, labels, annotations that you set, and uid, resourceVersion, generation that the server sets |
| Labels vs annotations? | Labels are for selectors and grouping with 63 character values; annotations are free text read by tools |
| How does a Service find its Pods? | Selector matched against Pod labels, results stored in EndpointSlices |
| What is resourceVersion for? | Optimistic concurrency and watches; stale writes get a 409 Conflict |
| Why is an object stuck in Terminating? | deletionTimestamp is set but a finalizer has not been removed by its controller |

#### A weak answer and a strong one

> Metadata is where you write the name of the object and some labels.

> Metadata is the ObjectMeta block every object shares. I set name, namespace, labels and annotations; the API server adds uid, resourceVersion, generation and timestamps. Labels drive selectors, so I treat selector labels as a contract. ownerReferences drive garbage collection and finalizers hold deletion. I once traced a 503 outage to Pods that had lost the label their Service selected, and found it in two commands.

The strong answer covers both halves of metadata, connects labels to real traffic and ends with a debugging story the interviewer can dig into.

---

## 10. Try This Today

Recreate Aadhya's outage on a free local cluster in about 20 minutes.

- **Get a cluster:** install kind and run `kind create cluster`, or open a free Kubernetes playground on Killercoda.
- **Deploy:** run `kubectl create namespace claims`, then apply the Deployment and Service from this lesson after changing the image to `nginx:1.27` and the containerPort and targetPort to 80.
- **Break it:** run `kubectl patch service claims-api -n claims -p '{"spec":{"selector":{"app":"claims"}}}'` and check the EndpointSlice. The Pods keep running, yet the endpoints go empty. Patch the selector back and watch them return.
- **Read it:** pick one Pod and inspect `.metadata.ownerReferences`, `uid` and `resourceVersion`, then delete the Pod and compare the uid of its replacement.

---

## 11. Key Takeaways

- Metadata answers which object this is; every kind shares the same ObjectMeta shape.
- You write name, namespace, labels and annotations; the API server writes uid, resourceVersion, generation and timestamps.
- Selectors match labels on every request, so a selector label is a contract between objects.
- ownerReferences and finalizers decide how and when objects really get deleted.
- Keep server written fields out of the manifests you store in Git.
- Next up is **Spec**, which looks at the part of a manifest where you describe the state you want and how its shape changes from kind to kind.
