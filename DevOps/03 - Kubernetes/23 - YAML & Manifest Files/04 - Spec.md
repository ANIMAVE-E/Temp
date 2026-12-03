# Spec

*Kubernetes › YAML & Manifest Files*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-spec

Yuvan was a DevOps engineer at a food delivery company in Hyderabad. Every evening between 8 and 10 PM the orders API took about 900 requests a second, and a HorizontalPodAutoscaler grew it from 4 Pods to 14 to keep up. One Friday at 8:40 PM a developer merged a small fix and the pipeline ran `kubectl apply` as usual. Within seconds, 11 Pods were terminated.

The Deployment file in Git still said `replicas: 3`, a number someone had typed two years earlier. The apply did exactly what the file asked. The HPA noticed and scaled back up, but the Java service needed about two minutes to warm up, and the 3 surviving Pods fell over under the full dinner load. For 6 minutes checkout failed, and 2,700 orders never went through. The same thing had happened on every evening deploy for months, just less visibly. The problem was not a bug in the code. It was a misunderstanding about `spec`.

![Map of this topic. A black header node reads Spec and points to a dashed box with six parts. What spec is, the state you want. Shape per kind, Pod, Service and Job. Specs inside specs, the Pod template. When spec changes, controllers react. Spec at work, Yuvan's dinner rush. And interview questions, what they ask.](../images/kubernetes-spec/1796029617905-913037690.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Spec Actually Is

> 💡 **In one line**
> 
> spec is the part of a Kubernetes object where you describe the state you want, such as which image to run, how many copies and which ports, and controllers keep working until the real world matches it.

A manifest has four parts. `apiVersion` and `kind` say what the object is, `metadata` says which one it is, and `spec` says what you want from it. Kubernetes adds a fifth part, `status`, to report what is really happening. You write spec. You almost never write status.

Spec is a promise you ask the cluster to keep, not a one time command. If a node dies and takes two Pods with it, nobody runs a script to replace them. The Deployment controller compares the spec with reality, sees a gap and closes it. That is why spec is the field you edit for nearly every change: a new image, more replicas, a different probe or a bigger memory limit.

---

## 2. Every Kind Has Its Own Spec Shape

Unlike metadata, spec has no common shape. Each kind defines its own fields, and a few kinds have no spec at all.

| Kind | Main spec fields | What you are asking for |
|---|---|---|
| Pod | containers, volumes, restartPolicy, nodeSelector | These containers running together on one node |
| Deployment | replicas, selector, template, strategy | N copies of a Pod template, rolled out safely |
| Service | selector, ports, type | A stable address in front of matching Pods |
| Job | template, completions, backoffLimit | Pods that run to completion a set number of times |
| PersistentVolumeClaim | accessModes, resources.requests.storage, storageClassName | A piece of storage of a given size |
| ConfigMap and Secret | No spec; data or stringData instead | Plain values to store, nothing to reconcile |

The ConfigMap row is worth remembering. Objects with a spec usually have a controller working towards it. A ConfigMap is just stored data, so it uses `data` instead.

---

## 3. Specs Inside Specs: The Pod Template

Workload kinds like Deployment, StatefulSet, DaemonSet and Job carry a complete Pod blueprint inside their own spec. That means a Deployment manifest has two `spec` keys at different depths, and beginners mix them up all the time.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
  namespace: orders
spec:
  revisionHistoryLimit: 5
  selector:
    matchLabels:
      app: orders-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 25%
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      containers:
        - name: api
          image: registry.example.in/orders-api:7.3.1
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
            limits:
              memory: 1Gi
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
```

*The orders API after Yuvan's fix. The outer spec belongs to the Deployment; the inner spec under template belongs to every Pod it creates.*

![A top to bottom view of a Deployment's spec. The Deployment spec holds replicas, selector and strategy. It contains the template, in yellow, a full Pod blueprint. The template splits into template.metadata, which holds labels for new Pods, and template.spec, in yellow, which holds containers, probes and volumes. Both feed into every new Pod, in black, which gets exactly this.](../images/kubernetes-spec/1796029619821-976127129.png)

*The outer spec says how many and how to roll out. The inner spec says what each Pod looks like.*

- **Outer spec:** replicas, selector, strategy, revisionHistoryLimit. These control the Deployment itself.
- **template.metadata:** labels that every new Pod gets. They must match the selector.
- **template.spec:** the Pod spec: containers, resources, probes, volumes, service account.

Indentation is the only thing that separates the two. Put `readinessProbe` a few spaces too far left and it lands on the Pod spec instead of the container, where no such field exists. Modern kubectl validates strictly on the server, so that mistake is caught. On a Kubernetes 1.34 cluster the error looks like this:

```plaintext
Error from server (BadRequest): error when creating "orders-api.yaml": Deployment in version "v1" cannot be handled as a Deployment: strict decoding error: unknown field "spec.template.spec.readinessProbe"
```

---

## 4. Reading the Schema With kubectl explain

You do not need to remember every field. The API server publishes its schema, and `kubectl explain` reads it for the exact version your cluster runs.

```bash
kubectl explain deployment.spec | grep -E '^  [a-zA-Z]'
kubectl explain deployment.spec.template.spec.containers.readinessProbe
kubectl explain deployment.spec --recursive | head -20
```

*List the top level fields, read the docs for one nested field, or print the whole tree.*

The first command on a 1.34 cluster prints the Deployment's own spec fields. Required ones are marked:

```plaintext
  minReadySeconds	<integer>
  paused	<boolean>
  progressDeadlineSeconds	<integer>
  replicas	<integer>
  revisionHistoryLimit	<integer>
  selector	<LabelSelector> -required-
  strategy	<DeploymentStrategy>
  template	<PodTemplateSpec> -required-
```

Only two fields are required. Everything else is optional, and that is where defaults come in.

---

## 5. Required Fields, Defaults and Immutable Fields

When you leave out an optional field, the API server fills in a default before storing the object. Your file says less than what actually runs.

```bash
kubectl get deployment orders-api -n orders -o jsonpath='{.spec.strategy}{"\n"}{.spec.progressDeadlineSeconds}{"\n"}{.spec.template.spec.terminationGracePeriodSeconds}{"\n"}'
```

*Read three fields that the original file never set.*

```plaintext
{"rollingUpdate":{"maxSurge":"25%","maxUnavailable":"25%"},"type":"RollingUpdate"}
600
30
```

That output is from the old version of the file. The default `maxUnavailable: 25%` let a rollout take a quarter of the Pods down at once, which is why Yuvan's new file sets it to 0. Defaults are sensible, but they are someone else's choice. Set the fields you care about explicitly.

| Kind of field | Example | What happens if you get it wrong |
|---|---|---|
| Required | Deployment selector and template | The object is rejected outright |
| Optional with a default | replicas defaults to 1, revisionHistoryLimit to 10 | It works, with values you never chose |
| Immutable after create | Deployment selector, Service clusterIP, Job template | Apply fails with field is immutable |
| Grow only | PVC storage request, when the StorageClass allows expansion | Shrinking is refused |

---

## 6. What Happens When Spec Changes

Every time spec changes, the API server raises `metadata.generation` by one. Controllers watch for that, act on it, and record `status.observedGeneration` once they have seen the new spec.

![Two rows. First row from left to right: you change spec, for example a new image tag. The API server raises generation from 14 to 15. The controller, in yellow, sees a new template. Second row: the new ReplicaSet, in yellow, scales up. The old ReplicaSet scales down. Finally status, in black, reports observedGeneration 15.](../images/kubernetes-spec/1796029621006-548650814.png)

*A spec change is a request. Controllers do the work, and status reports when it has been seen.*

```bash
kubectl set image deployment/orders-api -n orders api=registry.example.in/orders-api:7.3.2
kubectl get deployment orders-api -n orders -o jsonpath='{.metadata.generation} {.status.observedGeneration}{"\n"}'
kubectl rollout status deployment/orders-api -n orders
```

*Change the spec, compare generation with observedGeneration, then wait for the rollout.*

```plaintext
deployment.apps/orders-api image updated
15 15
Waiting for deployment "orders-api" rollout to finish: 2 out of 6 new replicas have been updated...
Waiting for deployment "orders-api" rollout to finish: 4 out of 6 new replicas have been updated...
deployment "orders-api" successfully rolled out
```

> **Note**
> 
> Only changes to `spec.template` create a new ReplicaSet. Changing `replicas` raises the generation too, but it simply scales the current ReplicaSet without any rollout.

---

## 7. Yuvan's Dinner Rush, Fixed Properly

The real lesson was about who owns each field in spec. Two writers were fighting over `spec.replicas`: the pipeline, through the file in Git, and the HPA. Whoever wrote last won. The fix was to give the field to exactly one owner.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: orders-api
  namespace: orders
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: orders-api
  minReplicas: 4
  maxReplicas: 20
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 65
```

*The HPA owns the replica count. The Deployment file no longer mentions replicas at all.*

1. **Pick one owner:** the HPA decides `spec.replicas`; Git decides everything else.
2. **Clean the apply history first:** with client side apply, removing replicas from the file in one step makes apply delete the field and the default of 1 kicks in. Run `kubectl apply edit-last-applied deployment/orders-api -n orders` and remove `spec.replicas` there first.
3. **Then remove it from Git:** merge the Deployment file without replicas.
4. **Preview every change:** the pipeline runs `kubectl diff -f k8s/` before applying, so a surprise replica change shows up in the log.
5. **Validate early:** `kubectl apply --dry-run=server -f k8s/` catches unknown fields and immutable changes before anything is touched.

```plaintext
NAME         REFERENCE               TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
orders-api   Deployment/orders-api   cpu: 61%/65%   4         20        14         212d
```

> 💡 **What changed**
> 
> The apply was never broken. It faithfully set spec to what the file said. Once the file stopped claiming a field that the HPA managed, a deploy at 8:40 PM changed only the image, and the replica count stayed wherever the load had put it.

The next Friday Yuvan's team shipped three fixes during the dinner peak. The HPA output above was taken right after the third one: still 14 Pods, and not one failed order.

---

## 8. Common Myths

**✅ Pros**

- Reality: spec is desired state; controllers keep working until reality matches it.
- Reality: every kind defines its own spec, and some have none at all.
- Reality: the API server adds defaults, so the stored spec is bigger than your file.
- Reality: some spec fields are immutable and can only be changed by recreating.

**❌ Cons**

- Myth: applying a spec is a one time command that runs and finishes.
- Myth: all objects share the same spec structure.
- Myth: what is in your YAML file is exactly what runs.
- Myth: any spec field can be edited at any time with kubectl apply.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping replicas in Git with an HPA | Every deploy resets the Pod count | Let the HPA own replicas and remove it from the file |
| Wrong indentation in the template | Fields land on the wrong spec and are rejected | Check paths with kubectl explain and dry run on the server |
| Trusting rollout defaults | maxUnavailable 25% drops capacity during deploys | Set strategy fields explicitly |
| Editing an immutable field | Apply fails with field is immutable | Create a new object or plan a careful recreate |
| Putting status in your manifest | It is ignored and overwritten by controllers | Keep only spec and metadata in Git |

---

## 10. Interview Questions on This Topic

Spec questions test whether you understand Kubernetes as a desired state system rather than a list of commands.

| Question | What a strong answer includes |
|---|---|
| What is the difference between spec and status? | spec is desired state written by users; status is observed state written by controllers |
| Why does a Deployment have two specs? | Outer spec controls the Deployment; template.spec is the Pod spec for every new Pod |
| How do you find valid fields for a kind? | kubectl explain against the cluster's own schema, plus server side dry run |
| What happens when you change spec? | generation increases, controllers reconcile, observedGeneration confirms it was seen |
| How do HPA and GitOps share a Deployment? | One owner per field; remove replicas from Git so the HPA owns it |

#### A weak answer and a strong one

> spec is where you put the configuration of your Kubernetes object.

> spec is the desired state I declare, and controllers reconcile towards it until status matches. Its shape depends on the kind, and workloads nest a full Pod spec under template. The API server fills defaults and some fields are immutable, so I check with kubectl explain and dry run on the server. I once fixed a bug where every deploy cut our Pods from 14 to 3 because Git and the HPA both claimed spec.replicas.

The strong answer explains reconciliation, nesting, defaults and ownership, and ends with an incident that shows real experience.

---

## 11. Try This Today

This takes about 20 minutes on a free local cluster made with kind, or a free Killercoda playground.

- **Explore:** run `kubectl explain deployment.spec` and `kubectl explain service.spec`, and note how little the two share.
- **Break it safely:** move `readinessProbe` out of the container and up to the Pod spec level in a Deployment file and run `kubectl apply --dry-run=server -f` to see the strict decoding error.
- **Find the defaults:** apply a minimal Deployment, then read `.spec.strategy` and `.spec.revisionHistoryLimit` with jsonpath.
- **Watch the generation:** change the image, scale the replicas, and compare `generation` and `observedGeneration` after each step. Run `kubectl get rs` to see which change made a new ReplicaSet.

---

## 12. Key Takeaways

- spec is the desired state you write; controllers keep reconciling until reality matches it.
- Each kind has its own spec shape, and workloads nest a full Pod spec under template.
- kubectl explain and server side dry run tell you exactly which fields are valid.
- Defaults fill in what you leave out, and some fields are immutable after creation.
- Give each spec field one owner, especially replicas when an HPA is involved.
- Next up is **Status**, which covers the part of an object that controllers write to tell you what is really happening.
