# Pod Phases

*Kubernetes › Pods*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-phases

Kartik worked as a platform engineer at a logistics company in Pune that tracked about 60,000 parcels a day. The team had a small Grafana panel called *Healthy pods*, fed by a script that counted every pod in the `orders` namespace whose phase was `Running`. For months the panel showed a calm green 40 out of 40.

One Monday at 11:20 AM a config change went out with a wrong database password. Six of the forty `orders-api` pods started crashing a few seconds after every start. The panel still said 40 out of 40. Customers saw failed tracking pages for 25 minutes before someone opened a terminal and saw `CrashLoopBackOff` in red. Kartik's question afterwards was simple: how can a crashing pod be called Running? The answer lives in how Kubernetes describes a pod's life, and it is what this topic is about.

![Map of this topic. A black header node, Pod Phases, points to a dashed box with six parts. The five phases, from Pending to a final phase. Phase versus STATUS, why crash loops mislead. Conditions and states, the detail underneath. kubectl hands on, jsonpath and field selectors. Kartik's dashboard, 6 broken pods, all green. And interview questions, what they really ask.](../images/kubernetes-pod-phases/1796028100437-341045026.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pod Phase Is

> 💡 **In one line**
> 
> A pod phase is a single high level word in `status.phase` that says roughly where a pod is in its life: Pending, Running, Succeeded, Failed or Unknown.

Every pod object has a `status` section that the kubelet on its node keeps updated through the API server. Inside it, `status.phase` is deliberately coarse. It is a summary, not a health check. The Kubernetes documentation itself says the phase is not meant to be a full rollup of the pod's state or its containers.

That one sentence explains Kartik's bad Monday. A pod whose container keeps crashing and restarting is still bound to a node, and Kubernetes keeps trying to run it, so its phase stays `Running`. The trouble shows up in other fields, which you will learn to read below.

---

## 2. The Five Phases

There are exactly five values. You cannot add your own.

| Phase | What it means | Typical cause |
|---|---|---|
| Pending | The cluster accepted the pod, but one or more containers are not running yet | Waiting for a node, pulling an image, init containers still running |
| Running | The pod is bound to a node, all containers were created, and at least one is running, starting or restarting | Normal service pods, and also pods in CrashLoopBackOff |
| Succeeded | Every container exited with code 0 and none will be restarted | Finished Job pods, one off scripts with restartPolicy Never or OnFailure |
| Failed | Every container has terminated and at least one failed, and none will be restarted | A Job pod that exited non zero, an evicted pod |
| Unknown | The control plane could not get the pod's state | The node lost contact with the API server |

![State flow of pod phases from top to bottom. Pending, accepted with containers not all started, leads to Running, on a node with one container alive, shown in yellow. Pending can also go straight to Failed. Running leads to Succeeded, all exited 0 with no restart, shown in black, and to Failed, a container failed with no restart, shown in grey. A dotted arrow labelled node stops reporting goes from Running to Unknown, state cannot be obtained.](../images/kubernetes-pod-phases/1796028101182-734501217.png)

*Succeeded and Failed are terminal. A pod never comes back from them.*

Two things in this picture matter a lot. First, **Succeeded** and **Failed** are terminal. A pod in either phase is finished for good; a controller such as a Deployment or Job creates a new pod instead of reviving the old one. Second, pods in a Deployment almost never reach Succeeded or Failed through their containers, because the default `restartPolicy: Always` means the kubelet keeps restarting containers on the same pod.

---

## 3. Phase Is Not the STATUS Column

This is where most confusion starts. The `STATUS` column in `kubectl get pods` is not `status.phase`. kubectl builds that column from the most useful detail it can find: a container's waiting reason, a terminated reason, init container progress or a deletion in progress.

```bash
kubectl get pods -n orders
```

*The default view most engineers look at first.*

```plaintext
NAME                          READY   STATUS             RESTARTS        AGE
orders-api-7d9f8c6b5d-2xkqp   1/1     Running            0               3d4h
orders-api-7d9f8c6b5d-8mnvz   0/1     CrashLoopBackOff   14 (2m11s ago)  48m
orders-api-7d9f8c6b5d-q7lwt   0/1     ImagePullBackOff   0               6m
migrate-orders-28934810-x2k9d 0/1     Completed          0               2h
migrate-orders-28934750-bq4rn 0/1     Error              0               3h
```

Now print the real phase next to the container's waiting reason using custom columns. The output below is from the same namespace on a Kubernetes 1.31 cluster; your names will differ.

```bash
kubectl get pods -n orders -o custom-columns='NAME:.metadata.name,PHASE:.status.phase,REASON:.status.containerStatuses[0].state.waiting.reason'
```

```plaintext
NAME                            PHASE       REASON
orders-api-7d9f8c6b5d-2xkqp     Running     <none>
orders-api-7d9f8c6b5d-8mnvz     Running     CrashLoopBackOff
orders-api-7d9f8c6b5d-q7lwt     Pending     ImagePullBackOff
migrate-orders-28934810-x2k9d   Succeeded   <none>
migrate-orders-28934750-bq4rn   Failed      <none>
```

| What kubectl shows in STATUS | Real phase | Where the word comes from |
|---|---|---|
| ContainerCreating | Pending | Container waiting reason |
| ImagePullBackOff, ErrImagePull | Pending | Container waiting reason |
| Init:0/2 | Pending | Init container progress |
| CrashLoopBackOff | Running | Container waiting reason between restarts |
| Completed | Succeeded | Terminated reason of the container |
| Error | Failed | Terminated reason of the container |
| Evicted | Failed | status.reason set by the kubelet |
| Terminating | Usually Running | metadata.deletionTimestamp is set |

> **Note**
> 
> Terminating is not a phase. It only means someone asked to delete the pod and the grace period is running.

---

## 4. Conditions and Container States: the Detail Underneath

Because the phase is coarse, Kubernetes keeps two more detailed systems alongside it.

#### Pod conditions

Conditions are a list of True or False checkpoints, each with a `lastTransitionTime` and sometimes a `reason`.

```bash
kubectl get pod orders-api-7d9f8c6b5d-8mnvz -n orders -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'
```

```plaintext
PodReadyToStartContainers=True
Initialized=True
Ready=False
ContainersReady=False
PodScheduled=True
```

- **PodScheduled:** the scheduler has bound the pod to a node.
- **PodReadyToStartContainers:** the sandbox and network for the pod are set up. It is enabled by default in recent versions.
- **Initialized:** all init containers finished successfully.
- **ContainersReady:** every container is passing its readiness check.
- **Ready:** the pod can serve traffic and is added to Service endpoints.

#### Container states

Each container has its own state: `Waiting`, `Running` or `Terminated`. A terminated state carries the `exitCode` and a `reason` such as `OOMKilled` or `Error`. This is where the real story of a crash lives.

```bash
kubectl get pod orders-api-7d9f8c6b5d-8mnvz -n orders -o jsonpath='{.status.containerStatuses[0].lastState.terminated.exitCode} {.status.containerStatuses[0].lastState.terminated.reason}{"\n"}'
```

```plaintext
1 Error
```

![How the phase gets set, in two rows. Top row from left to right: the scheduler binds the pod to a node, then the kubelet starts containers, shown in yellow, then the container states Waiting, Running and Terminated. Second row: the API server stores the phase and conditions, shown in yellow, then kubectl and dashboards read phase and STATUS, shown in black.](../images/kubernetes-pod-phases/1796028101900-886687760.png)

*The kubelet watches containers and reports upward. Phase is a summary computed from those container states.*

> 💡 **Health lives in Ready, not in Running**
> 
> If you want to know whether a pod can take traffic, read the Ready condition. If you want to know why it cannot, read the container states. Phase only tells you which chapter of its life the pod is in.

---

## 5. Watching Phases Change With Real Pods

The cleanest way to see Succeeded and Failed is with two short pods that do not restart. This manifest creates one that exits 0 and one that exits 1.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: report-ok
  namespace: lab
spec:
  restartPolicy: Never
  containers:
    - name: task
      image: busybox:1.36
      command: ["sh", "-c", "echo building report; sleep 5; exit 0"]
---
apiVersion: v1
kind: Pod
metadata:
  name: report-bad
  namespace: lab
spec:
  restartPolicy: Never
  containers:
    - name: task
      image: busybox:1.36
      command: ["sh", "-c", "echo building report; sleep 5; exit 1"]

```

*report-pods.yaml: `restartPolicy: Never` lets each pod reach a terminal phase instead of restarting.*

```bash
kubectl create namespace lab
kubectl apply -f report-pods.yaml
kubectl get pods -n lab -w -o custom-columns=NAME:.metadata.name,PHASE:.status.phase
```

*The `-w` flag keeps watching and prints a new line each time a pod changes.*

```plaintext
NAME         PHASE
report-bad   Pending
report-ok    Pending
report-bad   Pending
report-ok    Pending
report-bad   Running
report-ok    Running
report-ok    Succeeded
report-bad   Failed
```

In a pipeline you often need to wait for a one off pod to finish. `kubectl wait` can wait on any field with a jsonpath expression.

```bash
kubectl wait -n lab --for=jsonpath='{.status.phase}'=Succeeded pod/report-ok --timeout=60s
```

```plaintext
pod/report-ok condition met
```

#### Field selectors for cleanup and counting

`status.phase` is one of the few pod fields that supports server side field selectors, which makes cleanup easy.

```bash
kubectl get pods -A --field-selector=status.phase=Failed
kubectl delete pods -n lab --field-selector=status.phase=Failed
kubectl get pods -A --no-headers -o custom-columns=PHASE:.status.phase | sort | uniq -c
```

```plaintext
NAMESPACE   NAME                            READY   STATUS   RESTARTS   AGE
orders      migrate-orders-28934750-bq4rn   0/1     Error    0          3h
lab         report-bad                      0/1     Error    0          3m
pod "report-bad" deleted
     41 Running
      3 Succeeded
```

---

## 6. The Unknown Phase and Lost Nodes

Unknown is rare, and it always points at the node rather than the app. When a kubelet stops sending heartbeats, the node controller marks the node `NotReady` after a grace period of under a minute and adds the `node.kubernetes.io/unreachable` taint. Pods on that node get a default toleration of 300 seconds for this taint, so after about five minutes they are evicted and their controllers create replacements elsewhere.

During that window, kubectl may show the old pods as `Unknown` or stuck in `Terminating`, because nobody on the node is left to confirm anything. Do not panic and do not force delete StatefulSet pods without checking that the node is really gone, because two copies of the same identity could end up writing to the same storage.

> Unknown does not mean the app is broken. It means Kubernetes has lost its eyes on that node.

---

## 7. Kartik's Dashboard, Fixed Properly

After the incident Kartik rebuilt the panel and the alerts in one afternoon. These were the steps.

1. **Stop counting phase as health:** the panel now counts pods whose `Ready` condition is True, using the kube-state-metrics series `kube_pod_status_ready{condition="true"}`.
2. **Alert on restarts:** a rule fires when `kube_pod_container_status_restarts_total` rises more than 3 times in 10 minutes for any pod.
3. **Alert on stuck Pending:** a rule fires when `kube_pod_status_phase{phase="Pending"}` is 1 for more than 10 minutes.
4. **Show the reason:** the panel lists `kube_pod_container_status_waiting_reason`, so CrashLoopBackOff and ImagePullBackOff appear by name.
5. **Clean up finished pods:** Jobs now set `ttlSecondsAfterFinished: 3600`, so Succeeded and Failed pods do not pile up.
6. **Test it:** Kartik pushed a deliberately broken image to staging and watched the alert fire within 4 minutes.

Three weeks later a bad secret broke two pods again. This time the panel turned amber, showing 38 of 40 ready with CrashLoopBackOff beside the two pod names, and the rollback finished in 6 minutes instead of 25.

---

## 8. Common Myths

**✅ Pros**

- Reality: Running only means the pod is on a node and a container is alive or restarting.
- Reality: CrashLoopBackOff, Terminating and Completed are STATUS words, not phases.
- Reality: Deployment pods rarely reach Failed; the kubelet restarts their containers instead.
- Reality: Unknown points at node communication, not at your application code.

**❌ Cons**

- Myth: a Running pod is a healthy pod.
- Myth: whatever kubectl shows in STATUS is the pod's phase.
- Myth: a crashing web pod moves to the Failed phase.
- Myth: Unknown means the container crashed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Counting Running pods as healthy | Crash looping pods look fine on dashboards | Count the Ready condition and watch restarts |
| Reading only the STATUS column in scripts | Its text changes between kubectl versions | Read status.phase and conditions with jsonpath |
| Leaving thousands of Failed and Evicted pods | kubectl output gets noisy and etcd grows | Use ttlSecondsAfterFinished and field selector cleanup |
| Force deleting Unknown StatefulSet pods at once | Two pods may write to the same volume | Confirm the node is truly gone first |
| Waiting for Running in a migration step | The job may still fail a second later | Wait for phase Succeeded with kubectl wait |

---

## 10. Interview Questions on This Topic

Pod phases come up in CKA style questions and in almost every Kubernetes troubleshooting round.

| Question | What a strong answer includes |
|---|---|
| Name the pod phases. | Pending, Running, Succeeded, Failed, Unknown, with two terminal ones |
| What phase is a CrashLoopBackOff pod in? | Running, with the container waiting reason CrashLoopBackOff and Ready False |
| Difference between phase and conditions? | Phase is a coarse summary; conditions are detailed checkpoints with timestamps |
| A pod is Pending for 20 minutes. What do you check? | kubectl describe events: scheduling, image pull, PVC binding, init containers |
| When do you see Unknown? | When the node stops reporting, usually a network or kubelet failure |

#### A weak answer and a strong one

> A pod can be Pending, Running or CrashLoopBackOff, and if it is Running then it is working fine.

> There are five phases: Pending, Running, Succeeded, Failed and Unknown. Succeeded and Failed are terminal. The phase is coarse, so a CrashLoopBackOff pod is still Running. For health I read the Ready condition and container states. At my last job our dashboard counted Running pods and missed six crash looping ones, so we switched it to the Ready condition and added a restart alert.

The strong answer names all five phases, separates phase from health and ends with a real lesson learned, which makes the interviewer want to ask more.

---

## 11. Try This Today

Use a free local cluster and about 20 minutes.

- **Create a cluster:** install kind and run `kind create cluster --name phases`, or use the free Killercoda Kubernetes playground in a browser.
- **Make each phase:** apply the two report pods above and watch them reach Succeeded and Failed.
- **Make a fake Pending:** run `kubectl run ghost --image=nginx:does-not-exist` and confirm the phase is Pending while STATUS says ImagePullBackOff.
- **Make a crash loop:** run `kubectl run crash --image=busybox:1.36 -- sh -c 'exit 1'` and confirm the phase stays Running.
- **Clean up:** delete Failed pods with a field selector, then `kind delete cluster --name phases`.

---

## 12. Key Takeaways

- A pod has one of five phases: Pending, Running, Succeeded, Failed or Unknown.
- Succeeded and Failed are terminal; controllers replace such pods rather than revive them.
- The STATUS column is not the phase. CrashLoopBackOff pods are still Running.
- Conditions such as Ready and container states hold the real health detail.
- Use jsonpath, custom columns, field selectors and kubectl wait to work with phases in scripts.
- Next up is **Pod Restart Policy**, which explains how Always, OnFailure and Never decide whether a pod keeps restarting or settles into a final phase.
