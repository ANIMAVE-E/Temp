# Pod phases

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pod-phases

Ishita was the only SRE on the platform team at a logistics company in Pune. The shipment tracking API ran on OpenShift with 6 replicas, and a small monitoring script Ishita had written months earlier checked one thing every minute: how many pods were in the `Running` phase. Six out of six meant green. The script had never fired a false alarm, which felt like a good sign.

Then came the first evening of the festive sale. At 7:40 PM the database team rotated a password, and the tracking API started crashing a few seconds after every start. The dashboard still showed 6 of 6 Running. For 35 minutes about 18,000 customers saw "Unable to fetch shipment status" while every graph Ishita owned stayed green. Support finally called. When Ishita ran `oc get pods`, four pods said `CrashLoopBackOff`, and yet their phase was still Running. The script had been asking the wrong question all along.

This lesson is about that question. What a pod phase really means, how it differs from the STATUS column and the container state, and which signal you should trust when a service is down.

![Map of this topic. A black header node reads Pod phases and points to a dashed box with six parts. Yellow: the five phases, Pending to Succeeded, and conditions, the real Ready signal. White: phase versus STATUS, what oc get pods shows, and restartPolicy, which decides Succeeded or Failed. White: container states, Waiting, Running and Terminated. Grey: interview questions, what they really ask.](../images/openshift-pod-phases/1796026552833-178531980.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pod Phase Actually Is

> 💡 **In one line**
> 
> A pod phase is a single high level word in `status.phase` that says where a pod is in its life: Pending, Running, Succeeded, Failed or Unknown. It is a summary, not a health check.

Every pod in OpenShift is a Kubernetes pod, so it carries a `status` section that the kubelet on the node keeps updating. Inside it you find three different kinds of information that beginners often mix up:

- **Phase:** one word for the whole pod, in `status.phase`.
- **Conditions:** a list of true or false checks such as `PodScheduled` and `Ready`, in `status.conditions`.
- **Container states:** for each container, whether it is Waiting, Running or Terminated, with a reason and an exit code, in `status.containerStatuses`.

The phase is deliberately simple. Kubernetes documentation itself says the phase is not meant to be a full state machine. Ishita's script trusted the simplest field and missed everything the other two were shouting.

---

## 2. The Five Phases

There are exactly five values. Anything else you see in the STATUS column, like `CrashLoopBackOff` or `Terminating`, is not a phase.

| Phase | What it means | Typical cause in OpenShift |
|---|---|---|
| Pending | Accepted by the cluster, but one or more containers are not yet set up and running | Waiting for scheduling, pulling the image, mounting a PVC |
| Running | Bound to a node, all containers created, at least one running or restarting | Normal app pods, and also pods that crash and restart |
| Succeeded | All containers exited with code 0 and will not restart | Finished Job pods, finished S2I build pods |
| Failed | All containers stopped and at least one failed, with no restart coming | Job pod with a non zero exit, evicted pods |
| Unknown | The control plane could not get the pod's state | The node lost contact with the API server |

On OpenShift you see Succeeded pods all the time. Every successful Source to Image build leaves a pod like `tracking-api-7-build` that shows `Completed`, which is how the STATUS column displays the Succeeded phase.

---

## 3. How a Pod Moves Between Phases

![Phase flow from top to bottom. A black node, pod created and accepted by the API server, leads to Pending, which covers scheduling, image pulls and volumes. Pending leads to Running, highlighted yellow, meaning bound to a node with a container started. Running leads to Succeeded, a black node meaning all containers exited 0, and to Failed, meaning a container failed with no restart. A dotted arrow from Running leads to Unknown in grey, meaning the node stopped reporting.](../images/openshift-pod-phases/1796026553714-699492737.png)

*A pod moves forward only. It never goes from Failed back to Running; a controller creates a new pod instead.*

A pod starts in **Pending** the moment the API server accepts it. It stays there while the scheduler picks a node, while the kubelet pulls the image, and while volumes are attached. Image download time counts as Pending, so a 2 GB image on a slow registry can keep a pod Pending for minutes.

Once the pod is bound to a node and a container has started, the phase becomes **Running**. From there it ends in **Succeeded** or **Failed**, or it stays Running forever, which is what you want for a web service. **Unknown** appears when the node stops reporting, for example after a network split or a crashed worker.

> **Note**
> 
> Pods do not heal themselves into a new phase. When a Deployment's pod fails, the ReplicaSet creates a brand new pod with a new name. That is why pod names change after a node failure.

---

## 4. Phase, STATUS Column and Container State

Here is what Ishita saw during the outage. The output below is from an OpenShift 4 cluster; names, ages and counts will differ on yours.

```bash
oc get pods -n orders -l app=tracking-api
```

*The STATUS column is built by the client from several fields, not copied from the phase.*

```plaintext
NAME                            READY   STATUS             RESTARTS        AGE
tracking-api-6b7f9c8d4-2xkqp    0/1     CrashLoopBackOff   9 (2m11s ago)   26m
tracking-api-6b7f9c8d4-7hm4t    0/1     CrashLoopBackOff   9 (1m48s ago)   26m
tracking-api-6b7f9c8d4-c9wzl    1/1     Running            0               3d
tracking-api-6b7f9c8d4-fq2nd    0/1     CrashLoopBackOff   8 (3m02s ago)   26m
tracking-api-6b7f9c8d4-lp8rv    0/1     CrashLoopBackOff   9 (2m30s ago)   26m
tracking-api-6b7f9c8d4-x5jtb    1/1     Running            0               3d
```

Now ask the pod directly for its phase and the state of its container:

```bash
oc get pod tracking-api-6b7f9c8d4-2xkqp -n orders \
  -o jsonpath='{.status.phase}{"\n"}{.status.containerStatuses[0].state}{"\n"}'
```

```plaintext
Running
{"waiting":{"message":"back-off 5m0s restarting failed container=tracking-api pod=tracking-api-6b7f9c8d4-2xkqp_orders(5f1c2e7a-3d4b-4c1e-9a8f-0b6d2e9c7a11)","reason":"CrashLoopBackOff"}}
```

The phase is Running because the restart policy is `Always` and the kubelet keeps restarting the container. The container state is `waiting` with reason `CrashLoopBackOff`, which means the kubelet is waiting out an exponential back off, up to 5 minutes, before the next restart.

| Container state | Common reasons you will see | What to run next |
|---|---|---|
| Waiting | ContainerCreating, ErrImagePull, ImagePullBackOff, CrashLoopBackOff, CreateContainerConfigError | oc describe pod, then events |
| Running | None, it just has a startedAt time | Check readiness and logs |
| Terminated | Completed, Error, OOMKilled, ContainerCannotRun | Read exitCode and oc logs --previous |

`Terminating` is another STATUS value that is not a phase. It appears when a pod has a `deletionTimestamp` and is still inside its grace period, which defaults to 30 seconds.

---

## 5. Conditions: The Signal That Means Ready

Conditions are the detailed checks behind the phase. The one that matters for traffic is `Ready`. Only Ready pods are added to the endpoints of a Service, so only Ready pods receive requests through an OpenShift Route.

```bash
oc get pod tracking-api-6b7f9c8d4-2xkqp -n orders \
  -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'
```

```plaintext
PodReadyToStartContainers=True
Initialized=True
Ready=False
ContainersReady=False
PodScheduled=True
```

- **PodScheduled:** the scheduler found a node. False with reason Unschedulable means no node fits.
- **PodReadyToStartContainers:** the sandbox and network are set up on the node.
- **Initialized:** every init container finished successfully.
- **ContainersReady:** every container is running and passing its readiness probe.
- **Ready:** the pod can serve traffic and belongs in Service endpoints.

A pod can be Running and not Ready for its whole life. A readiness probe that fails, or a container that keeps crashing, both leave Ready as False while the phase stays Running.

---

## 6. restartPolicy Decides How a Pod Ends

The pod field `restartPolicy` has three values: `Always` (the default, used by Deployments), `OnFailure` and `Never`. With `Always`, a pod normally never reaches Succeeded or Failed, because the kubelet keeps restarting its containers. Jobs must use one of the other two.

Ishita's team also ran a nightly report as a Job. This is the manifest, validated with kubeconform:

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: nightly-report
  namespace: orders
spec:
  backoffLimit: 2
  activeDeadlineSeconds: 900
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: report
          image: image-registry.openshift-image-registry.svc:5000/orders/report:1.4
          command: ["python3", "/app/report.py"]
          resources:
            requests:
              cpu: 200m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*With Never, each failed run leaves a Failed pod and the Job creates a new one, up to backoffLimit retries.*

- **restartPolicy: Never:** a non zero exit ends the pod in Failed, which keeps its logs around for debugging.
- **restartPolicy: OnFailure:** the kubelet restarts the container in the same pod, so the pod stays Running between attempts.
- **backoffLimit: 2:** after 2 retries the Job itself is marked failed. The default is 6.
- **activeDeadlineSeconds: 900:** the whole Job is stopped after 15 minutes no matter how many retries remain.

```bash
oc get pods -n orders -l job-name=nightly-report
```

```plaintext
NAME                   READY   STATUS      RESTARTS   AGE
nightly-report-8kqvx   0/1     Error       0          41m
nightly-report-jh2tw   0/1     OOMKilled   0          39m
nightly-report-zr6mp   0/1     Completed   0          36m
```

All three pods are terminated. The first two are in phase Failed and the STATUS column shows the container's reason, `Error` for a normal non zero exit and `OOMKilled` for exit code 137 after hitting the 512Mi limit. The third run passed, so its phase is Succeeded and it shows `Completed`.

---

## 7. Ishita's Outage, Replayed Properly

After the sale, Ishita rebuilt the check around Ready instead of phase. The same incident now gets caught in about one minute.

![Troubleshooting flow. A black node, pod not serving traffic, branches into three. Phase Pending leads to oc describe pod, checking scheduling and pull events. Phase Running, highlighted yellow, leads to container state and logs with the previous flag, also yellow. Phase Failed leads to exit code and reason, such as OOMKilled, Error or Evicted.](../images/openshift-pod-phases/1796026554543-837461624.png)

*Use the phase only to decide where to look first. The answer lives in events, container state and logs.*

1. **See which pods are not Ready:** run the check script below against the namespace.
2. **Read the phase:** four pods are Running, so this is not a scheduling or image problem.
3. **Read the container state:** waiting with reason CrashLoopBackOff, restarted 9 times.
4. **Read the last crash:** `oc logs tracking-api-6b7f9c8d4-2xkqp -n orders --previous` shows *password authentication failed for user tracker*.
5. **Fix the cause:** update the Secret with the new password and run `oc rollout restart deployment/tracking-api -n orders`.
6. **Verify:** `oc wait --for=condition=Ready pod -l app=tracking-api -n orders --timeout=120s` returns condition met for every pod.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="${1:-orders}"
oc get pods -n "$ns" -o jsonpath='{range .items[*]}{.metadata.name}{" "}{.status.phase}{" "}{.status.conditions[?(@.type=="Ready")].status}{"\n"}{end}' |
  while read -r name phase ready; do
    if [[ "$phase" == "Succeeded" ]]; then
      continue
    fi
    if [[ "$ready" != "True" ]]; then
      echo "NOT READY: $name phase=$phase ready=${ready:-none}"
    fi
  done
```

*check-ready.sh, passed through shellcheck. Finished Job and build pods are skipped because Succeeded is a healthy end.*

```plaintext
NOT READY: tracking-api-6b7f9c8d4-2xkqp phase=Running ready=False
NOT READY: tracking-api-6b7f9c8d4-7hm4t phase=Running ready=False
NOT READY: tracking-api-6b7f9c8d4-fq2nd phase=Running ready=False
NOT READY: tracking-api-6b7f9c8d4-lp8rv phase=Running ready=False
NOT READY: nightly-report-8kqvx phase=Failed ready=False
```

> 💡 **What changed**
> 
> The cluster, the app and the outage were the same. Ishita stopped asking "is the pod Running?" and started asking "is the pod Ready?", and used the phase only as a pointer to where the real answer lives.

Two more commands help with cleanup. Finished pods pile up over weeks, and field selectors work on the phase:

```bash
oc get pods -n orders --field-selector=status.phase=Failed
oc delete pods -n orders --field-selector=status.phase=Succeeded
```

---

## 8. Common Myths

**✅ Pros**

- Reality: Running only means a container started on a node; it says nothing about serving traffic.
- Reality: CrashLoopBackOff, Terminating and Completed are display values, not phases.
- Reality: a crash looping pod with restartPolicy Always stays in the Running phase.
- Reality: a failed pod is never revived; its controller creates a new pod.

**❌ Cons**

- Myth: if every pod is Running, the app is healthy.
- Myth: the STATUS column in oc get pods is the phase.
- Myth: a crashing pod moves to the Failed phase.
- Myth: a Failed pod goes back to Running once you fix the bug.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Alerting on phase Running | Crash looping pods look healthy | Alert on the Ready condition and restart counts |
| Reading logs without --previous | You see the new, empty container's logs | Use oc logs --previous after a restart |
| Using restartPolicy Always in a Job | The API server rejects the Job | Use Never or OnFailure for Jobs |
| Deleting Pending pods again and again | The new pod gets stuck for the same reason | Read events in oc describe pod first |
| Ignoring Completed and Failed pods | Hundreds of old pods clutter the namespace | Set ttlSecondsAfterFinished on Jobs or clean up by phase |

---

## 10. Interview Questions on This Topic

Pod phases come up in almost every OpenShift and Kubernetes interview, often as a follow up to a troubleshooting question.

| Question | What a strong answer includes |
|---|---|
| Name the pod phases. | Pending, Running, Succeeded, Failed, Unknown, and that they are a summary |
| Why is a CrashLoopBackOff pod still Running? | restartPolicy Always, container state Waiting, kubelet back off up to 5 minutes |
| Phase versus condition? | Phase is one word; conditions are checks like PodScheduled and Ready |
| What makes a pod Failed? | All containers stopped, one failed, and no restart is coming |
| A pod is stuck Pending. What do you check? | Events for Unschedulable, quota, image pulls, PVC binding |

#### A weak answer and a strong one

> A pod has phases like Running and CrashLoopBackOff. If it is Running, it is working.

> A pod has five phases: Pending, Running, Succeeded, Failed and Unknown. CrashLoopBackOff is a container waiting reason, not a phase, and with restartPolicy Always that pod stays Running. For health I look at the Ready condition, because only Ready pods get Service endpoints. On one outage our check counted Running pods and missed four crash looping replicas, so we switched it to Ready.

The strong answer separates phase, condition and container state, and ends with a real lesson learned. Interviewers remember that.

---

## 11. Try This Today

The free Developer Sandbox for Red Hat OpenShift gives you a project to play in. A local cluster with OpenShift Local or kind works too; swap `oc` for `kubectl`.

- **Succeeded:** `oc run ok --image=registry.access.redhat.com/ubi9/ubi-minimal --restart=Never -- true`, then read its phase.
- **Failed:** `oc run bad --image=registry.access.redhat.com/ubi9/ubi-minimal --restart=Never -- false` and compare the STATUS column with the phase.
- **Crash loop:** `oc run loop --image=registry.access.redhat.com/ubi9/ubi-minimal -- false`; watch with `oc get pod loop -w` and see the phase stay Running.
- **Pending:** create a pod requesting `cpu: 64` and read the PodScheduled condition.
- **Then:** run the condition jsonpath command from section 5 on each pod and clean up with `oc delete pod ok bad loop`.

---

## 12. Key Takeaways

- A pod has exactly five phases: Pending, Running, Succeeded, Failed and Unknown.
- The STATUS column mixes phase, container reasons and deletion; CrashLoopBackOff and Terminating are not phases.
- Running does not mean healthy. The Ready condition decides whether a pod gets traffic.
- restartPolicy decides whether a stopped container ends the pod or gets restarted.
- Use the phase to choose where to look, then read events, container state and logs with --previous.
- Next up is **Init containers**, which run setup steps to completion before the main containers start and explain the Init: values you see in the STATUS column.
