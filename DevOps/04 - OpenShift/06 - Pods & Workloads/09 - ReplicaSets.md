# ReplicaSets

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-replicasets

Shanaya was an SRE at a grocery delivery startup in Pune. The order tracking API, the service that shows customers where their rider is, ran on an OpenShift 4.16 cluster with three pods. Those pods had been created two years earlier from three separate YAML files with `kind: Pod`, because a developer had copied them from a tutorial. Nobody had looked at them since. They simply ran.

At 9:40 PM on a busy Saturday, one worker node crashed. Two of the three tracking pods lived on it. The cluster noticed the node was gone, and a few minutes later the two pods were removed, but nothing created new ones. A single pod was now handling around 1,800 requests per second. Response time went from 120 milliseconds to over 4 seconds, and about 6,000 customers saw "tracking unavailable" while their groceries were on the way.

Shanaya found the cause after 35 minutes and recreated the pods by hand with `oc apply`. The real fix was one word in the YAML. A bare pod has nobody looking after it. A **ReplicaSet** does exactly that job, and this lesson shows how it works and why you will rarely create one yourself.

![Map of this topic. A black header node reads ReplicaSets and points to six parts. What a ReplicaSet is, keeps N pods alive. The YAML, replicas, selector and template. The reconcile loop, count, compare and act. Hands on with oc, scale, delete and describe. Shanaya's outage, bare pods, fixed. And interview questions, what they really ask.](../images/openshift-replicasets/1796026576515-661305572.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ReplicaSet Is

> 💡 **In one line**
> 
> A ReplicaSet is a Kubernetes object, also used as is on OpenShift, that keeps a fixed number of identical pods running at all times by creating new pods from a template whenever the count drops and deleting extras whenever it rises.

A pod on its own is mortal. If its node dies, if someone deletes it, or if it is evicted for lack of memory, it is gone for good. A ReplicaSet wraps pods in a promise: *there will always be this many of them*. It lives in the `apps/v1` API group, and the logic behind it runs inside the Kubernetes controller manager, which OpenShift runs as part of its control plane.

Three things define a ReplicaSet. A **replica count** says how many pods you want. A **selector** says which pods count as its own, based on labels. A **pod template** says what a new pod should look like when one has to be created.

> A ReplicaSet does not care which pods exist. It only cares how many matching pods exist.

---

## 2. The ReplicaSet YAML, Field by Field

This is the manifest Shanaya wrote to replace the three bare pods. It uses an image from the internal OpenShift registry and a security context that passes the default `restricted-v2` security context constraint without any extra permissions.

```yaml
apiVersion: apps/v1
kind: ReplicaSet
metadata:
  name: order-tracker
  namespace: tracking
  labels:
    app: order-tracker
spec:
  replicas: 3
  selector:
    matchLabels:
      app: order-tracker
      tier: api
  template:
    metadata:
      labels:
        app: order-tracker
        tier: api
    spec:
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/tracking/order-tracker:1.4.2
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 100m
              memory: 256Mi
            limits:
              memory: 512Mi
          securityContext:
            allowPrivilegeEscalation: false
            runAsNonRoot: true
            capabilities:
              drop: ["ALL"]
            seccompProfile:
              type: RuntimeDefault
```

*order-tracker-rs.yaml: three replicas of the tracking API.*

- **spec.replicas:** the desired number of pods. If you leave it out, the default is 1.
- **spec.selector:** required in `apps/v1` and cannot be changed after creation. It supports `matchLabels` and the richer `matchExpressions`, such as `tier In (api, worker)`.
- **spec.template.metadata.labels:** must satisfy the selector, or the API server rejects the object. Otherwise the ReplicaSet would create pods it could never count.
- **spec.template.spec:** an ordinary pod spec: containers, ports, resources, probes, volumes and security settings.

> **Note**
> 
> On OpenShift, pods run with a random high user ID by default. That is why the image must work as a non root user and listen on a port above 1024, here 8080. A plain Docker Hub nginx image fails for this reason, while Red Hat UBI images are built for it.

---

## 3. The Reconcile Loop

A ReplicaSet controller does not run a script once. It runs a loop forever, comparing what you asked for with what actually exists. Kubernetes calls this **reconciliation**, and nearly every controller you will meet on OpenShift works the same way.

![Reconcile loop of a ReplicaSet in two rows. Top row from left to right: desired state, replicas set to 3. The controller counts pods matching the selector. Compare, highlighted in yellow: 2 running, 3 wanted. Bottom row: act, highlighted in yellow, create 1 pod from the template. Then the outcome in black: the new pod is scheduled and has its owner reference set.](../images/openshift-replicasets/1796026577977-412906263.png)

*The controller is woken by pod events, compares counts and acts only on the difference.*

1. The controller watches pods and ReplicaSets through the API server, so a deleted or failed pod wakes it up within moments.
2. It counts the active pods that match the selector and are owned by this ReplicaSet.
3. If there are fewer than `spec.replicas`, it creates new pods from the template with names like `order-tracker-4hx9t`.
4. If there are more, it deletes the extras, choosing pods that are not yet scheduled, not ready or recently created before healthy older ones.
5. Each pod it creates gets an `ownerReferences` entry pointing at the ReplicaSet, so the cluster knows who is responsible for it.

One detail matters a lot in incidents. If a pod is deleted, replacement is almost instant. If a whole node stops responding, OpenShift first waits for the default toleration of 300 seconds before it evicts the pods there. Only then does the ReplicaSet see fewer pods and create replacements. Running more than one replica is what covers those five minutes.

---

## 4. Creating and Watching a ReplicaSet

The outputs below are from an OpenShift 4.16 cluster; your pod names, ages and node names will differ.

```bash
oc apply -f order-tracker-rs.yaml
oc get rs order-tracker
oc get pods -l app=order-tracker -o wide
```

*Create the ReplicaSet, check its counts, then list its pods and the nodes they landed on.*

```plaintext
replicaset.apps/order-tracker created
NAME            DESIRED   CURRENT   READY   AGE
order-tracker   3         3         3       41s
NAME                  READY   STATUS    RESTARTS   AGE   IP             NODE
order-tracker-4hx9t   1/1     Running   0          41s   10.128.2.37    worker-0
order-tracker-m2qzd   1/1     Running   0          41s   10.131.0.112   worker-1
order-tracker-x7wpl   1/1     Running   0          41s   10.129.2.54    worker-2
```

**DESIRED** is what you asked for, **CURRENT** is how many pods exist, and **READY** is how many pass their readiness checks. When the three numbers match, the ReplicaSet is happy. Now test the promise by deleting a pod on purpose.

```bash
oc delete pod order-tracker-4hx9t
oc get pods -l app=order-tracker
```

```plaintext
pod "order-tracker-4hx9t" deleted
NAME                  READY   STATUS    RESTARTS   AGE
order-tracker-m2qzd   1/1     Running   0          3m10s
order-tracker-q8vnc   1/1     Running   0          6s
order-tracker-x7wpl   1/1     Running   0          3m10s
```

A new pod, `order-tracker-q8vnc`, appeared six seconds ago. The events on the ReplicaSet record exactly what the controller did.

```bash
oc describe rs order-tracker
```

*The output is long; only the Events section at the end is shown below.*

```plaintext
Events:
  Type    Reason            Age    From                   Message
  ----    ------            ----   ----                   -------
  Normal  SuccessfulCreate  3m10s  replicaset-controller  Created pod: order-tracker-4hx9t
  Normal  SuccessfulCreate  3m10s  replicaset-controller  Created pod: order-tracker-m2qzd
  Normal  SuccessfulCreate  3m10s  replicaset-controller  Created pod: order-tracker-x7wpl
  Normal  SuccessfulCreate  6s     replicaset-controller  Created pod: order-tracker-q8vnc
```

---

## 5. Scaling, Ownership and Deleting

#### Scale up or down

```bash
oc scale rs/order-tracker --replicas=5
oc get rs order-tracker
```

*Scaling only changes spec.replicas. The controller does the rest.*

```plaintext
replicaset.apps/order-tracker scaled
NAME            DESIRED   CURRENT   READY   AGE
order-tracker   5         5         3       6m2s
```

READY lags for a few seconds while the two new pods start. In a GitOps setup you would change `replicas` in Git instead, because a manual scale is overwritten at the next sync.

#### Who owns this pod?

```bash
oc get pod order-tracker-q8vnc -o jsonpath='{.metadata.ownerReferences[0].kind}/{.metadata.ownerReferences[0].name}{"\n"}'
```

```plaintext
ReplicaSet/order-tracker
```

#### Delete with or without the pods

```bash
oc delete rs order-tracker
oc delete rs order-tracker --cascade=orphan
```

*Run only one of these. The first deletes the ReplicaSet and its pods. The second keeps the pods running as bare pods.*

Orphaning is rarely what you want in production, but it is handy when you need to hand existing pods to a new owner without restarting them. A new ReplicaSet with a matching selector will *adopt* pods that have no owner.

---

## 6. Where ReplicaSets Fit on OpenShift

Here is the honest part. You will almost never write a ReplicaSet by hand at work. A **Deployment** creates and manages ReplicaSets for you, one per version of your pod template. That is how rolling updates and rollbacks work.

![Ownership chain from top to bottom. A grey Deployment named order-tracker owns two ReplicaSets. The current ReplicaSet, highlighted in yellow, runs image 1.4.3 and owns 3 pods. The old ReplicaSet runs image 1.4.2 and has been scaled to 0 pods. Below it are three black pod nodes named order-tracker with a hash and the suffixes 4hx9t, m2qzd and x7wpl.](../images/openshift-replicasets/1796026578925-324484178.png)

*A Deployment owns ReplicaSets, and each ReplicaSet owns its pods.*

|  | ReplicationController | ReplicaSet | Deployment |
|---|---|---|---|
| API group | core v1 | apps/v1 | apps/v1 |
| Selector type | Equality only, a plain map | matchLabels and matchExpressions | Same as ReplicaSet |
| Rolling updates | No, not on its own | No, template changes skip old pods | Yes, by switching ReplicaSets |
| Rollback | No | No | Yes, oc rollout undo |
| Who uses it on OpenShift | DeploymentConfig, now deprecated | Created by Deployments | Recommended for new apps |
| Write it yourself? | Only for legacy reasons | Rarely, mostly to learn | Yes, this is the normal choice |

The rollout gap is easy to prove. Change the image on a ReplicaSet and look at the pods.

```bash
oc set image rs/order-tracker api=image-registry.openshift-image-registry.svc:5000/tracking/order-tracker:1.4.3
oc get pods -l app=order-tracker -o custom-columns=NAME:.metadata.name,IMAGE:.spec.containers[0].image
```

```plaintext
replicaset.apps/order-tracker image updated
NAME                  IMAGE
order-tracker-m2qzd   image-registry.openshift-image-registry.svc:5000/tracking/order-tracker:1.4.2
order-tracker-q8vnc   image-registry.openshift-image-registry.svc:5000/tracking/order-tracker:1.4.2
order-tracker-x7wpl   image-registry.openshift-image-registry.svc:5000/tracking/order-tracker:1.4.2
```

The template now says 1.4.3, but every running pod still has 1.4.2. Only pods created later will get the new image. A ReplicaSet keeps a count; it does not roll anything out.

---

## 7. Shanaya's Outage, Replayed Properly

After the Saturday incident, Shanaya made four changes in one pull request.

1. **Replace the bare pods:** delete the three `kind: Pod` files and add one workload with `replicas: 3`. In the end it became a Deployment, which creates a ReplicaSet underneath.
2. **Add a readiness probe:** so a pod only receives traffic once it can answer `/healthz`.
3. **Spread the pods:** add a topology spread constraint on `kubernetes.io/hostname` so the replicas spread evenly across worker nodes.
4. **Alert on the gap:** page when available replicas stay below desired for more than 10 minutes.

Five weeks later another worker node failed during the evening rush. The pods on the healthy nodes kept serving, latency rose only to about 300 milliseconds, and replacement pods were running on other nodes roughly five and a half minutes after the failure. Nobody was paged, and no customer saw an error.

> 💡 **What changed**
> 
> The application code was identical. What changed was ownership. Every pod now had a controller responsible for keeping the count right, so a lost node turned into a short slowdown instead of a 35 minute outage.

---

## 8. Common Myths

**✅ Pros**

- Reality: a ReplicaSet only keeps the count. Changing its template does not touch running pods.
- Reality: on OpenShift you normally create a Deployment and let it manage ReplicaSets.
- Reality: a ReplicaSet counts any pod that matches its selector and has no other owner.
- Reality: replacements after a node failure take about five minutes by default, so one replica is never enough.

**❌ Cons**

- Myth: a ReplicaSet updates pods to a new image for you.
- Myth: you should write ReplicaSets yourself for every app.
- Myth: a ReplicaSet only knows the pods it created itself.
- Myth: with a ReplicaSet, a single replica is highly available.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running production as bare pods | A lost node or eviction removes them for good | Use a Deployment so a ReplicaSet owns every pod |
| Starting a test pod with the same labels | The ReplicaSet adopts it and deletes a pod to get back to 3 | Give test pods their own labels |
| Scaling a ReplicaSet owned by a Deployment | The Deployment sets the count back straight away | Scale the Deployment instead |
| Expecting a new image after oc set image rs | Old pods keep the old image until they die | Use a Deployment for rollouts |
| Overlapping selectors in one namespace | Two controllers fight over the same pods | Use unique labels such as app plus tier |

---

## 10. Interview Questions on This Topic

ReplicaSets usually come up just before the Deployment questions, as a check that you understand controllers.

| Question | What a strong answer includes |
|---|---|
| What does a ReplicaSet do? | Keeps a set number of matching pods running using a selector and a template |
| ReplicaSet vs Deployment? | Deployment manages ReplicaSets and adds rolling updates, history and rollback |
| ReplicaSet vs ReplicationController? | RS supports set based selectors; RC is older and used by DeploymentConfig |
| How does it know which pods are its own? | Label selector plus ownerReferences; it can adopt orphan pods |
| Node dies, how fast are pods replaced? | After the node is marked unreachable and the 300 second toleration expires |

#### A weak answer and a strong one

> A ReplicaSet is used to run multiple copies of a pod so the application is scalable.

> A ReplicaSet is a controller that keeps a fixed number of pods matching its label selector, creating pods from its template when the count drops and deleting extras when it rises. It does not roll out template changes, which is why we use Deployments that create a new ReplicaSet per version. I once replaced bare pods with a Deployment after a node failure took two of three pods down for good.

The strong answer explains the loop, names the limitation and connects it to Deployments. The real example at the end shows the candidate has seen the failure mode.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, which gives you a project on a real cluster for 30 days. The same steps work on OpenShift Local or any Kubernetes cluster with kubectl.

- **Create:** save the YAML from section 2 with the image `registry.access.redhat.com/ubi9/httpd-24`, remove the namespace line and run `oc apply -f`.
- **Break it:** delete one pod and run `oc get pods -w` to watch the replacement appear.
- **Scale:** run `oc scale rs/order-tracker --replicas=1` and note which pods were removed.
- **Adopt:** run `oc delete rs order-tracker --cascade=orphan`, apply the YAML again and check that no new pods were created.
- **Clean up:** `oc delete rs order-tracker`.

---

## 12. Key Takeaways

- A ReplicaSet keeps a fixed number of identical pods running using a replica count, a label selector and a pod template.
- It works by reconciliation: count matching pods, compare with the desired number, create or delete the difference.
- Ownership is tracked with ownerReferences, and orphan pods with matching labels get adopted.
- Changing the template does not update running pods, so a ReplicaSet alone cannot roll out a new version.
- On OpenShift you normally let a Deployment create ReplicaSets, and you avoid bare pods in production.
- Next up is **Deployments**, which shows how one object manages ReplicaSets to give you rolling updates, history and one command rollbacks.
