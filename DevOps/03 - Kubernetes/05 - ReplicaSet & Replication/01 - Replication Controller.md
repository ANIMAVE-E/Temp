# Replication Controller

*Kubernetes › ReplicaSet & Replication*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-replication-controller

Yuvan joined the platform team of a general insurance company in Chennai and inherited a cluster set up back in 2017. Most apps had moved to Deployments, but the `claims-portal`, used by about 600 agents across Tamil Nadu to file claims, still ran as a ReplicationController with 4 Pods. The runbook for a release said one thing: run `kubectl rolling-update`.

On the last working day of the month, release 5.1.0 had to go out. The command failed with `unknown command`. A teammate then changed the image inside the controller and waited. Nothing happened: all 4 Pods kept running 5.0.3. Under pressure, the team started deleting Pods by hand so new ones would come up with the new image. Someone deleted three at once. With one Pod left and new ones still booting, the portal timed out for 7 minutes in the middle of month end processing, and roughly 900 claim submissions had to be redone.

Nothing was broken in Kubernetes. The team was using an object that was designed before rolling updates lived on the server. This lesson explains what a ReplicationController is, why it behaves this way, and how Yuvan later moved the portal to a Deployment without a second of downtime.

![Map of this topic. At the top is Replication Controller. Below it are six parts in a dashed box: what it is, the original Pod keeper. The control loop, count, compare and fix. Manifest and commands, apiVersion v1 and kubectl rc. No rolling updates, its biggest limit. Moving to Deployments, Yuvan's migration. And interview questions, what they ask.](../images/kubernetes-replication-controller/1796029009831-807092886.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ReplicationController Is

> 💡 **In one line**
> 
> A ReplicationController is the original Kubernetes object that keeps a fixed number of identical Pods running, creating new ones when Pods die and deleting extras when there are too many.

It was one of the first controllers in Kubernetes, long before ReplicaSets and Deployments existed. It lives in the core API group, so its apiVersion is plain `v1`, and its short name in kubectl is `rc`.

The Kubernetes documentation now recommends a Deployment, which manages ReplicaSets, for anything new. RCs are still served by the API, so old manifests keep working, but no new features are being added to them.

> A ReplicationController answers one question: are there exactly N Pods with these labels? It knows nothing about versions.

---

## 2. How It Keeps the Count

The ReplicationController is a control loop running inside `kube-controller-manager`. It watches Pods and compares what exists with what you asked for.

![The ReplicationController loop. At the top, in black, is spec.replicas 4, the desired count. It feeds the controller, highlighted in yellow, which counts Pods that match the selector. There are three outcomes. Too few: create Pods from the template. Exactly 4: do nothing. Too many: delete the extras. The create and delete paths lead to a grey box, watch again, because the loop never stops.](../images/kubernetes-replication-controller/1796029010962-390587484.png)

*The same count, compare and fix loop that every Kubernetes controller runs.*

- **A node dies:** its Pods disappear, the count drops below 4, and the controller creates replacements on healthy nodes.
- **Someone deletes a Pod:** a new one appears within seconds with a new random name.
- **Someone creates an extra Pod by hand with the same labels:** if that Pod has no other owner, the controller adopts it, sees 5, and deletes one.

---

## 3. Anatomy of a ReplicationController Manifest

```yaml
apiVersion: v1
kind: ReplicationController
metadata:
  name: claims-portal
  namespace: claims
spec:
  replicas: 4
  selector:
    app: claims-portal
  template:
    metadata:
      labels:
        app: claims-portal
    spec:
      containers:
        - name: portal
          image: registry.example.com/insure/claims-portal:5.0.3
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 512Mi
```

*claims-portal-rc.yaml as it looked in Yuvan's repo. It passes kubeconform and yamllint.*

- **apiVersion: v1:** the core group, the same as Pods and Services. Deployments and ReplicaSets use `apps/v1`.
- **selector:** a plain map of labels, with no `matchLabels` wrapper. A Pod must carry every listed label to count. If you leave the selector out, it defaults to the template labels.
- **template:** the Pod blueprint used whenever the controller needs a new Pod.
- **replicas:** the desired count. It defaults to 1.

The selector is the clearest difference from a ReplicaSet. An RC supports only equality matching: `app = claims-portal`. A ReplicaSet also supports set based matching, like this:

```yaml
selector:
  matchExpressions:
    - key: app
      operator: In
      values:
        - claims-portal
        - claims-portal-canary
    - key: env
      operator: NotIn
      values:
        - test
```

*Only possible in a ReplicaSet or Deployment selector: app is one of two values and env is anything except test.*

---

## 4. Hands On: Create, Scale and Kill a Pod

The outputs below are from a `kind` cluster running Kubernetes 1.34; Pod names and ages will differ on yours.

```bash
kubectl create namespace claims
kubectl apply -f claims-portal-rc.yaml
kubectl -n claims get rc claims-portal
```

```plaintext
namespace/claims created
replicationcontroller/claims-portal created
NAME            DESIRED   CURRENT   READY   AGE
claims-portal   4         4         4       38s
```

#### Kill a Pod and watch it come back

```bash
kubectl -n claims delete pod claims-portal-7xk2p
kubectl -n claims get pods -l app=claims-portal
```

```plaintext
pod "claims-portal-7xk2p" deleted
NAME                  READY   STATUS    RESTARTS   AGE
claims-portal-9fq4w   1/1     Running   0          2m10s
claims-portal-c8m2d   1/1     Running   0          2m10s
claims-portal-tz6vn   1/1     Running   0          2m10s
claims-portal-wd5rj   1/1     Running   0          5s
```

`claims-portal-wd5rj` is five seconds old: the replacement. The events confirm who made it.

```bash
kubectl -n claims describe rc claims-portal | tail -3
```

```plaintext
  Normal  SuccessfulCreate  2m10s  replication-controller  Created pod: claims-portal-tz6vn
  Normal  SuccessfulCreate  2m10s  replication-controller  Created pod: claims-portal-c8m2d
  Normal  SuccessfulCreate  5s     replication-controller  Created pod: claims-portal-wd5rj
```

#### Scale it

```bash
kubectl -n claims scale rc claims-portal --replicas=6
```

```plaintext
replicationcontroller/claims-portal scaled
```

---

## 5. The Big Limit: No Rolling Updates

This is what bit Yuvan's team. Changing the template of an RC changes only the blueprint for future Pods. Running Pods are left alone.

```bash
kubectl -n claims set image rc/claims-portal portal=registry.example.com/insure/claims-portal:5.1.0
kubectl -n claims get pods -l app=claims-portal -o custom-columns='NAME:.metadata.name,IMAGE:.spec.containers[0].image'
```

```plaintext
replicationcontroller/claims-portal image updated
NAME                  IMAGE
claims-portal-9fq4w   registry.example.com/insure/claims-portal:5.0.3
claims-portal-c8m2d   registry.example.com/insure/claims-portal:5.0.3
claims-portal-tz6vn   registry.example.com/insure/claims-portal:5.0.3
claims-portal-wd5rj   registry.example.com/insure/claims-portal:5.0.3
```

In the early days, `kubectl rolling-update` handled this on the client side: it created a second RC, scaled it up one Pod at a time and scaled the old one down. Because the logic ran in your terminal, a dropped laptop connection could leave the release half done. It was deprecated and then removed in kubectl 1.18.

```bash
kubectl rolling-update claims-portal --image=registry.example.com/insure/claims-portal:5.1.0
```

```plaintext
error: unknown command "rolling-update" for "kubectl"
```

Deployments moved rollout logic into the cluster. The Deployment controller creates a new ReplicaSet, shifts Pods across within `maxSurge` and `maxUnavailable`, records a revision, and can roll back. An RC has none of that.

---

## 6. ReplicationController, ReplicaSet and Deployment

|  | ReplicationController | ReplicaSet | Deployment |
|---|---|---|---|
| apiVersion | v1 | apps/v1 | apps/v1 |
| Keeps N Pods running | Yes | Yes | Yes, through ReplicaSets |
| Selector type | Equality only, plain map | Equality and set based | Equality and set based |
| Rolling updates | No (old client side tool removed) | No | Yes, server side |
| Revision history and rollback | No | No | Yes |
| Status today | Legacy, still served | Used by Deployments | The recommended default |
| kubectl short name | rc | rs | deploy |

> **Note**
> 
> A ReplicaSet is basically the next generation of the RC with richer selectors. You will rarely write either one directly; you write a Deployment and it creates ReplicaSets for you.

---

## 7. Where You Still Meet ReplicationControllers

You will not write new RCs, but you will run into them. A quick audit shows where they hide.

```bash
kubectl get rc -A
```

```plaintext
NAMESPACE   NAME             DESIRED   CURRENT   READY   AGE
claims      claims-portal    4         4         4       412d
finance     report-builder   2         2         2       689d
```

- **Clusters older than about 2018:** teams that started early often have a few RCs that nobody migrated.
- **Old YAML and Helm charts:** copied from early blog posts and never revisited.
- **OpenShift DeploymentConfigs:** they created ReplicationControllers under the hood. DeploymentConfig has been deprecated since OpenShift 4.14 in favour of Kubernetes Deployments.
- **Interviews and certifications:** the RC versus ReplicaSet question still comes up, because it tests whether you understand selectors and controllers.

---

## 8. Yuvan's Migration, Done Properly

The next week, Yuvan moved the portal to a Deployment on a normal working afternoon, with agents filing claims the whole time. The trick is to run both sets of Pods behind the same Service for a few minutes.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-portal
  namespace: claims
spec:
  replicas: 0
  selector:
    matchLabels:
      app: claims-portal
      managed-by: deployment
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: claims-portal
        managed-by: deployment
    spec:
      containers:
        - name: portal
          image: registry.example.com/insure/claims-portal:5.1.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 512Mi
```

*The new Deployment starts at 0 replicas. The extra managed-by label keeps its selector from matching the old RC Pods.*

1. **Check the Service:** its selector is only `app: claims-portal`, so it will send traffic to old and new Pods alike.
2. **Apply the Deployment** at 0 replicas, then run `kubectl -n claims scale deployment claims-portal --replicas=4`.
3. **Wait for readiness:** `kubectl -n claims rollout status deployment/claims-portal` until all 4 new Pods are ready.
4. **Drain the old set:** `kubectl -n claims scale rc claims-portal --replicas=0`.
5. **Remove the RC:** `kubectl -n claims delete rc claims-portal`.
6. **Commit** the Deployment with `replicas: 4` to Git and delete the old RC file and runbook.

![The migration in two rows. First row: apply a Deployment with a new label and 0 replicas. Scale it to 4 and wait for readiness, highlighted in yellow. The Service now sends traffic to both sets of Pods. Second row: scale the RC to 0 so the old Pods drain. Delete the RC, which has nothing left to manage. The final state, in black, is Deployment only, with rollouts and rollbacks.](../images/kubernetes-replication-controller/1796029011728-164041938.png)

*Run old and new side by side, shift capacity, then remove the old controller.*

> 💡 **Why no traffic was lost**
> 
> At no point were there fewer than 4 ready Pods behind the Service. New Pods joined only after their readiness probe passed, and old Pods left only after the new ones were serving. The 5.2.0 release a fortnight later was a single image change and one rollout status command.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: RCs still work on current clusters, but Deployments are the recommended choice for new apps.
- Reality: changing an RC template affects only Pods created after the change.
- Reality: an RC selector is a plain label map; set based operators need a ReplicaSet.
- Reality: an RC restarts lost Pods but never performs a controlled rollout.

**❌ Cons**

- Myth: ReplicationControllers were removed from Kubernetes.
- Myth: editing the image in an RC updates the running Pods.
- Myth: RC and ReplicaSet selectors are written the same way.
- Myth: an RC gives you zero downtime releases.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Following old runbooks with kubectl rolling-update | The command no longer exists | Migrate to a Deployment |
| Deleting many RC Pods at once to force a new image | Capacity drops and users see errors | Use a Deployment rollout with maxUnavailable 0 |
| Using matchLabels in an RC selector | The API rejects the manifest | Use a plain map, or switch to a ReplicaSet |
| Creating a Deployment whose selector matches the RC Pods | Ownership gets confusing during migration | Add a distinguishing label like managed-by |
| Deleting the RC before new Pods are ready | The Service has nothing healthy to route to | Scale new up first, then old down |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a ReplicationController? | The original controller that keeps N identical Pods running; apiVersion v1, short name rc |
| How is it different from a ReplicaSet? | ReplicaSet supports set based selectors; both lack rolling updates on their own |
| Why use a Deployment instead? | Server side rolling updates, revision history, rollback, pause and resume |
| What happens if you change an RC's image? | Only new Pods get it; running Pods stay on the old image |
| How would you migrate an RC with no downtime? | Deployment side by side with a distinct label, same Service, scale up new then scale down old |

#### A weak answer and a strong one

> ReplicationController and ReplicaSet are the same thing; they keep Pods running.

> Both keep a fixed number of Pods running, but the RC is the older v1 object with equality only selectors, while the ReplicaSet in apps/v1 also supports set based selectors. Neither does rollouts by itself; changing the template only affects new Pods. That is why we use Deployments. I once migrated a legacy RC by running a Deployment beside it behind the same Service, scaling the new Pods up before scaling the old ones down.

The strong answer separates the two objects precisely, explains why Deployments win and shows real migration experience.

---

## 11. Try This Today

About 20 minutes on a free `kind` or `minikube` cluster.

- **Create:** an RC for `nginx:1.28` with 3 replicas and selector `app: lab`.
- **Kill:** one Pod and check `kubectl describe rc` for the SuccessfulCreate event.
- **Change the image:** to `nginx:1.29` with `kubectl set image rc/...` and confirm the running Pods did not change.
- **Migrate:** create a Service for `app: lab`, add a Deployment with an extra label, scale it up, scale the RC to 0 and delete it.
- **Compare:** run `kubectl explain replicationcontroller.spec.selector` and `kubectl explain replicaset.spec.selector` and note the difference.

---

## 12. Key Takeaways

- A ReplicationController keeps a fixed number of identical Pods running; it is the v1 ancestor of the ReplicaSet.
- Its selector is a plain label map with equality matching only.
- Changing its template does not touch running Pods, and the old kubectl rolling-update tool is gone.
- Use Deployments for anything new; migrate RCs side by side behind the same Service.
- Next up is **Scaling Replicas**, which covers changing Pod counts by hand, declaratively and automatically, and what happens inside the cluster when you do.
