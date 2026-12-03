# Restart policies

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-restart-policies

Anaya was an SRE at a lending fintech in Gurugram. Every night at 9 PM a Job on Red Hat OpenShift sent EMI reminder SMS messages to about 2.1 lakh borrowers. The Job had been copied from an old template two years earlier with `restartPolicy: OnFailure` and `backoffLimit: 6`, and nobody had looked at those two lines since.

One Tuesday the SMS gateway started returning errors after about 60% of the messages had gone out. The script exited with code 1. The kubelet restarted the container in place, and the script started again from the first borrower. It failed again at the same point, restarted again, and finally finished on the fourth run. About 3.78 lakh duplicate messages went out at ₹0.18 each, close to ₹68,000, and the support team took 900 calls the next morning from borrowers who thought they owed four EMIs. Anaya's postmortem started with one question: what exactly does a restart policy do?

![Map of this topic. A black header node reads Restart policies and points to six parts in a dashed box. Three values, Always, OnFailure and Never. Who restarts what, the kubelet, in place. Back off and crash loops, 10 seconds to 5 minutes. Workloads and Jobs, which value is allowed. Anaya's SMS fix, no more duplicates. Interview questions, what they really ask.](../images/openshift-restart-policies/1796026727380-588574433.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Restart Policy Is

> 💡 **In one line**
> 
> A restart policy is the `spec.restartPolicy` field of a pod that tells the kubelet on the node what to do when a container in that pod exits: always start it again, start it again only if it failed, or never start it again.

The field lives at the **pod level**, not on each container, and it applies to every regular container in the pod. If you leave it out, the value is `Always`. You will usually not set it on a bare pod. You set it inside the pod template of a Deployment, a Job or a CronJob, and that template decides it for every pod the controller creates.

Two words matter in the definition. **Kubelet**: the restart is done by the node agent, not by the scheduler or a controller. **Container**: the restart policy restarts containers inside an existing pod. It never creates a new pod and never moves anything to another node.

---

## 2. The Three Values

| Policy | Container exits with 0 | Container exits with non zero | Typical home |
|---|---|---|---|
| Always | Restarted | Restarted | Deployments, StatefulSets, DaemonSets, long running pods |
| OnFailure | Not restarted, counts as success | Restarted in the same pod | Jobs that are safe to rerun in place |
| Never | Not restarted, pod Succeeded | Not restarted, pod Failed | Jobs, one off debug pods, tests |

Exit code 0 means the program said it finished cleanly. Anything else counts as a failure: 1 for a normal error, 137 when the container was killed with SIGKILL, often by the out of memory killer, and 143 when it was stopped with SIGTERM.

![Decision diagram for a container exit. A black node at the top reads A container exits, the kubelet reads the exit code. It splits into two white nodes: Exit code 0, finished cleanly, and Exit code not 0, crashed or was killed. Exit code 0 leads to a yellow node: Always restarts it, OnFailure and Never stop. Exit code not 0 leads to a yellow node: Always and OnFailure restart, Never stops and the pod is Failed. Both yellow nodes lead to a black node at the bottom: every restart waits, exponential back off.](../images/openshift-restart-policies/1796026728150-260046953.png)

*The exit code and the policy together decide whether the kubelet starts the container again.*

> **Note**
> 
> With `Always`, even a clean exit is restarted. A bare pod running a script that finishes with exit 0 shows *Completed*, then gets restarted, and soon shows *CrashLoopBackOff* although nothing crashed. That is why a run once task belongs in a Job.

---

## 3. Who Restarts What

- **Same pod, same node:** the kubelet starts a fresh container in the existing pod. The pod name, pod IP and node stay the same.
- **Volumes survive:** an emptyDir or a mounted PVC keeps its data across the restart. Files written to the container's own writable layer are lost.
- **Every container:** the policy applies to all regular containers. In a two container pod, only the container that exited is restarted.
- **Liveness probes:** when a liveness probe fails, the kubelet kills the container and then follows the restart policy. With `Never`, the container stays dead.
- **Init containers:** with `Never`, a failed init container fails the whole pod. With the other two values, the kubelet retries it until it succeeds.
- **Not the node:** if a node dies, the restart policy does nothing. A controller such as a ReplicaSet notices the missing pod and creates a new one elsewhere.

---

## 4. Back Off and CrashLoopBackOff

The kubelet does not restart a failing container instantly in a tight loop. It waits, and the wait doubles after each crash: 10 seconds, 20, 40, and so on, capped at five minutes. If the container then runs for ten minutes without a problem, the timer resets.

![Timeline of restart back off in two rows. Top row from left to right: Crash 1, wait 10 seconds. Crash 2, wait 20 seconds. Crash 3, wait 40 seconds. It continues to the second row: doubles, 80 seconds then 160 seconds, in yellow. A 5 minute cap, shown as CrashLoopBackOff, in yellow. Finally a black node: 10 healthy minutes, the timer resets.](../images/openshift-restart-policies/1796026728907-454940393.png)

*Each crash makes the next wait longer, up to five minutes. CrashLoopBackOff is the name for that waiting.*

**CrashLoopBackOff** is not a pod phase and not an error by itself. It is the reason shown while the container waits for its next restart. The real error is in the previous run's logs. Here is a pod from the test YAML used in section 11, on an OpenShift 4.18 cluster; your names and times will differ.

```bash
oc get pod crashy
oc describe pod crashy | sed -n '/State:/,/Restart Count/p'
```

```plaintext
NAME     READY   STATUS             RESTARTS      AGE
crashy   0/1     CrashLoopBackOff   4 (101s ago)  4m31s
    State:          Waiting
      Reason:       CrashLoopBackOff
    Last State:     Terminated
      Reason:       Error
      Exit Code:    1
      Started:      Mon, 30 Nov 2026 10:14:02 +0530
      Finished:     Mon, 30 Nov 2026 10:14:07 +0530
    Ready:          False
    Restart Count:  4
```

`Last State` is where the truth lives: the exit code and how long the container ran. A run of five seconds every time points to a startup problem. An exit code of 137 with reason *OOMKilled* points to the memory limit.

```bash
oc logs crashy --previous
oc get pod crashy -o jsonpath='{.spec.restartPolicy}{"\n"}'
```

```plaintext
starting
Always
```

`--previous`, or `-p`, prints the logs of the container instance that just died. Without it you often see the logs of the new instance, which may be empty because it is still waiting.

---

## 5. Which Values Each Workload Allows

| Workload | Allowed restartPolicy | Why |
|---|---|---|
| Deployment, ReplicaSet | Always only | The app must keep running; replicas are kept by the controller |
| StatefulSet, DaemonSet | Always only | Same reason, long running pods |
| DeploymentConfig (deprecated) | Always only | Older OpenShift object for long running apps |
| Job, CronJob | OnFailure or Never | A Job must be able to finish |
| Bare pod | Any of the three | Nothing else manages it, so choose carefully |

The API server enforces this. If you try to set `OnFailure` in a Deployment, `oc apply` refuses it straight away.

```plaintext
The Deployment "payments-api" is invalid: spec.template.spec.restartPolicy: Unsupported value: "OnFailure": supported values: "Always"
```

---

## 6. Jobs: OnFailure Versus Never

For a Job the choice is real, and it changes how retries happen.

- **OnFailure:** the kubelet restarts the failed container inside the same pod. Fewer pods appear, but only the last failed run's logs are easy to get with `--previous`.
- **Never:** the pod stays Failed and the Job controller creates a brand new pod for each retry. Every failed pod keeps its logs until the Job is cleaned up.
- **backoffLimit:** how many retries the Job allows before it is marked Failed. The default is 6, and with OnFailure the container restarts count toward it.
- **podFailurePolicy:** rules that act on exit codes or pod conditions, such as failing the Job at once on a known fatal code. It needs `restartPolicy: Never`.

This is the Job Anaya ended up with. It allows two retries, stops for good on exit code 42, and does not count pods evicted by node drains against the limit.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: emi-reminder-20261130
  namespace: collections
spec:
  backoffLimit: 2
  activeDeadlineSeconds: 5400
  podFailurePolicy:
    rules:
      - action: FailJob
        onExitCodes:
          containerName: sender
          operator: In
          values: [42]
      - action: Ignore
        onPodConditions:
          - type: DisruptionTarget
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: sender
          image: image-registry.openshift-image-registry.svc:5000/collections/emi-reminder:3.4.0
          args: ["--batch-date=2026-11-30", "--resume-from-checkpoint"]
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*Never plus a pod failure policy: retries create new pods, and exit code 42 stops the Job without retrying.*

On a night when the gateway flickers once, the pods look like this. The failed pod is kept, so its logs are still there in the morning.

```bash
oc get pods -n collections -l job-name=emi-reminder-20261130
```

```plaintext
NAME                          READY   STATUS      RESTARTS   AGE
emi-reminder-20261130-7xk2p   0/1     Error       0          41m
emi-reminder-20261130-q9d4m   0/1     Completed   0          38m
```

---

## 7. Anaya's Duplicate SMS Problem, Fixed Properly

The restart policy did exactly what it was told. The problem was that a rerun from the top was not safe. Anaya's team fixed both sides.

1. **Read the evidence:** `oc describe` on the Job's pod showed Restart Count 3 and exit code 1 each time, all in one pod.
2. **Make reruns safe:** the script now writes a checkpoint row after every 1,000 borrowers and skips anyone already marked sent.
3. **Switch to Never:** each retry is a new pod, so every failed run keeps its own logs for the postmortem.
4. **Cap the retries:** `backoffLimit: 2` instead of 6, and `activeDeadlineSeconds: 5400` so the Job cannot run past 10:30 PM.
5. **Fail fast on fatal errors:** the script exits 42 when the gateway rejects its credentials, and the pod failure policy ends the Job at once.
6. **Alert on failure:** a Job failed alert pages the on call engineer instead of letting retries hide the problem.

> 💡 **The real lesson**
> 
> A restart policy decides when a program runs again. It cannot decide whether running again is safe. Any container that may be restarted must be written so a second run does no harm.

Two weeks later the gateway failed again at 9:40 PM. One pod failed, the retry resumed from borrower 1,31,001, and not a single duplicate SMS went out.

---

## 8. Common Myths

**✅ Pros**

- Reality: the restart policy restarts containers in place; it never moves a pod to a healthy node.
- Reality: CrashLoopBackOff is just the waiting state; the cause is in the previous logs and exit code.
- Reality: restartPolicy is set once for the pod and applies to all its regular containers.
- Reality: Always restarts a container even after a clean exit 0.

**❌ Cons**

- Myth: if a node dies, restartPolicy Always brings the pod back on another node.
- Myth: CrashLoopBackOff is a special error you fix by deleting the pod.
- Myth: each container in a pod can choose its own restart policy.
- Myth: Always only restarts containers that crashed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a batch script as a bare pod with Always | It finishes, restarts and ends in CrashLoopBackOff | Run it as a Job with OnFailure or Never |
| Using OnFailure for a non idempotent Job | Each restart redoes work, such as sending SMS again | Make the work resumable, or use Never with a low backoffLimit |
| Reading oc logs without --previous | You see the new, empty container and miss the error | Use oc logs --previous on a restarting pod |
| Deleting a crash looping pod to fix it | The controller makes an identical pod that crashes too | Read the exit code and previous logs first |
| Leaving backoffLimit at 6 for costly jobs | A broken run repeats many times and costs money | Set backoffLimit and activeDeadlineSeconds on purpose |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the restart policies? | Always, OnFailure, Never, set at pod level, default Always |
| Who performs the restart? | The kubelet, in the same pod on the same node, with exponential back off |
| What is CrashLoopBackOff? | A waiting reason during back off, capped at five minutes; check Last State and --previous logs |
| Why can't a Deployment use OnFailure? | API validation allows only Always, because the app must keep running |
| OnFailure or Never for a Job? | In place restarts versus new pods, log retention, podFailurePolicy needs Never |

#### A weak answer and a strong one

> Restart policy decides whether the pod restarts. Always is for apps and Never is for jobs.

> restartPolicy is a pod level field the kubelet uses when a container exits. Always restarts on any exit, OnFailure only on non zero exit codes, and Never not at all. Restarts happen in the same pod with back off from 10 seconds up to five minutes. Deployments only allow Always, Jobs allow OnFailure or Never. For a Job that is not idempotent I use Never with a small backoffLimit and a podFailurePolicy, because a blind in place rerun once sent thousands of duplicate SMS in a setup I worked on.

The strong answer is precise about containers versus pods, mentions back off, knows the API rules and ties the choice to a real consequence.

---

## 11. Try This Today

About 15 minutes on the free Developer Sandbox for Red Hat OpenShift, on OpenShift Local, or on kind with `kubectl`.

- **Crash it:** create a pod named `crashy` with `restartPolicy: Always` running `sh -c 'echo starting; sleep 5; exit 1'` on the `ubi9/ubi-minimal` image.
- **Watch:** run `oc get pod crashy -w` and note how the gap between restarts grows.
- **Investigate:** run `oc describe pod crashy` and `oc logs crashy --previous`, and find the exit code.
- **Compare:** delete it, change the policy to `Never`, recreate it and see it stop in the Error state with no restarts. Then try `exit 0` with `OnFailure` and see Completed.

---

## 12. Key Takeaways

- restartPolicy is a pod level field with three values, Always, OnFailure and Never, and Always is the default.
- The kubelet restarts containers in place, in the same pod on the same node, with back off up to five minutes.
- CrashLoopBackOff is a waiting state; the real cause is in Last State and `oc logs --previous`.
- Deployments, StatefulSets and DaemonSets allow only Always; Jobs and CronJobs allow OnFailure or Never.
- A restart is only safe if the work is safe to repeat, so make Jobs resumable and cap their retries.
- Next up is **Pod scheduling**, which explains how OpenShift picks a node for each pod and how you can steer that choice.
