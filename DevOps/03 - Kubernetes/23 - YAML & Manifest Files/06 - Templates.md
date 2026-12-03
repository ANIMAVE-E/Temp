# Templates

*Kubernetes › YAML & Manifest Files*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-templates

Harsh was the senior platform engineer at a grocery delivery startup in Hyderabad. On a Saturday evening sale, the checkout service started adding the delivery fee twice on every order. Version 2.4.0 had a bug, and version 2.4.1 with the fix was already in the registry. The service ran 8 Pods. Instead of updating the Deployment, Harsh ran `kubectl edit pod` on each of the 8 Pods and changed the image by hand. Within 12 minutes every Pod was on 2.4.1 and the complaints stopped.

At 9:40 the next morning, the cluster autoscaler removed two quiet nodes. Three checkout Pods were deleted and their ReplicaSet created three new ones to replace them. All three came back on 2.4.0. For the next 50 minutes, about 37% of orders were charged the delivery fee twice. Around 1,900 customers were affected, and the company refunded close to ₹57,000. The Pods had been fixed, but the thing that creates Pods had not.

The thing Harsh forgot about is the **template**. Every Pod a controller creates is stamped from it, and editing a Pod never touches it. This lesson explains how templates work, where they appear, and how to change them the right way.

![Map of this topic. A black header node named Templates points to six parts. A stamp, not an object, the Pod template idea. Edit means new rollout, the pod-template-hash. Where templates live, from Deployment to CronJob. Nested templates, jobTemplate and volumeClaimTemplates. Labels and selector, the matching rule. And interview questions, what they really ask.](../images/kubernetes-templates/1796029450060-35742261.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. A Template Is a Stamp, Not a Pod

> 💡 **In one line**
> 
> A Pod template is the `spec.template` section inside a workload object, a complete description of a Pod (its labels and its Pod spec) that a controller copies every time it needs to create a new Pod.

A template on its own runs nothing. It is a blueprint stored inside a Deployment, ReplicaSet, StatefulSet, DaemonSet or Job. The controller watches how many Pods exist, compares that with what you asked for, and creates new Pods by copying the template. Each Pod it creates is a separate object with its own name, IP address and lifecycle.

This has one big consequence. Once a Pod exists, it has no live link back to the template. Changing a running Pod does not change the template, and changing the template does not edit running Pods in place. The controller replaces them instead. That is exactly why Harsh's hand edits vanished when new Pods were created.

> Fix the stamp, not the copies. The copies get thrown away all the time.

---

## 2. Where Templates Live

Every controller that manages Pods carries a Pod template. The structure inside is always the same `PodTemplateSpec`: a `metadata` block and a `spec` block, just like a standalone Pod without the `apiVersion` and `kind` lines.

| Object | Where the template sits | What happens when you change it |
|---|---|---|
| Deployment | spec.template | New ReplicaSet, rolling update by default |
| ReplicaSet | spec.template | Only new Pods use it; existing Pods stay as they are |
| StatefulSet | spec.template and spec.volumeClaimTemplates | Pods replaced one by one, highest ordinal first |
| DaemonSet | spec.template | Pods replaced node by node (RollingUpdate) or only when you delete them (OnDelete) |
| Job | spec.template | The Pod template cannot be changed after the Job is created |
| CronJob | spec.jobTemplate.spec.template | Only Jobs created after the change use it |

---

## 3. Anatomy of a Pod Template

Here is the checkout Deployment the way Harsh's team keeps it in Git. The outer spec says how many Pods and which ones; the template says what each Pod looks like.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  labels:
    app: checkout
spec:
  replicas: 8
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
        tier: backend
      annotations:
        prometheus.io/scrape: "true"
    spec:
      containers:
        - name: checkout
          image: registry.example.in/checkout:2.4.1
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*`spec.selector` tells the Deployment which Pods it owns. `spec.template.metadata.labels` are the labels every new Pod gets. `spec.template.spec` is a full Pod spec.*

- **template.metadata.labels:** must include every label in `spec.selector.matchLabels`. Extra labels like `tier: backend` are allowed.
- **template.metadata.annotations:** copied onto each Pod. Tools such as Prometheus read them. Changing an annotation here also counts as a template change.
- **template.spec:** containers, images, ports, resources, probes, volumes and the security context. Deployments only accept `restartPolicy: Always` here.

You can check what fields a template accepts straight from the cluster. The output below comes from kubectl 1.34 against a recent cluster; the text may be worded slightly differently on your version.

```bash
kubectl explain deployment.spec.template
```

```plaintext
GROUP:      apps
KIND:       Deployment
VERSION:    v1

FIELD: template <PodTemplateSpec>

DESCRIPTION:
    Template describes the pods that will be created. The only allowed
    template.spec.restartPolicy value is "Always".

FIELDS:
  metadata	<ObjectMeta>
    Standard object's metadata.

  spec	<PodSpec>
    Specification of the desired behavior of the pod.
```

#### The selector must match the template labels

If the template labels do not satisfy the selector, the API server rejects the object before anything runs. This is what you see if someone renames the template label to `app: checkout-v2` but leaves the selector alone:

```plaintext
The Deployment "checkout" is invalid: spec.template.metadata.labels: Invalid value: map[string]string{"app":"checkout-v2", "tier":"backend"}: `selector` does not match template `labels`
```

In `apps/v1` the selector of a Deployment, StatefulSet or DaemonSet is also immutable. If you truly need a new selector, you create a new object with a new name and delete the old one after traffic has moved.

---

## 4. Changing the Template Starts a Rollout

A Deployment does not compare images or environment variables one by one. It hashes the whole Pod template. If the hash changes, the Deployment creates a new ReplicaSet for that template and moves Pods over to it. The hash is stored in a label called `pod-template-hash` on the ReplicaSet and its Pods.

![How a template change rolls out, in two rows. First row: edit spec.template, changing the image from 2.4.0 to 2.4.1. The hash changes, shown in yellow as pod-template-hash. A new ReplicaSet named checkout-7c9d8b6f5d is created. Second row: new Pods are created from the new template, and the old ReplicaSet is scaled to 0, shown as the final black node.](../images/kubernetes-templates/1796029451130-461545953.png)

*Any change inside spec.template creates a new ReplicaSet. Changing replicas does not.*

```bash
kubectl set image deployment/checkout checkout=registry.example.in/checkout:2.4.1
kubectl rollout status deployment/checkout
kubectl get rs -l app=checkout
```

*`set image` edits the template, not the Pods. `get rs` then shows one ReplicaSet per template version.*

On a test cluster the output looks like this; your hashes and ages will differ.

```plaintext
deployment.apps/checkout image updated
Waiting for deployment "checkout" rollout to finish: 2 out of 8 new replicas have been updated...
Waiting for deployment "checkout" rollout to finish: 6 out of 8 new replicas have been updated...
deployment "checkout" successfully rolled out
NAME                  DESIRED   CURRENT   READY   AGE
checkout-5f6b9c7d84   0         0         0       3d
checkout-7c9d8b6f5d   8         8         8       94s
```

A few changes are worth knowing by heart:

| Change | Inside the template? | New ReplicaSet? |
|---|---|---|
| Image tag, env var, resources, probes | Yes | Yes |
| Pod label or annotation under template.metadata | Yes | Yes |
| spec.replicas | No | No, the current ReplicaSet just scales |
| Labels on the Deployment's own metadata | No | No |
| Data inside a ConfigMap the Pods read | No | No, the template text did not change |
| kubectl rollout restart | Yes, it adds a restartedAt annotation | Yes |

The ConfigMap row surprises many people. Updating a ConfigMap does not restart anything, because the template still looks the same. That is why `kubectl rollout restart` exists. It writes the annotation `kubectl.kubernetes.io/restartedAt` into the template, which changes the hash and triggers a normal rolling update.

---

## 5. Nested Templates: jobTemplate and volumeClaimTemplates

#### CronJob: a template inside a template

A CronJob does not create Pods directly. On each schedule it stamps a Job from `jobTemplate`, and that Job stamps Pods from its own `template`. Harsh's team runs a nightly settlement report this way.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: settlement-report
spec:
  schedule: "30 1 * * *"
  timeZone: Asia/Kolkata
  jobTemplate:
    spec:
      backoffLimit: 2
      template:
        spec:
          restartPolicy: OnFailure
          containers:
            - name: report
              image: registry.example.in/settlement-report:1.3.0
              args: ["--date", "yesterday"]
```

*Note the path: `spec.jobTemplate.spec.template.spec`. Job Pods must use `restartPolicy` Never or OnFailure.*

![How a CronJob uses two templates, in two rows. First row: the CronJob fires at 01:30 IST every night. Its jobTemplate, shown in yellow, stamps a new Job. The Job's own template, also yellow, stamps a Pod. Second row: the Pod runs the report and exits with code 0. The Job is marked Complete and its history is kept for review, shown as the final black node.](../images/kubernetes-templates/1796029452489-589688767.png)

*Each level of a CronJob is created from the template one level above it.*

#### StatefulSet: one PersistentVolumeClaim per replica

A StatefulSet has the usual Pod template plus `volumeClaimTemplates`. For every replica, the controller creates a separate PersistentVolumeClaim named `<claim name>-<statefulset name>-<ordinal>`.

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: postgres
spec:
  serviceName: postgres
  replicas: 3
  selector:
    matchLabels:
      app: postgres
  template:
    metadata:
      labels:
        app: postgres
    spec:
      containers:
        - name: postgres
          image: postgres:17.2
          env:
            - name: POSTGRES_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: postgres-auth
                  key: password
          volumeMounts:
            - name: data
              mountPath: /var/lib/postgresql/data
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes: ["ReadWriteOnce"]
        storageClassName: gp3
        resources:
          requests:
            storage: 20Gi
```

*Three replicas give three claims: data-postgres-0, data-postgres-1 and data-postgres-2.*

```bash
kubectl get pvc -l app=postgres
```

```plaintext
NAME              STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   AGE
data-postgres-0   Bound    pvc-3f1c2a7e-6b1d-4f0e-9c55-1a2b3c4d5e01   20Gi       RWO            gp3            12d
data-postgres-1   Bound    pvc-8d4e5f60-2a3b-4c5d-8e9f-0a1b2c3d4e02   20Gi       RWO            gp3            12d
data-postgres-2   Bound    pvc-a1b2c3d4-5e6f-4a7b-9c8d-7e6f5a4b3c03   20Gi       RWO            gp3            12d
```

The claims carry the `app: postgres` label because the controller copies the selector labels onto them. By default these claims are kept when you scale down or delete the StatefulSet, so data survives. You also cannot freely edit `volumeClaimTemplates` on an existing StatefulSet, so plan the size and storage class before the first apply.

---

## 6. Pod Templates vs Helm Templates

The word template means two different things in Kubernetes conversations, and interviewers like to check that you know which is which.

|  | Pod template | Helm template | Kustomize |
|---|---|---|---|
| What it is | A field inside a workload object | A text file with Go template syntax | Plain YAML plus patches |
| Who processes it | Controllers inside the cluster | The helm CLI, before anything is sent | kubectl apply -k or kustomize build |
| Example syntax | spec.template.spec.containers | {{ .Values.image.tag }} | patches and images in kustomization.yaml |
| Output | Real Pods | Plain manifests sent to the API server | Plain manifests sent to the API server |

They meet in one common trick. A Helm chart can put a hash of its ConfigMap into the Pod template annotations, so any config change also changes the Pod template and causes a rollout:

```yaml
spec:
  template:
    metadata:
      labels:
        app: {{ .Values.name }}
      annotations:
        checksum/config: {{ include (print $.Template.BasePath "/configmap.yaml") . | sha256sum }}
```

*This is a Helm chart file, not plain YAML. Helm renders the curly braces before the manifest reaches the cluster.*

Kustomize gets the same effect with `configMapGenerator`, which adds a content hash to the ConfigMap name, so the reference inside the Pod template changes whenever the data changes.

---

## 7. Harsh's Incident, Replayed Properly

Two weeks later the same kind of bug hit the coupon service. This time Harsh fixed the stamp, not the copies, and the whole fix took 9 minutes with nothing coming back the next day.

1. **Change the template in Git:** bump the image to the fixed tag in the Deployment manifest and get a quick review.
2. **Preview the change:** `kubectl diff -f coupon.yaml` shows only `spec.template.spec.containers[0].image` changing.
3. **Apply it:** `kubectl apply -f coupon.yaml` updates the template, and the Deployment creates a new ReplicaSet.
4. **Watch the rollout:** `kubectl rollout status deployment/coupon` waits until every Pod is replaced and ready.
5. **Confirm every Pod:** `kubectl get pods -l app=coupon -o jsonpath='{.items[*].spec.containers[0].image}'` prints the new tag for all replicas.
6. **Keep a way back:** `kubectl rollout undo deployment/coupon` returns to the previous ReplicaSet if the fix misbehaves.

> 💡 **What changed**
> 
> The tools were the same kubectl commands. What changed was where Harsh made the edit. A Pod is temporary, and a node drain, a crash or an autoscaler can replace it at any time. The template is what every future Pod is built from, so a fix only sticks when it lives there.

---

## 8. Common Myths

**✅ Pros**

- Reality: editing a Pod changes only that Pod; replacements are stamped from the unchanged template.
- Reality: any change under spec.template, even one annotation, creates a new ReplicaSet and a rollout.
- Reality: updating a ConfigMap alone does not restart Pods; you need a template change or a restart.
- Reality: Pod templates are a core Kubernetes field and have nothing to do with Helm's text templates.

**❌ Cons**

- Myth: if you fix all running Pods, the problem is solved for good.
- Myth: only an image change triggers a rollout.
- Myth: Pods pick up new ConfigMap environment values on their own.
- Myth: you need Helm to use templates in Kubernetes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hot fixing Pods with kubectl edit pod | New Pods come back with the old spec | Change the Deployment template and roll out |
| Renaming template labels without the selector | The API server rejects the Deployment | Keep selector and template labels in sync from the start |
| Expecting a ConfigMap edit to restart Pods | Pods keep old env values for days | Use rollout restart, a checksum annotation or configMapGenerator |
| Putting a timestamp annotation in the template on every CI run | Every pipeline run restarts all Pods | Only change the template when something real changed |
| Using restartPolicy Always in a Job template | The Job is rejected at create time | Use Never or OnFailure for Job and CronJob Pods |
| Sizing volumeClaimTemplates casually | Hard to change later on a live StatefulSet | Decide size and storage class before the first apply |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Pod template? | spec.template, a PodTemplateSpec of labels and Pod spec that controllers copy to create Pods |
| Why must template labels match the selector? | The controller finds its Pods by selector; mismatch is rejected; selector is immutable in apps/v1 |
| What triggers a new ReplicaSet? | Any change under spec.template, tracked by pod-template-hash; replicas changes do not |
| How do you restart Pods after a ConfigMap change? | kubectl rollout restart, or a checksum annotation in the template |
| What is volumeClaimTemplates? | StatefulSet field that creates one PVC per replica, named claim, set and ordinal |

#### A weak answer and a strong one

> A template is the part of the Deployment where you write the container image.

> A Pod template is the spec.template field inside a Deployment, StatefulSet, DaemonSet or Job. Controllers copy it to create every Pod, so running Pods have no live link to it. In a Deployment any template change creates a new ReplicaSet tracked by pod-template-hash, which is how rolling updates and rollbacks work. I once saw a team hot fix Pods directly, and the bug returned when the autoscaler replaced them, so I always fix the template.

The strong answer names the field, explains the copy behaviour, links it to rollouts and ends with a real failure, which leads the interviewer into questions the candidate can handle.

---

## 11. Try This Today

You can do this in about 25 minutes on a free local cluster with kind or minikube.

- **Create:** save the checkout Deployment above with the public image `nginx:1.27` instead of the private one, and apply it.
- **Break the copy:** run `kubectl set image pod/<one pod> checkout=nginx:1.28`, then delete that Pod and check which image its replacement runs.
- **Fix the stamp:** run `kubectl set image deployment/checkout checkout=nginx:1.28` and watch `kubectl get rs -l app=checkout` show a new ReplicaSet.
- **Compare:** run `kubectl scale deployment/checkout --replicas=4` and confirm no new ReplicaSet appears.
- **Restart:** run `kubectl rollout restart deployment/checkout` and find the restartedAt annotation with `kubectl get deploy checkout -o yaml`.

---

## 12. Key Takeaways

- A Pod template is a blueprint inside a workload; controllers copy it to create every Pod.
- Editing a running Pod never changes the template, so the next replacement undoes the fix.
- Template labels must satisfy the selector, and the selector cannot change in apps/v1.
- Any change under spec.template creates a new ReplicaSet tracked by pod-template-hash; scaling does not.
- CronJobs nest jobTemplate around a Pod template, and StatefulSets add volumeClaimTemplates for one PVC per replica.
- Next up is **Common Manifest Patterns**, which puts Deployments, Services, ConfigMaps and Ingress together into the shapes real teams reuse every day.
