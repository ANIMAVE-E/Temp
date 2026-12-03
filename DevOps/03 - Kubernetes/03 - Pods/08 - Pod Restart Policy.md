# Pod Restart Policy

*Kubernetes › Pods*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-restart-policy

Charvi was the only DevOps engineer at an edtech company in Hyderabad with about 18,000 paying students. Every month a script sent fee reminder emails. When the team moved from a cron job on an old VM to Kubernetes, a developer wrapped the script in a plain Pod manifest and scheduled it with a small CI trigger. It worked on the first test run in staging, which only had 40 test accounts.

On the first of the month at 9 AM, the production run finished sending all 18,000 emails in 11 minutes and exited cleanly with code 0. Then Kubernetes started it again. And again. By the time Charvi saw the support tickets and deleted the pod, every student had received the same reminder three times, the email provider bill showed 54,000 sends, and a parent had posted an angry screenshot on LinkedIn. Nothing in the script was broken. One missing line in the Pod spec, `restartPolicy`, had quietly defaulted to `Always`.

![Map of this topic. A black header node, Pod Restart Policy, points to a dashed box with six parts. Three policies, Always, OnFailure and Never. The decision, exit code meets policy. Crash backoff, 10 seconds up to 5 minutes. Controllers and Jobs, who allows what. Charvi's triple email, 54,000 emails instead of 18,000. And interview questions, what they really ask.](../images/kubernetes-pod-restart-policy/1796028254436-675190222.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Restart Policy Is

> 💡 **In one line**
> 
> `spec.restartPolicy` is a pod level setting that tells the kubelet whether to restart containers in that pod after they exit: `Always`, `OnFailure` or `Never`, with `Always` as the default.

The restart policy belongs to the pod, and the **kubelet** on the node enforces it. When a container process exits, the kubelet looks at the exit code and the policy and decides whether to start the container again inside the same pod.

Keep one distinction clear from the start. A restart policy restarts *containers* in an existing pod. It never creates a new pod. Creating replacement pods is the job of controllers such as Deployments and Jobs, which you will meet again below.

---

## 2. The Three Policies Side by Side

| Policy | Exit code 0 | Non zero exit or crash | Typical use |
|---|---|---|---|
| Always (default) | Restart | Restart | Web servers, APIs, workers that must keep running |
| OnFailure | Do not restart, pod can reach Succeeded | Restart in the same pod | Batch jobs that should retry on errors |
| Never | Do not restart, pod Succeeded | Do not restart, pod Failed | One shot debug pods, Jobs that retry with fresh pods |

Notice the first row. `Always` restarts a container even when it exits successfully. For a web server that makes perfect sense, because a server exiting at all is unusual. For a script that is supposed to finish, it is exactly the trap Charvi fell into.

![Decision flow when a container exits. A black node, a container exits and the kubelet reads the exit code, splits into two white nodes. Exit code 0, restart only if Always. Non zero exit, restart if Always or OnFailure. Both lead to the yellow node, kubelet restarts it in the same pod on the same node with backoff. Exit code 0 can also lead to Pod Succeeded when the policy is OnFailure or Never. Non zero exit can also lead to the grey node, Pod Failed, when the policy is Never and there is no restart.](../images/kubernetes-pod-restart-policy/1796028255369-118786467.png)

*The kubelet combines the exit code with the policy. That pair decides restart or final phase.*

---

## 3. Checking and Setting the Policy

You can read the policy of any pod with jsonpath. These outputs come from a Kubernetes 1.31 cluster; names will differ on yours.

```bash
kubectl get pod fee-reminder -n notify -o jsonpath='{.spec.restartPolicy}{"\n"}'
kubectl get pods -n notify -o custom-columns=NAME:.metadata.name,POLICY:.spec.restartPolicy,RESTARTS:.status.containerStatuses[0].restartCount
```

```plaintext
Always
NAME                         POLICY      RESTARTS
fee-reminder                 Always      2
notify-api-6c8b9d7f4-hx2mp   Always      0
fee-reminder-retry-qp8sl     OnFailure   1
```

For a quick one shot pod from the command line, `kubectl run` takes a `--restart` flag.

```bash
kubectl run dns-test -n lab --image=busybox:1.36 --restart=Never -- nslookup kubernetes.default
kubectl logs dns-test -n lab
```

In YAML the field sits directly under `spec`, next to `containers`. This debug pod exits with code 3 on purpose, so you can study the final state instead of watching it restart.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: debug-once
  namespace: lab
spec:
  restartPolicy: Never
  containers:
    - name: check
      image: busybox:1.36
      command: ["sh", "-c", "echo checking db; nslookup postgres.lab.svc.cluster.local; exit 3"]

```

*debug-once.yaml: with `Never` the pod stays in Failed and keeps its logs and exit code for you to read.*

```bash
kubectl apply -f debug-once.yaml
kubectl get pod debug-once -n lab -o jsonpath='{.status.phase} {.status.containerStatuses[0].state.terminated.exitCode}{"\n"}'
```

```plaintext
pod/debug-once created
Failed 3
```

> **Note**
> 
> restartPolicy is immutable on a running pod. To change it you delete the pod and create it again, or change the template of the controller that owns it.

---

## 4. Crash Backoff: How Fast Restarts Happen

The kubelet does not restart a crashing container in a tight loop. It waits longer after each crash: 10 seconds, then 20, then 40, doubling each time up to a cap of 5 minutes. While it is waiting, kubectl shows `CrashLoopBackOff`. If the container then runs for 10 minutes without trouble, the kubelet resets the timer back to the start.

![Crash backoff timeline in two rows. Top row from left to right: crash 1, wait 10 seconds. Crash 2, wait 20 seconds. Crash 3, wait 40 seconds. Second row: crash 4 to 6, waits of 80, 160 and 300 seconds, in yellow. Then capped at 5 minutes, shown as CrashLoopBackOff, in yellow. Then the black node, runs 10 minutes and the backoff resets.](../images/kubernetes-pod-restart-policy/1796028256175-574649945.png)

*Exponential backoff protects the node and the services the app depends on from a storm of restarts.*

To investigate a restart loop, look at the previous container, not the current one, because the current one may have just started and has nothing useful in its logs yet.

```bash
kubectl describe pod orders-api-7d9f8c6b5d-8mnvz -n orders | sed -n '/Last State/,/Restart Count/p'
kubectl logs orders-api-7d9f8c6b5d-8mnvz -n orders --previous --tail=5
```

```plaintext
    Last State:     Terminated
      Reason:       Error
      Exit Code:    1
      Started:      Mon, 30 Nov 2026 11:24:02 +0530
      Finished:     Mon, 30 Nov 2026 11:24:09 +0530
    Ready:          False
    Restart Count:  6
2026-11-30T05:54:08Z INFO  starting orders-api 4.2.1
2026-11-30T05:54:09Z ERROR failed to connect to postgres: password authentication failed
2026-11-30T05:54:09Z ERROR shutting down
```

> 💡 **A restart is not a fresh start**
> 
> When the kubelet restarts a container, the pod keeps its name, IP address, node and emptyDir volumes. Only the container's own writable filesystem is reset. That is why a crash loop caused by a bad config value never fixes itself: the same config comes back on every restart.

---

## 5. Which Controllers Allow Which Policy

Controllers set rules on top of the pod field. Deployments, ReplicaSets, StatefulSets and DaemonSets only accept `Always`, because their pods are meant to run forever. Jobs, and CronJobs through their Job template, only accept `OnFailure` or `Never`.

| Workload | Allowed restartPolicy | Who retries after a failure |
|---|---|---|
| Bare Pod | Always, OnFailure, Never | Only the kubelet, in the same pod |
| Deployment, ReplicaSet | Always only | kubelet restarts containers; controller replaces lost pods |
| StatefulSet, DaemonSet | Always only | Same as above |
| Job, CronJob | OnFailure or Never | OnFailure: kubelet in the same pod. Never: Job controller makes new pods |

Try to sneak `OnFailure` into a Deployment and the API server rejects it straight away.

```plaintext
The Deployment "orders-api" is invalid: spec.template.spec.restartPolicy: Unsupported value: "OnFailure": supported values: "Always"
```

#### OnFailure versus Never inside a Job

Both count towards the Job's `backoffLimit`, which defaults to 6. The difference is where the retry happens. With `OnFailure` the same pod keeps restarting its container on the same node, which is fast and keeps the pod list tidy. With `Never` every failure leaves a Failed pod behind and the Job controller creates a new pod, possibly on another node, which keeps the logs of every attempt and helps when a node itself is the problem.

#### Native sidecars use a container level restartPolicy

There is one place where a single container sets its own policy. An init container with `restartPolicy: Always` becomes a native sidecar: it starts before the main containers, keeps running beside them and is stopped after they finish. This is stable in current Kubernetes releases and solves the old problem of a proxy sidecar keeping a Job pod alive forever.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: export-with-proxy
  namespace: notify
spec:
  template:
    spec:
      restartPolicy: Never
      initContainers:
        - name: db-proxy
          image: registry.example.in/tools/db-proxy:1.2.0
          restartPolicy: Always
      containers:
        - name: export
          image: registry.example.in/notify/exporter:2.0.1

```

*The db-proxy sidecar runs for the whole life of the export container, and the Job still completes when export exits.*

---

## 6. Charvi's Reminder Job, Done Properly

Charvi replaced the bare pod with a Job and fixed the script so a retry could never double send. Here is the manifest that now runs every month.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: fee-reminder
  namespace: notify
spec:
  backoffLimit: 2
  activeDeadlineSeconds: 1800
  ttlSecondsAfterFinished: 86400
  template:
    spec:
      restartPolicy: OnFailure
      containers:
        - name: sender
          image: registry.example.in/notify/fee-reminder:3.4.0
          args: ["--batch-size=500", "--skip-already-sent"]
          resources:
            requests:
              cpu: 200m
              memory: 256Mi
            limits:
              memory: 512Mi

```

*fee-reminder-job.yaml: OnFailure retries crashes in place, backoffLimit caps the attempts, and the deadline stops a hung run.*

1. **Use the right controller:** a Job instead of a bare pod, because the work has a clear end.
2. **Pick the policy on purpose:** `OnFailure`, so a clean exit 0 ends the run and only a crash triggers a retry.
3. **Cap the retries:** `backoffLimit: 2` means at most three attempts before the Job is marked failed.
4. **Stop hung runs:** `activeDeadlineSeconds: 1800` kills the Job if it runs longer than 30 minutes.
5. **Make retries safe:** the script records each sent email in a table and `--skip-already-sent` skips those on a retry.
6. **Alert on failure:** a Prometheus rule on `kube_job_status_failed` pages the team if the Job fails.

```bash
kubectl apply -f fee-reminder-job.yaml
kubectl wait -n notify --for=condition=Complete job/fee-reminder --timeout=1800s
kubectl get job fee-reminder -n notify
```

```plaintext
job.batch/fee-reminder created
job.batch/fee-reminder condition met
NAME           STATUS     COMPLETIONS   DURATION   AGE
fee-reminder   Complete   1/1           11m        11m
```

The next month the run hit a brief SMTP timeout after 7,200 emails and crashed. The kubelet restarted the container 10 seconds later, the script skipped the 7,200 already sent, and every student got exactly one reminder. The email bill showed 18,000 sends.

---

## 7. Common Myths

**✅ Pros**

- Reality: Always restarts containers even after a clean exit 0.
- Reality: the restart policy restarts containers; controllers create new pods.
- Reality: a restart keeps the pod's IP, node and emptyDir volumes.
- Reality: Deployments accept only Always, so OnFailure belongs in Jobs.

**❌ Cons**

- Myth: Always only restarts a container when it crashes.
- Myth: restartPolicy Never stops a Deployment from replacing a pod.
- Myth: a container restart gives you a completely fresh pod.
- Myth: you can set OnFailure on a Deployment to stop crash loops.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a batch script as a bare pod | Default Always reruns it after it finishes | Use a Job with OnFailure or Never |
| Reading logs of the current container in a crash loop | Logs are empty or show only startup | Use kubectl logs --previous |
| No backoffLimit thinking | A broken Job retries 6 times and floods systems | Set backoffLimit and activeDeadlineSeconds |
| Non idempotent retries | Emails, payments or rows get duplicated | Record progress so a retry skips done work |
| Expecting a restart to fix bad config | The same config returns on every restart | Fix the ConfigMap or Secret, then roll out |

---

## 9. Interview Questions on This Topic

Restart policy questions are common in CKA practice and in troubleshooting rounds, often mixed with Jobs.

| Question | What a strong answer includes |
|---|---|
| What are the restart policies and the default? | Always, OnFailure, Never; Always is the default |
| Who enforces the restart policy? | The kubelet on the node, inside the same pod |
| Why can a Deployment not use OnFailure? | Its pods must run forever, so only Always is accepted |
| OnFailure vs Never in a Job? | Same pod restarts vs new pods per attempt, both bounded by backoffLimit |
| What is CrashLoopBackOff? | Exponential restart delay from 10 seconds up to 5 minutes, reset after 10 minutes of running |

#### A weak answer and a strong one

> Restart policy tells Kubernetes to restart the pod when it fails. I usually keep it on Always.

> restartPolicy is a pod level field the kubelet uses after a container exits. Always restarts on any exit, OnFailure only on non zero exits, Never not at all. Deployments only allow Always, Jobs only OnFailure or Never. I once saw a bare pod rerun a finished email script because of the default Always, so we moved it into a Job with OnFailure, a backoffLimit and idempotent sends.

The strong answer says containers rather than pods, names the kubelet, links policies to controllers and shows a real lesson. That is what interviewers listen for.

---

## 10. Try This Today

A free local cluster with kind or minikube, or the free Killercoda playground, is enough. Budget about 25 minutes.

- **Watch Always rerun a finished task:** `kubectl run loop --image=busybox:1.36 -- sh -c 'echo done; exit 0'`, then watch RESTARTS climb with `kubectl get pod loop -w`.
- **Compare Never:** repeat with `--restart=Never` and confirm the pod stops at Completed with phase Succeeded.
- **See the backoff:** run a pod that exits 1 and note the gaps between restarts in `kubectl describe pod` events.
- **Break a Deployment on purpose:** set `restartPolicy: OnFailure` in a Deployment and read the API server's rejection.
- **Build a safe Job:** apply a Job with `backoffLimit: 2` and a script that fails twice, then succeeds.

---

## 11. Key Takeaways

- restartPolicy is a pod level field enforced by the kubelet: Always (default), OnFailure or Never.
- Always restarts even after exit 0, which is wrong for scripts that should finish.
- Restarts happen inside the same pod with exponential backoff capped at 5 minutes.
- Deployments and friends accept only Always; Jobs accept only OnFailure or Never.
- Retries must be safe to repeat, so make batch work idempotent and set backoffLimit.
- Next up is **Static Pods**, which shows how the kubelet runs pods straight from files on a node, including the control plane itself.
