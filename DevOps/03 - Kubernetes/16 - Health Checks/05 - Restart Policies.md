# Restart Policies

*Kubernetes › Health Checks*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-restart-policies

Vanya was the only DevOps engineer at a payments startup in Chennai that settled money for about 2,300 small merchants. Every night at 1:30 AM a Python script built the settlement file for the previous day and uploaded it to the partner bank over SFTP. The bank then paid the merchants by 10 AM. For months the script ran on an old VM through cron, and Vanya was asked to move it to the company's EKS cluster.

Vanya copied a Pod manifest from the API team, changed the image and the arguments, and applied it at 1:30 AM. The script ran for 3 minutes, uploaded the file and exited with code 0. Then Kubernetes started it again. And again. By 2:20 AM it had run 9 times and uploaded 9 settlement files. The bank's system flagged a duplicate batch and froze the whole day's payouts, ₹4.1 crore across 2,300 merchants, for six hours while two teams checked every file by hand.

Nothing in the script was wrong. The Pod had no `restartPolicy` line, so it used the default, `Always`, which restarts a container even after it finishes successfully. One missing line in the YAML cost a night of sleep and a very awkward call with the bank.

![Map of this topic. A black header node, Restart Policies, points to a dashed box with six parts. Three policies: Always, OnFailure and Never. Jobs done right with backoffLimit and failure rules. Exit codes 0, 1, 137 and 143. Native sidecars, helpers that keep running. CrashLoopBackOff, the growing wait. And interview questions, what they really ask.](../images/kubernetes-restart-policies/1796029479445-26143635.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Restart Policy Is

> 💡 **In one line**
> 
> restartPolicy is a Pod level field that tells the kubelet what to do when a container in that Pod exits or is killed by a probe: restart it every time (Always), restart it only after a failure (OnFailure), or leave it stopped (Never).

The kubelet on the node, not the control plane, carries out the restart. It restarts the **container** inside the same Pod, on the same node, with the same Pod IP. The Pod itself is not rescheduled. That is why the RESTARTS column counts container restarts, and why a crashing Pod stays on one node until something else deletes it.

The field sits at `spec.restartPolicy` and covers every regular container in the Pod. If you leave it out, the value is `Always`.

---

## 2. The Three Policies Side by Side

| Situation | Always | OnFailure | Never |
|---|---|---|---|
| Container exits with code 0 | Restarted | Not restarted | Not restarted |
| Container exits with a non zero code | Restarted | Restarted | Not restarted |
| Killed by a failed liveness or startup probe | Restarted | Restarted | Not restarted |
| Killed by the kernel for using too much memory | Restarted | Restarted | Not restarted |
| Pod phase when all containers stop | Stays Running while restarting | Succeeded on success | Succeeded or Failed |
| Allowed in | Pod, Deployment, StatefulSet, DaemonSet, ReplicaSet | Pod, Job, CronJob | Pod, Job, CronJob |

Workload controllers enforce this. A Deployment only accepts `Always`, because a web service that stops should come back. A Job rejects `Always`, because a batch task that finished should stay finished. Try the wrong one and the API server refuses it:

```plaintext
The Deployment "payments-api" is invalid: spec.template.spec.restartPolicy: Unsupported value: "Never": supported values: "Always"
```

![Decision flow. A container exits or a probe kills it. The kubelet reads the Pod restartPolicy, highlighted in yellow. Three branches follow: Always, restart on any exit. OnFailure, restart only if the exit code is not 0. Never, leave it terminated. All three lead to the final black node: restart after back-off, or set the Pod phase.](../images/kubernetes-restart-policies/1796029480216-791207416.png)

*The same exit leads to different outcomes depending on one field.*

---

## 3. Reading Exit Codes

Because OnFailure depends on the exit code, you need to read exit codes quickly. These four cover most real incidents.

| Exit code | Usual meaning | What to check |
|---|---|---|
| 0 | Finished successfully | With Always, an expected restart is a sign of the wrong policy |
| 1 | The application reported an error | kubectl logs --previous |
| 137 | Killed with SIGKILL (128 + 9) | Reason OOMKilled, or a probe kill after the grace period |
| 143 | Stopped with SIGTERM (128 + 15) | Deletion, rollout or probe kill ended by SIGTERM |

On the night of the incident, `kubectl describe` on Vanya's Pod told the whole story. The output below is trimmed to the container state.

```bash
kubectl describe pod settlement-report -n finance
```

```plaintext
    State:          Waiting
      Reason:       CrashLoopBackOff
    Last State:     Terminated
      Reason:       Completed
      Exit Code:    0
      Started:      Thu, 19 Nov 2026 02:12:40 +0530
      Finished:     Thu, 19 Nov 2026 02:15:46 +0530
    Ready:          False
    Restart Count:  8
```

Exit code 0, reason *Completed*, and still CrashLoopBackOff. That combination always points to `Always` on a task that is meant to finish.

---

## 4. CrashLoopBackOff and the Growing Wait

The kubelet does not restart a failing container instantly in a tight loop. It waits, and the wait doubles each time.

![Back-off timeline in two rows. Top row: after the 1st exit, wait 10 seconds. After the 2nd exit, wait 20 seconds. After the 3rd exit, wait 40 seconds. Bottom row: the wait keeps doubling, capped at 5 minutes, highlighted in yellow. Then, in black, if the container runs 10 minutes clean, the back-off resets.](../images/kubernetes-restart-policies/1796029481011-788104060.png)

*CrashLoopBackOff is not an error by itself. It is the kubelet waiting before the next restart.*

```bash
kubectl get pod settlement-report -n finance
```

```plaintext
NAME                READY   STATUS             RESTARTS       AGE
settlement-report   0/1     CrashLoopBackOff   8 (4m39s ago)   47m
```

- **The delays:** 10, 20, 40, 80, 160 seconds, then 300 seconds for every later attempt. These are the defaults in current Kubernetes releases.
- **The reset:** once a container runs for 10 minutes without exiting, the next failure starts from 10 seconds again.
- **What it protects:** the node, the registry and any database the app hammers on every start.

> **Note**
> 
> Deleting a CrashLoopBackOff Pod that belongs to a Deployment only creates a new Pod with the same problem. Fix the cause first: read `kubectl logs --previous` and the Last State in describe.

---

## 5. Jobs Done Right

Vanya rewrote the task as a CronJob. The Job controller now owns retries, so the Pod policy can be strict.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: settlement-report
  namespace: finance
spec:
  schedule: "30 1 * * *"
  timeZone: Asia/Kolkata
  concurrencyPolicy: Forbid
  jobTemplate:
    spec:
      backoffLimit: 2
      activeDeadlineSeconds: 1800
      podFailurePolicy:
        rules:
          - action: FailJob
            onExitCodes:
              containerName: report
              operator: In
              values: [3]
          - action: Ignore
            onPodConditions:
              - type: DisruptionTarget
      template:
        spec:
          restartPolicy: Never
          initContainers:
            - name: log-shipper
              image: fluent/fluent-bit:3.2
              restartPolicy: Always
          containers:
            - name: report
              image: registry.example.com/finance/settlement-report:2.4.1
              args: ["--date", "yesterday", "--upload", "sftp"]
```

- **restartPolicy: Never:** a finished Pod stays finished. A failed Pod is replaced by a new Pod, so each attempt keeps its own logs.
- **backoffLimit: 2:** at most two retries after the first failure. The default is 6, far too many for a task that talks to a bank.
- **activeDeadlineSeconds: 1800:** the whole Job fails if it runs longer than 30 minutes.
- **podFailurePolicy:** exit code 3 means the bank rejected the credentials, so retrying is pointless and the Job fails at once. Pods evicted by a node drain carry the DisruptionTarget condition and are ignored, so they do not use up a retry. This field needs `restartPolicy: Never`.
- **concurrencyPolicy: Forbid:** if last night's run is still going, tonight's run is skipped instead of running twice.

#### OnFailure or Never for a Job?

With `OnFailure`, the kubelet restarts the container inside the same Pod, which is quicker but replaces the logs of the earlier attempt. With `Never`, every retry is a fresh Pod, which is slower to start but easier to debug and works with `podFailurePolicy`. For anything with side effects, like payments or uploads, prefer `Never`.

---

## 6. Native Sidecars: Helpers That Keep Running

The `log-shipper` in that CronJob is an init container with its own `restartPolicy: Always`. This is a **native sidecar**, stable since Kubernetes 1.33. It starts before the main container, keeps running beside it, is restarted if it crashes, and is stopped automatically when the main container finishes, so the Job can complete.

Before native sidecars, a log shipper as a regular container kept the Pod alive forever after the main task ended, and Jobs never completed. The per container `restartPolicy: Always` on an init container is what marks it as a sidecar.

---

## 7. Vanya's Migration, Step by Step

1. **Classify the workload:** a task that must finish once a night is a Job, not a long running service.
2. **Pick the policy:** `Never`, because an upload to a bank has side effects.
3. **Make the script safe to retry:** check on the SFTP server whether today's file already exists before uploading.
4. **Map exit codes:** 0 for success, 3 for rejected credentials, 1 for anything else.
5. **Set limits:** backoffLimit 2, a 30 minute deadline, concurrencyPolicy Forbid.
6. **Test failure paths:** run once with a wrong password and confirm the Job fails after a single Pod.

The next morning Vanya checked the run:

```bash
kubectl get jobs -n finance
```

```plaintext
NAME                         STATUS     COMPLETIONS   DURATION   AGE
settlement-report-29917200   Complete   1/1           3m6s       9h
```

One Pod, one file, one upload. Merchants were paid by 10 AM, and the bank stopped calling.

> 💡 **What changed**
> 
> The script stayed exactly the same. Vanya told Kubernetes what kind of work it was: something that should finish once and stay finished. The restart policy and the Job settings turned that intent into behaviour.

---

## 8. Common Myths

**✅ Pros**

- Reality: Always restarts a container even after a clean exit with code 0.
- Reality: the kubelet restarts the container in place; the Pod stays on the same node.
- Reality: CrashLoopBackOff is the waiting period between restarts, not the cause.
- Reality: Never stops container restarts, but a Job can still create new Pods.

**❌ Cons**

- Myth: Always only restarts containers that crash.
- Myth: a restart moves the Pod to a healthier node.
- Myth: CrashLoopBackOff is a specific bug in your app.
- Myth: restartPolicy Never means a Job will never retry.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a batch task as a bare Pod | Default Always reruns it after success | Use a Job or CronJob |
| Leaving backoffLimit at 6 | Up to seven attempts with side effects | Set a small limit that fits the task |
| OnFailure for a task with side effects | Earlier attempt logs are hard to find | Use Never and podFailurePolicy |
| Deleting CrashLoopBackOff Pods repeatedly | The new Pod fails the same way | Read logs --previous and Last State |
| Log shipper as a regular container in a Job | The Job never completes | Use a native sidecar init container |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the restart policies? | Always, OnFailure, Never; Pod level; default Always |
| Why can't a Deployment use Never? | Controllers enforce Always for long running services; Jobs reject Always |
| What is CrashLoopBackOff? | Kubelet back-off from 10 s doubling to 5 minutes, reset after 10 minutes |
| Exit code 137 with OOMKilled? | SIGKILL from the kernel for exceeding the memory limit |
| OnFailure or Never in a Job? | Restart in place versus new Pod per attempt; Never for podFailurePolicy |

#### A weak answer and a strong one

> Always restarts the container if it crashes, OnFailure restarts on failure and Never does not restart.

> restartPolicy is a Pod level field the kubelet applies in place on the same node. Always restarts on any exit, even code 0, so it fits Deployments and is the default. Jobs need OnFailure or Never; I prefer Never for side effects because each retry is a new Pod and podFailurePolicy can fail fast on known exit codes. I once saw a bare Pod upload a bank file 9 times because of the default Always.

The strong answer catches the code 0 detail that most people miss and links the policy to the controller.

---

## 11. Try This Today

On a free kind or minikube cluster, run three Pods that differ only in policy and exit code.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: rp-always
spec:
  restartPolicy: Always
  containers:
    - name: c
      image: busybox:1.37
      command: ["sh", "-c", "sleep 5; exit 0"]
---
apiVersion: v1
kind: Pod
metadata:
  name: rp-onfailure
spec:
  restartPolicy: OnFailure
  containers:
    - name: c
      image: busybox:1.37
      command: ["sh", "-c", "sleep 5; exit 1"]
---
apiVersion: v1
kind: Pod
metadata:
  name: rp-never
spec:
  restartPolicy: Never
  containers:
    - name: c
      image: busybox:1.37
      command: ["sh", "-c", "sleep 5; exit 1"]
```

*Save as policies.yaml and run kubectl apply -f policies.yaml.*

- **Watch:** `kubectl get pods -w` for two minutes. rp-always and rp-onfailure climb in RESTARTS; rp-never stops at Error.
- **Inspect:** `kubectl describe pod rp-always` and find Exit Code 0 under Last State.
- **Change one thing:** set rp-onfailure to exit 0, recreate it, and see it end as Completed.

---

## 12. Key Takeaways

- restartPolicy is set once per Pod and defaults to Always.
- Always restarts even after exit code 0, so it belongs to long running services only.
- Jobs use OnFailure or Never; Never plus podFailurePolicy gives the clearest retries.
- CrashLoopBackOff is the kubelet waiting, from 10 seconds up to 5 minutes, before the next restart.
- Native sidecars are init containers with restartPolicy Always and let Jobs finish cleanly.
- Next up is **Horizontal Pod Autoscaler (HPA)**, which shows how Kubernetes adds and removes Pods automatically as load changes.
