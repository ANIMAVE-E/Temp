# Deployment Manifest

*Kubernetes › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-deployment-manifest

Aadhya was a backend engineer at a cloud kitchen startup in Hyderabad that took about 3,000 orders an hour on a Friday night. The `order-api` service had just moved to Kubernetes, and Aadhya wrote its Deployment YAML in twenty minutes by copying a tutorial. It had a name, six replicas, a selector and an image tagged `latest`. It worked on staging, so it went to production.

Then came the weekend biryani sale. At 8:05 PM a small coupon fix was deployed. The new Pods were added to the Service the moment their containers started, but the Spring Boot app needed about 45 seconds to warm up, so customers got 502 errors at checkout. Two Pods restarted during the rollout and quietly pulled a newer `latest` image that had never been tested. One node ran out of memory because no Pod declared how much it needed. For nine minutes the app limped. About 1,400 orders failed, close to ₹5.6 lakh of food that never left the kitchen.

Kubernetes did exactly what the YAML said. The YAML just did not say enough. This lesson walks through a Deployment manifest field by field so that yours does.

![Map of this topic. At the top is Deployment Manifest. Below it are six parts in a dashed box: four top fields, apiVersion, kind, metadata and spec. The Pod template, with image, resources and probes. Deployment spec, with replicas, selector and strategy. Validate and apply, with dry run, diff and apply. Labels must match, the selector and the template. And interview questions, what they ask.](../images/kubernetes-deployment-manifest/1796028845294-587856839.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Manifest Is

> 💡 **In one line**
> 
> A Deployment manifest is a YAML file that declares how many copies of a Pod you want, exactly what each Pod looks like, and how Kubernetes should replace them when the template changes.

You do not tell Kubernetes to start six containers. You hand it a description of the end state, and controllers keep the cluster matching it. The manifest is that description, so every gap in it becomes a gap in production.

Most teams keep manifests in Git next to the code, apply them from CI or a GitOps tool like Argo CD or Flux, and review changes in pull requests like any other code.

---

## 2. The Four Top Level Fields

Every Kubernetes object has the same four fields at the top. For a Deployment they look like this.

| Field | Value for a Deployment | What it does |
|---|---|---|
| apiVersion | apps/v1 | The API group and version. extensions/v1beta1 and apps/v1beta2 were removed years ago |
| kind | Deployment | The type of object to create |
| metadata | name, namespace, labels, annotations | Identifies the object; the name must be unique in its namespace |
| spec | replicas, selector, strategy, template | The desired state the controller works towards |

There is a fifth section, `status`, but you never write it. The controller fills it in with counts like `readyReplicas` and `updatedReplicas`, and you read it with `kubectl get`.

---

## 3. A Production Ready Manifest

Here is the manifest Aadhya should have written. It passes `kubeconform` and `yamllint`; each part is explained in the next two sections.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-api
  namespace: food
  labels:
    app: order-api
    team: checkout
  annotations:
    kubernetes.io/change-cause: "2.8.1 coupon fix"
spec:
  replicas: 6
  revisionHistoryLimit: 10
  minReadySeconds: 10
  progressDeadlineSeconds: 300
  selector:
    matchLabels:
      app: order-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 2
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: order-api
        team: checkout
    spec:
      terminationGracePeriodSeconds: 40
      securityContext:
        runAsNonRoot: true
        runAsUser: 10001
      containers:
        - name: order-api
          image: registry.example.com/food/order-api:2.8.1
          imagePullPolicy: IfNotPresent
          ports:
            - name: http
              containerPort: 8080
          env:
            - name: SPRING_PROFILES_ACTIVE
              value: prod
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: order-api-db
                  key: password
          resources:
            requests:
              cpu: 500m
              memory: 768Mi
            limits:
              memory: 768Mi
          startupProbe:
            httpGet:
              path: /actuator/health/liveness
              port: http
            periodSeconds: 5
            failureThreshold: 24
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: http
            periodSeconds: 5
            failureThreshold: 3
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: http
            periodSeconds: 10
            failureThreshold: 3
```

*order-api.yaml: a Deployment that is safe to roll out during peak traffic.*

![Structure of the manifest. At the top, in black, is Deployment order-api with apiVersion apps/v1. It branches to metadata, holding name, namespace and labels, and to spec, highlighted in yellow, which says how many Pods and how to update them. Spec branches to two parts: replicas, strategy and selector, which ask for 6 Pods labelled app order-api. And the template, highlighted in yellow, the Pod blueprint. The template branches to template labels, which must match the selector, and to containers, with image, resources and probes.](../images/kubernetes-deployment-manifest/1796028845972-663824283.png)

*The Deployment spec wraps a full Pod spec inside spec.template.*

---

## 4. The Deployment Spec, Field by Field

| Field | Default | What Aadhya set and why |
|---|---|---|
| replicas | 1 | 6, enough for Friday load with one Pod to spare |
| selector.matchLabels | None, it is required | app: order-api; cannot be changed after creation |
| strategy.type | RollingUpdate | Kept RollingUpdate; Recreate stops every Pod first |
| maxSurge | 25% | 2, so up to 8 Pods exist during a rollout |
| maxUnavailable | 25% | 0, so serving capacity never drops below 6 |
| minReadySeconds | 0 | 10, a Pod must stay ready 10 seconds before it counts |
| progressDeadlineSeconds | 600 | 300, a stuck rollout is flagged after 5 minutes |
| revisionHistoryLimit | 10 | 10, enough old ReplicaSets to roll back |

With six replicas, the default `maxUnavailable: 25%` rounds down to one Pod, so one sixth of capacity can disappear during every deploy. On a sale night that matters. Setting it to 0 and allowing a surge of 2 means new Pods come up first and old ones leave only after replacements are ready.

> **Note**
> 
> When `progressDeadlineSeconds` passes, Kubernetes does not roll back by itself. It marks the Deployment with `Progressing=False` and reason `ProgressDeadlineExceeded`, and `kubectl rollout status` exits with an error so your pipeline can act.

---

## 5. The Pod Template: Where Most Bugs Hide

Everything under `spec.template` is a normal Pod spec. These are the fields that would have saved Aadhya's Friday.

- **image with a fixed tag:** `order-api:2.8.1` instead of `latest`. A fixed tag means every Pod runs the same code, and a new tag is a new revision you can roll back. With `latest` or no tag, `imagePullPolicy` defaults to Always and restarts can pull untested builds.
- **resources:** requests tell the scheduler how much CPU and memory to reserve; the memory limit stops one Pod from eating a whole node. Equal memory request and limit keeps memory behaviour predictable.
- **startupProbe:** gives the JVM up to 24 × 5 = 120 seconds to boot before the other probes start, so slow starts are not killed.
- **readinessProbe:** the Pod joins the Service only after `/actuator/health/readiness` returns success. This alone would have stopped the 502s.
- **livenessProbe:** restarts a container that hangs. Point it at a cheap endpoint that does not check the database, or a slow database restarts every Pod.
- **secretKeyRef:** the password comes from a Secret, so it never sits in Git.
- **terminationGracePeriodSeconds and securityContext:** 40 seconds to finish in flight orders on shutdown, and the container runs as a non root user.

---

## 6. Selector and Template Labels Must Match

The selector tells the Deployment which Pods belong to it. The template labels are what new Pods get. If the selector does not match the template, the API server refuses the object. Here is the classic typo.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-api
spec:
  replicas: 6
  selector:
    matchLabels:
      app: order-api
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      containers:
        - name: order-api
          image: registry.example.com/food/order-api:latest
```

*A tutorial style manifest with one extra letter in the template label.*

```bash
kubectl apply -f order-api-bad.yaml
```

```plaintext
The Deployment "order-api" is invalid: spec.template.metadata.labels: Invalid value: map[string]string{"app":"orders-api"}: `selector` does not match template `labels`
```

Notice that `kubeconform` passes this file, because each field is valid on its own. Only the API server checks that the two agree. Two more rules matter here.

- **The selector is immutable:** in apps/v1 you cannot change `spec.selector` on an existing Deployment. To change it you delete and recreate the Deployment, which is a planned change, not a quick edit.
- **Selectors must not overlap:** if two Deployments select the same labels, their controllers fight over the same Pods. Keep one unique label per app.

---

## 7. Validate, Diff and Apply

A safe change goes through three commands. These outputs are from a `kind` cluster on Kubernetes 1.34; paths and generation numbers will differ.

#### Ask the API server without saving anything

```bash
kubectl apply -f order-api.yaml --dry-run=server
```

```plaintext
deployment.apps/order-api configured (server dry run)
```

Server dry run runs the full validation, including the selector check and admission policies, but stores nothing. Client dry run (`--dry-run=client`) only checks the file locally and misses these.

#### See exactly what will change

```bash
kubectl diff -f order-api.yaml
```

```plaintext
diff -u -N /tmp/LIVE-2381940712/apps.v1.Deployment.food.order-api /tmp/MERGED-1736520984/apps.v1.Deployment.food.order-api
--- /tmp/LIVE-2381940712/apps.v1.Deployment.food.order-api
+++ /tmp/MERGED-1736520984/apps.v1.Deployment.food.order-api
@@ -8,7 +8,7 @@
   creationTimestamp: "2026-11-20T09:12:44Z"
-  generation: 4
+  generation: 5
   labels:
@@ -52,7 +52,7 @@
       containers:
-      - image: registry.example.com/food/order-api:2.8.0
+      - image: registry.example.com/food/order-api:2.8.1
         imagePullPolicy: IfNotPresent
```

#### Apply and wait for the result

```bash
kubectl apply -f order-api.yaml
kubectl -n food rollout status deployment/order-api --timeout=300s
```

```plaintext
deployment.apps/order-api configured
Waiting for deployment "order-api" rollout to finish: 2 out of 6 new replicas have been updated...
Waiting for deployment "order-api" rollout to finish: 4 out of 6 new replicas have been updated...
Waiting for deployment "order-api" rollout to finish: 2 old replicas are pending termination...
deployment "order-api" successfully rolled out
```

![What happens after apply, in two rows. First row: kubectl apply sends the YAML. The API server validates and stores it, highlighted in yellow. The Deployment controller creates a ReplicaSet. Second row: the ReplicaSet creates 6 Pods. The scheduler and kubelet place and start them. Finally, shown in black, readiness passes and the Pods get traffic.](../images/kubernetes-deployment-manifest/1796028846787-526268449.png)

*Your manifest is only the first step. Controllers do the rest.*

When you forget a field name, `kubectl explain deployment.spec.strategy` prints its documentation straight from the cluster's API, so it always matches your version.

---

## 8. Aadhya's Sale, Replayed Properly

Two weeks later the team ran another sale with the new manifest. Here is the deploy at 8:10 PM, right at peak.

1. **Change one line:** the image tag goes from 2.8.1 to 2.8.2 and the change cause is updated in the same commit.
2. **Review:** the pull request shows a two line diff that anyone can read.
3. **Check:** CI runs `kubeconform`, then `kubectl apply --dry-run=server` and `kubectl diff`.
4. **Roll:** two new Pods start, the startup probe waits for the JVM, readiness passes, and only then does an old Pod leave.
5. **Watch:** `kubectl rollout status` finishes in about 3 minutes; checkout errors stay at zero.
6. **Fallback ready:** if anything had gone wrong, the previous ReplicaSet was one `rollout undo` away.

> 💡 **What changed**
> 
> Same cluster, same app, same Friday traffic. The manifest now said when a Pod is ready, how much it needs, which exact build to run and how many Pods may leave at once. Kubernetes followed those instructions just as faithfully as it followed the bad ones.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: a manifest that applies cleanly can still cause downtime if probes and resources are missing.
- Reality: changing replicas in YAML scales Pods but does not create a new revision.
- Reality: schema tools check fields one by one; only a server dry run catches selector mismatches.
- Reality: a fixed image tag is what makes rollbacks meaningful.

**❌ Cons**

- Myth: if kubectl apply succeeds, the manifest is production ready.
- Myth: every edit to the YAML triggers a rolling update.
- Myth: a linter passing means the API server will accept it.
- Myth: latest is fine because the CI always builds the newest code.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the latest tag | Restarts pull untested code and rollbacks go nowhere | Pin a version or an image digest |
| No readiness probe | Pods get traffic before the app is ready, causing 502s | Add a readiness probe on a real health endpoint |
| No resource requests | Scheduler overpacks nodes and Pods get OOMKilled | Set requests and a memory limit |
| Liveness probe that checks the database | A slow database restarts every Pod at once | Keep liveness cheap; put dependencies in readiness |
| Editing the selector later | apply fails because the field is immutable | Choose the selector once; recreate if it must change |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Walk me through a Deployment manifest. | apiVersion apps/v1, metadata, spec with replicas, selector, strategy, and a Pod template |
| Why must the selector match the template labels? | The Deployment finds its Pods by label; the API server rejects a mismatch |
| Can you change the selector later? | No, it is immutable in apps/v1; you recreate the Deployment |
| How do you get zero downtime rollouts? | Readiness probe, maxUnavailable 0, sensible maxSurge, graceful shutdown |
| How do you check a manifest before applying? | kubeconform in CI, kubectl apply --dry-run=server, kubectl diff |

#### A weak answer and a strong one

> A Deployment YAML has the image and the number of replicas, and Kubernetes keeps that many Pods running.

> It is apps/v1 with metadata and a spec. The spec has replicas, an immutable selector that must match the template labels, a strategy, and the Pod template with a pinned image, requests and limits, and startup, readiness and liveness probes. For peak traffic I set maxUnavailable to 0 and maxSurge to 2. In CI we run kubeconform, then a server dry run and kubectl diff. Adding a readiness probe once took our checkout 502s during deploys down to zero.

The strong answer covers structure, the selector rule, safety fields and a real result.

---

## 11. Try This Today

About 30 minutes on a free `kind` or `minikube` cluster.

- **Write:** a Deployment for `nginx:1.28` with 3 replicas, a readiness probe on port 80 path `/`, and requests of 50m CPU and 64Mi memory.
- **Break it:** change one template label so it no longer matches the selector and run `kubectl apply --dry-run=server` to see the error.
- **Diff it:** change the image to `nginx:1.29` and run `kubectl diff -f` before applying.
- **Explore:** run `kubectl explain deployment.spec.strategy.rollingUpdate` and read about maxSurge.
- **Lint it:** install kubeconform and run it on your file; then notice it does not catch the label mismatch.

---

## 12. Key Takeaways

- A Deployment manifest has apiVersion apps/v1, kind, metadata and a spec with replicas, selector, strategy and a Pod template.
- The selector is required, immutable and must match the template labels.
- Probes, resources and a pinned image tag decide whether a rollout is safe.
- maxUnavailable 0 with a small maxSurge keeps full capacity during deploys.
- Check with kubeconform, a server dry run and kubectl diff before you apply.
- Next up is **Replication Controller**, which looks at the original way Kubernetes kept Pods running and why ReplicaSets and Deployments replaced it.
