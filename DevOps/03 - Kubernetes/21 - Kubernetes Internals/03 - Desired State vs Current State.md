# Desired State vs Current State

*Kubernetes › Kubernetes Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-desired-state-vs-current-state

Aadhya was a DevOps engineer at an edtech company in Noida that ran mock tests for about 40,000 engineering aspirants every Sunday. A bug in `exam-api` was ending some tests 10 minutes early. The fix, version 3.2.0, was merged on Friday at 6 PM. The pipeline ran `kubectl apply`, got back `deployment.apps/exam-api configured` in under a second, turned green, and posted "exam-api 3.2.0 deployed" in Slack. Everyone logged off for the weekend.

On Sunday at 9 AM the tests started, and so did the complaints. About 3,200 students had their tests auto submitted early, exactly the bug that was supposedly fixed. Support received over 600 tickets before lunch. When Aadhya finally looked, the cluster had been sitting in the same state for 41 hours: two new pods stuck in `ImagePullBackOff` because the image had been pushed as `v3.2.0`, and three old pods quietly serving the buggy version.

Kubernetes had accepted the new **desired state** instantly. The **current state** never caught up. The pipeline only checked the first and announced success.

![Map of this topic. At the top is a black header node, Desired State vs Current State, pointing to a dashed box with six parts in two rows. Top row: yellow, spec and status, two halves of one object; white, three places truth lives, Git, etcd and the nodes; white, pipelines that wait, rollout status and deadlines. Bottom row: yellow, conditions and lag, reading status correctly; white, Aadhya's silent release, green pipeline with old code; grey, interview questions, what they really ask.](../images/kubernetes-desired-state-vs-current-state/1796029680150-534263479.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Halves of Every Object

> 💡 **In one line**
> 
> Desired state is what you asked for, written in an object's `spec`; current state is what controllers last observed, written in its `status`; and the whole job of Kubernetes is to keep moving the second towards the first.

Almost every Kubernetes object has both halves. You write `spec`. Controllers and the kubelet write `status`. A Deployment's `spec.replicas: 4` stays 4 until someone changes it, no matter how many pods are actually running. Its `status.availableReplicas` goes up and down as pods start, fail and get replaced.

A gap between the two is normal. It happens during every rollout, every scale up and every node failure. The real questions are how big the gap is, how long it has existed, and whether it is shrinking.

---

## 2. Three Places the Truth Lives

In practice there are three versions of the truth, and mixing them up causes most confusion.

![Where desired and current state live, in two rows. Top row from left to right: the manifest in Git, what you meant. A yellow node, spec in etcd, what the cluster wants. Controllers act by creating, updating and deleting. An arrow goes down to the second row: the real world, containers on nodes. The kubelet and controllers report what they see. A black node, status in etcd, a report that can lag.](../images/kubernetes-desired-state-vs-current-state/1796029681824-226290182.png)

*Git and spec are both desired state. Only status describes the current state, and even that is a report.*

| Where | What it holds | Written by | Command to see it |
|---|---|---|---|
| Manifest in Git | What you meant to deploy | You, through pull requests | git show, kubectl diff -f |
| spec in etcd | What the cluster is trying to achieve | kubectl, CI, GitOps tools, HPA | kubectl get -o yaml |
| Real world | Containers actually running on nodes | Container runtime | crictl ps on the node |
| status in etcd | What controllers last observed | Controllers and kubelet | kubectl get, kubectl describe |

`kubectl diff` compares your file with the stored *spec*, not with reality. It can show no difference while pods are crashing. To learn about current state you must read `status`.

---

## 3. Reading spec and status Side by Side

This is what Aadhya should have run on Friday evening. The outputs below are from the company's cluster on Sunday morning; your names will differ.

```bash
kubectl get deployment exam-api -n exams
kubectl get pods -n exams -l app=exam-api
```

```plaintext
NAME       READY   UP-TO-DATE   AVAILABLE   AGE
exam-api   3/4     2            3           41d

NAME                       READY   STATUS             RESTARTS   AGE
exam-api-5d8f7c6b9-4kq2n   1/1     Running            0          6d
exam-api-5d8f7c6b9-8xw7r   1/1     Running            0          6d
exam-api-5d8f7c6b9-tz9mc   1/1     Running            0          6d
exam-api-7c9d5f6b4-hq5vd   0/1     ImagePullBackOff   0          41h
exam-api-7c9d5f6b4-w2rjx   0/1     ImagePullBackOff   0          41h
```

`READY 3/4` compares current with desired. `UP-TO-DATE 2` says only two pods run the new template, and both are broken. Now the full object, trimmed to the parts that matter:

```bash
kubectl get deployment exam-api -n exams -o yaml
```

```plaintext
metadata:
  generation: 12
spec:
  replicas: 4
  progressDeadlineSeconds: 300
  template:
    spec:
      containers:
      - image: registry.example.in/exam-api:3.2.0
status:
  availableReplicas: 3
  conditions:
  - lastTransitionTime: "2026-10-17T06:02:44Z"
    message: Deployment has minimum availability.
    reason: MinimumReplicasAvailable
    status: "True"
    type: Available
  - lastTransitionTime: "2026-11-27T12:36:12Z"
    message: ReplicaSet "exam-api-7c9d5f6b4" has timed out progressing.
    reason: ProgressDeadlineExceeded
    status: "False"
    type: Progressing
  observedGeneration: 12
  readyReplicas: 3
  replicas: 5
  unavailableReplicas: 1
  updatedReplicas: 2
```

- **observedGeneration 12 equals generation 12:** the controller has seen the latest spec. The problem is not the control plane.
- **replicas 5:** total pods right now: 3 old plus 2 new, allowed by `maxSurge`.
- **updatedReplicas 2:** only two pods use the new template.
- **Progressing False, ProgressDeadlineExceeded:** the rollout made no progress for 300 seconds. This is the line that should have failed the pipeline.

---

## 4. Conditions: status Written as Sentences

Counts tell you how many. **Conditions** tell you what the controller thinks of the situation. Each has a `type`, a `status` of True, False or Unknown, a short `reason` and a human `message`.

| Object | Condition | What True means | Common trap |
|---|---|---|---|
| Deployment | Available | At least replicas minus maxUnavailable pods are available | Stays True during a stuck rollout |
| Deployment | Progressing | Rollout is moving or finished | False with ProgressDeadlineExceeded means stuck |
| Pod | Ready | All containers pass readiness | Running is not the same as Ready |
| Node | Ready | Kubelet is healthy and reporting | Unknown means no heartbeat, not proven dead |
| Job | Complete or Failed | Job reached a final state | Neither is set while pods retry |

> **Note**
> 
> `kubectl wait --for=condition=Available deployment/exam-api` printed *condition met* on Aadhya's broken release, because three old pods were enough for minimum availability. Waiting for Available does not prove that a rollout finished.

---

## 5. Why status Lags and Who May Write It

Status is not a live query of the world. It is the last report someone wrote. Two consequences follow.

- **Status can be stale:** the kubelet renews its node Lease about every 10 seconds. If a node loses power, it still shows Ready until the node lifecycle controller notices missed heartbeats, roughly 40 to 50 seconds depending on the version, and sets Ready to Unknown. Pods on it are evicted after their default 300 second toleration for unreachable nodes.
- **Status has its own owner:** Deployments, Pods and Nodes expose status as a separate `/status` subresource. A normal `kubectl apply` or `kubectl edit` of the main object ignores changes to status, and RBAC can grant spec and status access separately.
- **Only one direction:** controllers move current state towards spec. They never copy reality back into spec. The one apparent exception, the HPA changing replicas, is just another writer of spec acting on metrics.

> 💡 **A useful habit**
> 
> When something looks wrong, read in this order: does observedGeneration match generation, what do the counts say, and what do the conditions say. That order tells you whether the problem is the control plane, the rollout or the workload itself.

---

## 6. When Desired State Cannot Be Reached

Sometimes the gap never closes. The image does not exist, the cluster has no CPU left, a ResourceQuota blocks new pods, or a readiness probe never passes. Kubernetes does not give up and roll back on its own. It keeps trying and reports the problem in status.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: exam-api
  namespace: exams
spec:
  replicas: 4
  progressDeadlineSeconds: 300
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 25%
      maxUnavailable: 25%
  selector:
    matchLabels:
      app: exam-api
  template:
    metadata:
      labels:
        app: exam-api
    spec:
      containers:
        - name: api
          image: registry.example.in/exam-api:3.2.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
```

*`progressDeadlineSeconds` (default 600) decides when Progressing turns False. `maxUnavailable` is why three old pods kept serving.*

| Symptom in status | Usual cause | Where to look |
|---|---|---|
| Pods ImagePullBackOff | Wrong tag or missing registry credentials | kubectl describe pod, Events section |
| Pods Pending | No node has enough CPU or memory, or taints block them | Events with reason FailedScheduling |
| ReplicaFailure condition True | ResourceQuota or LimitRange rejected pod creation | kubectl describe rs |
| Running but not Ready | Readiness probe failing | kubectl logs and the probe path |

---

## 7. Making Pipelines Wait for Current State

`kubectl apply` returns when the spec is saved. It says nothing about the current state. `kubectl rollout status` watches the same fields you just read and exits with an error when the deadline passes.

![What kubectl rollout status waits for, in two rows. Top row from left to right: apply returns and the new spec is saved. The controller observes it and observedGeneration catches up. A yellow node, new Pods are created and the updated count rises. An arrow goes down to the second row: a yellow node, readiness passes and the available count rises. A deadline check asks whether there was no progress for 300 seconds. A black result node: complete, or progress deadline exceeded.](../images/kubernetes-desired-state-vs-current-state/1796029682818-498605109.png)

*The pipeline should pass only when the current state matches the desired state.*

```yaml
name: deploy
on:
  push:
    branches: [main]
jobs:
  deploy:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - name: Apply desired state
        run: kubectl apply -f k8s/
      - name: Wait for current state to match
        run: kubectl rollout status deployment/exam-api -n exams --timeout=6m
      - name: Show why it did not converge
        if: failure()
        run: |
          kubectl get pods -n exams -l app=exam-api
          kubectl describe deployment exam-api -n exams | tail -20
```

*A GitHub Actions job. Cluster credentials are set up in an earlier step, left out here. The timeout is a little longer than the 300 second progress deadline.*

On the broken release, the wait step fails with this output and the job turns red:

```plaintext
Waiting for deployment "exam-api" rollout to finish: 2 out of 4 new replicas have been updated...
error: deployment "exam-api" exceeded its progress deadline
```

---

## 8. Aadhya's Silent Release, Replayed Properly

1. **Read the gap:** `kubectl get deploy exam-api -n exams` shows 3/4 ready and 2 up to date.
2. **Find the cause:** `kubectl describe pod exam-api-7c9d5f6b4-hq5vd -n exams` shows a pull error saying tag 3.2.0 was *not found*.
3. **Fix desired state, not pods:** change the tag to `v3.2.0` in Git and let the pipeline apply it.
4. **Wait for current state:** `kubectl rollout status` reports *successfully rolled out* about 90 seconds later.
5. **Guard the future:** the pipeline now waits on rollout status, and an alert fires when `kube_deployment_status_replicas_updated` stays below `kube_deployment_spec_replicas` for 15 minutes, using kube-state-metrics.

The next Sunday's mock test ran on 3.2.0, and the early submit complaints stopped. Two weeks later a different typo failed the pipeline within six minutes, on a Tuesday afternoon, with nobody affected.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: apply succeeds when the spec is stored; pods may never start.
- Reality: a stuck rollout keeps old pods running and waits for you.
- Reality: status is the last report written, and it can be seconds or minutes old.
- Reality: kubectl diff compares files with stored spec, not with running pods.

**❌ Cons**

- Myth: if kubectl apply printed configured, the release is live.
- Myth: Kubernetes automatically rolls back a failed Deployment rollout.
- Myth: status is a live view of the cluster at the moment you run kubectl.
- Myth: no output from kubectl diff means everything is healthy.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Ending a pipeline at kubectl apply | Broken releases show green | Add kubectl rollout status with a timeout |
| Waiting only for condition Available | Passes while the new version is stuck | Use rollout status or check updatedReplicas |
| Editing status by hand to hide an alert | The controller overwrites it on its next pass | Fix the spec or the cause in the workload |
| Treating Node Unknown as dead | Panicked deletes of pods that may still run | Check the machine; Unknown means no report |
| Huge progressDeadlineSeconds | Stuck rollouts go unnoticed for hours | Keep it a few minutes above normal rollout time |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between spec and status? | spec is desired and user written; status is observed and controller written |
| Does kubectl apply mean the app is deployed? | No; it stores spec. Use rollout status to wait for current state |
| What is observedGeneration? | The generation the controller last processed; behind means not seen yet |
| What happens when a rollout cannot finish? | Progressing goes False with ProgressDeadlineExceeded; no automatic rollback |
| Why can a node show Ready after it died? | Status is a heartbeat based report that updates only after a grace period |

#### A weak answer and a strong one

> Desired state is what we want and current state is what is running, and Kubernetes makes them the same.

> Desired state lives in spec, which I write through Git and kubectl. Current state lives in status, which controllers and the kubelet report, so it can lag. I check generation against observedGeneration, then counts like updatedReplicas, then conditions like Progressing. Our pipeline once went green on a release stuck in ImagePullBackOff, so now it waits on kubectl rollout status and fails on ProgressDeadlineExceeded.

The strong answer shows where each state lives, how to read it in order, and a real failure it prevented.

---

## 11. Try This Today

About 20 minutes on a free kind cluster.

- **Create:** `kubectl create deployment web --image=nginx:1.27 --replicas=4` and wait for 4/4.
- **Shorten the deadline:** `kubectl patch deployment web -p '{"spec":{"progressDeadlineSeconds":60}}'`.
- **Break it:** `kubectl set image deployment/web nginx=nginx:9.99-missing`, then run `kubectl rollout status deployment/web` and wait about a minute for the error.
- **Read status:** compare `kubectl get deploy web -o yaml` spec and status, and find the Progressing condition.
- **Spot the trap:** run `kubectl wait --for=condition=Available deployment/web` and notice it still says condition met.
- **Recover:** `kubectl rollout undo deployment/web` and watch current state return to desired.

---

## 12. Key Takeaways

- Desired state is spec, written by you; current state is status, written by controllers and the kubelet.
- kubectl apply stores spec instantly; reaching it can take seconds, minutes or never.
- Read observedGeneration, then counts, then conditions to understand any gap.
- Available can stay True during a stuck rollout; Progressing with ProgressDeadlineExceeded is the real signal.
- Pipelines should wait with kubectl rollout status and fail when current state does not converge.
- Next up is **Scheduler Workflow**, which follows a new pod from Pending through filtering and scoring until it is bound to a node.
