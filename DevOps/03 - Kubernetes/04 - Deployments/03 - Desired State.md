# Desired State

*Kubernetes › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-desired-state

Vanya was a DevOps engineer at an insurance company in Pune. The night before a big Diwali renewal campaign, traffic to the quote API started climbing. A teammate on call did what felt sensible: `kubectl scale deployment quote-api --replicas=12`, then `kubectl set env` to raise a pricing timeout from 2 to 5 seconds. Latency settled. Everyone went to sleep happy.

At 10:30 the next morning, with about 40,000 customers on the site, the CI pipeline ran for an unrelated logging change. Its last step was `kubectl apply -f k8s/`. The manifests in Git still said 4 replicas and a 2 second timeout. Within a minute the Deployment shrank from 12 Pods to 4 and the old timeout came back. Response times jumped from 300 milliseconds to over 6 seconds, and for 35 minutes about one quote in five failed.

Nobody had broken anything. Kubernetes had done exactly what it was told. The real problem was that two different versions of the truth existed, one in the cluster and one in Git, and the pipeline declared which one won. This topic is about that truth: **desired state**.

![Map of this topic. A black header node reads Desired State and points to six parts. Spec and status, wish versus reality. Imperative versus declarative, scale or apply. The control loop, observe, compare, act. Desired state at work, Vanya's reverted fix. Where it should live, Git, diff and GitOps. And interview questions, what they really ask.](../images/kubernetes-desired-state/1796028497328-775284846.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Desired State Means

> 💡 **In one line**
> 
> Desired state is the description of what you want running, written in an object's spec and stored by the API server, which Kubernetes controllers keep comparing with reality and acting on until the two match.

You do not tell Kubernetes *start a Pod on node 2*. You tell it *I want 4 copies of quote-api version 3.8.2 with these settings*. That statement is saved, and a set of controllers take responsibility for making it true and keeping it true, even when nodes die, Pods crash or someone deletes something by mistake.

This idea is called the **declarative model**. It is the reason the ReplicaSet in the previous topic could replace a deleted Pod without anyone asking. It is also the reason Vanya's night time fix vanished: the declaration in Git said 4, so 4 it became.

---

## 2. Spec and Status: Two Halves of Every Object

Almost every Kubernetes object has two main parts. `spec` is written by you and holds the desired state. `status` is written by controllers and holds the observed state. Here is the Deployment Vanya's team keeps in Git:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: quote-api
  namespace: policy
spec:
  replicas: 4
  selector:
    matchLabels:
      app: quote-api
  template:
    metadata:
      labels:
        app: quote-api
    spec:
      containers:
        - name: quote-api
          image: registry.example.in/quote-api:3.8.2
          env:
            - name: PRICING_TIMEOUT_MS
              value: "2000"
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
```

*The spec half. Everything here is a wish that controllers will work to make true.*

Now look at the status half on a running cluster. The output below is from a kind cluster after applying that file; your timestamps and hash will differ.

```bash
kubectl get deploy quote-api -n policy -o yaml | sed -n '/^status:/,$p'
```

```plaintext
status:
  availableReplicas: 4
  conditions:
  - lastTransitionTime: "2026-11-30T04:41:12Z"
    lastUpdateTime: "2026-11-30T04:41:12Z"
    message: Deployment has minimum availability.
    reason: MinimumReplicasAvailable
    status: "True"
    type: Available
  - lastTransitionTime: "2026-11-30T04:40:55Z"
    lastUpdateTime: "2026-11-30T04:41:12Z"
    message: ReplicaSet "quote-api-6c9d7f5b8d" has successfully progressed.
    reason: NewReplicaSetAvailable
    status: "True"
    type: Progressing
  observedGeneration: 1
  readyReplicas: 4
  replicas: 4
  updatedReplicas: 4
```

- **metadata.generation:** goes up by one every time the spec changes.
- **status.observedGeneration:** the generation the controller has already acted on. If it is lower than generation, the controller has not caught up yet.
- **conditions:** short true or false signals such as Available and Progressing, each with a reason you can search for.

> **Note**
> 
> You should never edit status yourself. If status looks wrong, the fix is always in the spec, the cluster's capacity or the controller, never in the status field.

---

## 3. The Control Loop Behind It

Every controller in Kubernetes runs the same pattern, called a **reconciliation loop**. The Deployment controller, ReplicaSet controller, node controller and Job controller all live in `kube-controller-manager` and all follow it.

![The reconciliation loop from top to bottom. Desired state, the spec stored in etcd, highlighted in yellow. Observe, watch the actual objects. Compare, spec versus what exists, highlighted in yellow. Two branches leave Compare: different, create, delete or update, and same, nothing to do. Both lead to a black node, write status, then watch again.](../images/kubernetes-desired-state/1796028498168-800239917.png)

*Controllers never finish. They react to every change and also resync from time to time.*

Two properties make this loop powerful:

- **Level based, not event based:** a controller looks at the whole current state, not only at the last event. If it misses an event, the next round still sees the gap and fixes it.
- **Idempotent:** running the loop twice on a correct cluster changes nothing. That is why `kubectl apply` on unchanged files is safe.

---

## 4. Imperative Commands Versus Declarative Files

kubectl supports both styles, and Vanya's incident came from mixing them.

|  | Imperative | Declarative |
|---|---|---|
| Example | kubectl scale, kubectl set image, kubectl edit | kubectl apply -f k8s/ |
| What you describe | An action to take now | The end state you want |
| Where the truth lives | Only in the cluster | In files you can review and version |
| Repeatable | Depends on who typed what | Yes, same files give the same result |
| Good for | Learning, quick debugging, emergencies | Every change you want to keep |
| Risk | Silently undone by the next apply | A wrong file is applied everywhere |

An imperative change does update the desired state in the cluster. The problem is that it does not update the copy in Git. When the cluster and the files disagree, that gap is called **drift**, and the next `kubectl apply` resolves it in favour of the files.

---

## 5. Hands On: Drift and How Apply Resolves It

Run these on any practice cluster after creating the `policy` namespace. If you follow along, swap the image for a public one such as `nginx:1.27` and the container port for 80. The outputs are from a kind cluster.

#### Create drift on purpose

```bash
kubectl apply -f quote-api.yaml
kubectl scale deploy quote-api -n policy --replicas=12
kubectl get deploy quote-api -n policy -o jsonpath='{.metadata.generation} {.status.observedGeneration}{"\n"}'
```

```plaintext
deployment.apps/quote-api created
deployment.apps/quote-api scaled
2 2
```

The scale changed the spec, so generation went from 1 to 2, and the controller has already observed it. The cluster now wants 12. Git still says 4.

#### See the drift before you apply

```bash
kubectl diff -f quote-api.yaml > drift.txt
echo "exit code: $?"
grep -E '^[+-] ' drift.txt
```

*Save the full diff to a file, print the exit code, then show only the changed lines.*

```plaintext
exit code: 1
-  generation: 2
+  generation: 3
-  replicas: 12
+  replicas: 4
```

`kubectl diff` asks the API server what would change, without changing anything. Exit code 0 means no difference, 1 means there are differences, and anything higher means an error. A pipeline that ran this step and showed the result would have warned Vanya's team before 12 Pods became 4.

#### Let the files win

```bash
kubectl apply -f quote-api.yaml
kubectl get deploy quote-api -n policy
```

```plaintext
deployment.apps/quote-api configured
NAME        READY   UP-TO-DATE   AVAILABLE   AGE
quote-api   4/4     4            4           6m
```

---

## 6. Where Your Desired State Should Live

The cluster stores desired state in etcd, but etcd is not a good home for the *source* of truth. Nobody reviews it and nobody can see who changed what. Teams keep manifests in Git and treat the cluster as a copy.

![How desired state flows from Git to running containers, in two rows. Top row: Git repo with reviewed manifests, highlighted in yellow. Pipeline or GitOps tool runs diff, then apply. API server saves to etcd. Bottom row: controllers see the new spec, highlighted in yellow. Kubelets run containers. Status written, actual equals desired, in black.](../images/kubernetes-desired-state/1796028498855-517051763.png)

*Git holds the source of truth, etcd holds the cluster's copy, and controllers do the rest.*

- **kubectl apply:** the classic client side apply stores your last applied file in the `kubectl.kubernetes.io/last-applied-configuration` annotation and does a three way merge.
- **Server side apply:** `kubectl apply --server-side` lets the API server track which manager owns each field in `managedFields`, and reports a conflict if another manager owns a field you are changing.
- **GitOps tools:** Argo CD and Flux run inside the cluster, compare it with Git continuously and can undo manual drift automatically. Argo CD calls this self heal.

---

## 7. When Desired State Is Never Reached

Declaring something does not guarantee it happens. Controllers keep trying, and status tells you why they are stuck.

| What you see | Usual reason | Where to look |
|---|---|---|
| Pods stuck in Pending | Not enough CPU or memory on any node | kubectl describe pod, Events section |
| ImagePullBackOff | Wrong tag or missing registry credentials | kubectl describe pod |
| READY 2/4 for a long time | Readiness probe failing | kubectl logs and probe settings |
| FailedCreate on the ReplicaSet | ResourceQuota or admission policy blocks Pods | kubectl describe rs |
| Progressing False, ProgressDeadlineExceeded | No progress within 600 seconds by default | kubectl rollout status, conditions |

Even after the progress deadline, the Deployment controller does not give up. It only marks the condition so humans and pipelines notice. Desired state is a promise to keep trying, not a promise of success.

---

## 8. Vanya's Fix, Done Properly

Vanya ran the postmortem and changed how the team handled every change:

1. **Put the timeout in Git** and merge it through a pull request, so the next apply keeps it.
2. **Hand scaling to an autoscaler** with a HorizontalPodAutoscaler between 4 and 16 Pods, since traffic, not a human, should decide the count.
3. **Stop declaring replicas in the Deployment**, following the documented HPA migration steps, so apply and the HPA never fight over the same field.
4. **Add kubectl diff to the pipeline** and print the result before every apply to production.
5. **Make human access read only** in production with RBAC, with a break glass role whose use must be followed by a Git change.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: quote-api
  namespace: policy
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: quote-api
  minReplicas: 4
  maxReplicas: 16
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 65
```

*The HPA now owns the replica count. Git owns everything else.*

> **Note**
> 
> Simply deleting the replicas line from a manifest that was already applied can briefly drop the Deployment to 1 replica, because apply sees the field as removed. Follow the migration steps in the Kubernetes HPA documentation when you make this change.

During the next sale, the HPA scaled quote-api to 14 Pods on its own. Two pipeline runs went out that afternoon, the diff step showed only the intended config changes, and the replica count was untouched.

> 💡 **What changed**
> 
> The cluster was always obeying desired state. What changed is that there was now one clear owner for every field: Git for the config, the HPA for the count, and nobody typing changes that Git did not know about.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: imperative changes are real changes, but Git does not know about them.
- Reality: controllers keep retrying, and status explains why they are stuck.
- Reality: status is written by controllers and should only be read.
- Reality: a correct cluster stays unchanged however often you apply the same files.

**❌ Cons**

- Myth: kubectl scale is a temporary change that resets itself.
- Myth: once you apply a file, Kubernetes guarantees it will run.
- Myth: you can fix a wrong status by editing it.
- Myth: running kubectl apply twice will create duplicates.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Fixing production with kubectl edit | The next pipeline run reverts it | Commit the change to Git, then apply |
| Declaring replicas while an HPA runs | apply and the HPA keep resetting each other | Let the HPA own replicas |
| Applying without looking | Surprise reverts like Vanya's | Run kubectl diff first |
| Ignoring observedGeneration | You check status before the controller caught up | Wait until it equals generation |
| Mixing many tools on one field | Field ownership conflicts and flapping | Give each field one owner |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is desired state in Kubernetes? | Spec as a declaration, controllers reconcile actual state to it |
| Difference between spec and status? | You write spec, controllers write status, generation and observedGeneration |
| Imperative vs declarative? | Commands vs files, drift, why teams prefer apply from Git |
| What is drift and how do you catch it? | Cluster differs from Git, kubectl diff, GitOps self heal |
| Why can kubectl apply fight an HPA? | Both set replicas, so remove it from the manifest |

#### A weak answer and a strong one

> Desired state means Kubernetes keeps the app running the way we want.

> Desired state is what we write in an object's spec. The API server stores it in etcd, and controllers like the Deployment controller keep comparing it with what actually exists and act until they match, then report in status. Because the loop is level based, it heals missed events too. In my last team a manual kubectl scale got reverted by our pipeline, so we moved scaling to an HPA, removed replicas from Git and added kubectl diff before every apply.

The strong answer explains the mechanism, names spec and status, and ends with a real drift story the candidate fixed.

---

## 11. Try This Today

About 25 minutes on a free kind cluster or a browser playground such as Killercoda.

- **Apply:** create the `policy` namespace and apply the Deployment from section 2 with any public image, such as `nginx:1.27`.
- **Watch the generations:** print generation and observedGeneration, then change an env value with `kubectl set env` and print them again.
- **Create drift:** scale to 8 with `kubectl scale`, then run `kubectl diff -f` on your file and read the output.
- **Resolve it:** run `kubectl apply -f` and confirm the count returns to the file's value.
- **Break it:** set the image to a tag that does not exist and read the Progressing condition after a few minutes.

---

## 12. Key Takeaways

- Desired state is what you write in spec; controllers keep working until the actual state matches it.
- status is written by controllers, and observedGeneration tells you whether they have caught up.
- Imperative commands change the cluster but not Git, which creates drift that the next apply undoes.
- Keep the source of truth in Git, run kubectl diff before apply, and give every field one owner.
- Controllers never give up; conditions like ProgressDeadlineExceeded tell you why the state is not reached.
- Next up is **Rolling Updates**, which shows how a Deployment moves from one desired state to the next without taking your app down.
