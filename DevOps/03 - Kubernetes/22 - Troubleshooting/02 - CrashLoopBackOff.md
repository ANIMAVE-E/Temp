# CrashLoopBackOff

*Kubernetes › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-crashloopbackoff

Advik worked as an SRE at a food delivery company in Hyderabad. On a Friday evening at 7:55 PM, right before the dinner rush, the team rolled out version 2.14.0 of `payments-api`, the service that confirms every order payment. The Deployment had 8 replicas. Two minutes later Slack lit up: the rollout was stuck, and the new Pods showed a status nobody on the call wanted to see, `CrashLoopBackOff`.

Advik did what many people do under pressure. Delete the Pod. Watch it come back. Delete it again. Restart the Deployment. Each new Pod lived for about two seconds and then went back to waiting. The rolling update had already taken 2 of the 8 old Pods down, so the remaining 6 carried the whole 8 PM load. Checkout latency jumped from 300 ms to 2.1 seconds, and roughly 1,400 orders timed out in 40 minutes. The real cause was sitting in one log line the whole time. Advik just never asked for the right log.

![Map of this topic. A black header node CrashLoopBackOff points to six parts in a dashed box. What it really means, a status and not an error. Exit codes 0, 1, 127, 137 and 143. The backoff timer, 10 seconds doubling to 5 minutes. Probes and slow starts, where a startupProbe saves the day. Three first commands, get, describe and logs with -p. And interview questions, what they really ask.](../images/kubernetes-crashloopbackoff/1796029283178-437901407.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CrashLoopBackOff Really Means

> 💡 **In one line**
> 
> CrashLoopBackOff is the waiting state Kubernetes shows when a container keeps exiting and the kubelet is pausing, with a growing delay, before it starts the container again.

The most important thing to understand is that CrashLoopBackOff is **not the error**. It is a symptom. Kubernetes is telling you three facts: the Pod was scheduled, the image was pulled, and the container started. After that, the process inside it stopped, again and again. The real reason lives inside the container: a bad config, a missing file, a wrong command, a dependency that is not reachable, too little memory, or a health check that kills it.

> CrashLoopBackOff means the container started. The question is what made it stop.

---

## 2. How the Restart Loop and the Backoff Timer Work

Pods created by a Deployment, StatefulSet or DaemonSet use `restartPolicy: Always`. Whenever the container exits, for any reason and with any exit code, the kubelet on that node restarts it in the same Pod. The Pod name stays the same and the `RESTARTS` counter goes up.

![The restart loop from top to bottom. The container starts and the kubelet runs the process. The process exits through a crash, an error or a kill. Because restartPolicy is Always, highlighted in yellow, the kubelet plans a restart. It waits a back off delay of 10 seconds, then 20, then 40, up to 5 minutes, also highlighted. While it waits the status shows CrashLoopBackOff in a black box. A dotted arrow labelled timer ends goes back to container starts.](../images/kubernetes-crashloopbackoff/1796029283934-86107923.png)

*The kubelet restarts the container in place, waiting a little longer after each failure.*

If the kubelet restarted instantly every time, a broken container would burn CPU and flood the logs. So it waits. By default the delay starts at 10 seconds and doubles after each crash until it reaches a cap of 5 minutes. If a container then runs fine for 10 minutes, the timer resets. Newer releases have tested shorter delays behind feature gates, but the doubling idea stays the same.

| Delay step | Default wait before the next start | What kubectl get pods usually shows |
|---|---|---|
| First delay | about 10 seconds | Error, then Running again |
| Second delay | 20 seconds | CrashLoopBackOff during the wait |
| Third delay | 40 seconds | CrashLoopBackOff during the wait |
| Fourth delay | 80 seconds | CrashLoopBackOff during the wait |
| Fifth delay | 160 seconds | CrashLoopBackOff during the wait |
| After that | 300 seconds (the cap) | CrashLoopBackOff most of the time |

This is why deleting the Pod feels like it helps. A new Pod starts with a fresh timer, so it crashes quickly instead of waiting 5 minutes. Nothing is fixed. You just reset the clock.

---

## 3. The Three First Commands

Every CrashLoopBackOff investigation starts with the same three commands. The outputs below are from an Amazon EKS cluster running Kubernetes 1.33; your names and numbers will differ.

#### Step 1: confirm the pattern

```bash
kubectl get pods -n payments -l app=payments-api
```

*List Pods with the label. Look at READY, STATUS and RESTARTS together.*

```plaintext
NAME                            READY   STATUS             RESTARTS      AGE
payments-api-6c9f7b8d4-x2k9q    0/1     CrashLoopBackOff   5 (78s ago)   4m12s
payments-api-6c9f7b8d4-qm7tz    0/1     CrashLoopBackOff   5 (81s ago)   4m12s
payments-api-7f5d9c6b8-4hj2m    1/1     Running            0             3d2h
payments-api-7f5d9c6b8-9wq8d    1/1     Running            0             3d2h
```

The new ReplicaSet (`6c9f7b8d4`) is crashing while the old one (`7f5d9c6b8`) is healthy. That alone tells Advik the problem came with the new version.

#### Step 2: read the last state and the events

```bash
kubectl describe pod payments-api-6c9f7b8d4-x2k9q -n payments
```

*Scroll to the container section and to Events at the bottom.*

```plaintext
    State:          Waiting
      Reason:       CrashLoopBackOff
    Last State:     Terminated
      Reason:       Error
      Exit Code:    1
      Started:      Fri, 27 Nov 2026 20:04:11 +0530
      Finished:     Fri, 27 Nov 2026 20:04:13 +0530
    Ready:          False
    Restart Count:  5
Events:
  Type     Reason   Age                    From     Message
  ----     ------   ----                   ----     -------
  Normal   Pulled   4m10s                  kubelet  Successfully pulled image "registry.example.in/payments-api:2.14.0"
  Normal   Started  2m40s (x5 over 4m10s)  kubelet  Started container payments-api
  Warning  BackOff  15s (x18 over 4m5s)    kubelet  Back-off restarting failed container payments-api
```

**Last State** is the gold here. Exit code 1 after only 2 seconds means the application itself gave up during startup. It was not killed from outside.

#### Step 3: read the logs of the crashed run

```bash
kubectl logs payments-api-6c9f7b8d4-x2k9q -n payments --previous
```

*`--previous` (or `-p`) shows the logs of the last terminated container, not the current one.*

```plaintext
2026-11-27T14:34:11.902Z INFO  Starting payments-api 2.14.0
2026-11-27T14:34:12.417Z INFO  Loading configuration from environment
2026-11-27T14:34:12.420Z ERROR Required setting PAYMENT_GATEWAY_KEY is not set
2026-11-27T14:34:12.421Z INFO  Shutting down with exit code 1
```

There it is. Without `--previous`, Advik saw an empty log because the current container was waiting and had not printed anything yet.

![Diagnosis path from top to bottom. kubectl get pods shows restarts climbing. kubectl describe shows the exit code and events. kubectl logs with -p, highlighted in yellow, shows the last words of the crash. From there three arrows lead to three outcomes side by side: exit 1 or 127 means fix the app, config or command. Exit 137 means a memory or liveness kill. Exit 0, in a black box, means the process is not long running.](../images/kubernetes-crashloopbackoff/1796029284789-638385864.png)

*Get, describe, logs from the previous run, then let the exit code point the way.*

---

## 4. Reading Exit Codes

When the logs are empty or unclear, the exit code narrows the search. Codes above 128 mean the process was killed by a signal: subtract 128 to get the signal number.

| Exit code | Meaning | Where to look next |
|---|---|---|
| 0 | Process finished successfully | The command is a one time task, or the main process runs in the background and exits |
| 1 | General application error | Logs with --previous; config, env vars, missing files, failed connections |
| 126 | Command found but not executable | File permissions on the entrypoint script |
| 127 | Command not found | Wrong command or args in the manifest, or a missing binary in the image |
| 137 | Killed by SIGKILL (128 + 9) | Reason OOMKilled means memory limit; otherwise a failed liveness probe or a forced kill |
| 139 | Segmentation fault (128 + 11) | Native library or binary built for the wrong CPU architecture |
| 143 | Stopped by SIGTERM (128 + 15) | Often a liveness probe restart where the app shut down cleanly |

To pull just the number without reading the whole describe output, use JSONPath.

```bash
kubectl get pod payments-api-6c9f7b8d4-x2k9q -n payments \
  -o jsonpath='{.status.containerStatuses[0].lastState.terminated.exitCode}{"\n"}'
```

```plaintext
1
```

---

## 5. The Usual Causes and How Each One Looks

- **Missing or wrong configuration:** the app expects an env var or a mounted file that is not there. Logs say so clearly, exit code is usually 1.
- **Dependency not reachable at startup:** the app tries the database once, fails, and exits. Logs show connection refused or a DNS error.
- **Wrong command or args:** a typo in `command` or an entrypoint that does not exist. Exit code 127, logs often empty.
- **Process exits on its own:** a script that finishes, or a server started in the background. Exit code 0, Reason Completed.
- **Memory limit too low:** the kernel kills the container. Reason OOMKilled, exit code 137. The next topics cover this in depth.
- **Liveness probe too aggressive:** the app is healthy but slow, and the kubelet keeps killing it. Events show *Liveness probe failed*.
- **Permissions:** the image runs as a non root user and cannot write to a path. Logs say permission denied.

> **Note**
> 
> Not every startup failure becomes CrashLoopBackOff. If a Secret or ConfigMap key referenced in the manifest does not exist, the container never starts and you see CreateContainerConfigError instead. CrashLoopBackOff always means the process actually ran.

---

## 6. When the Probe Is the Problem

A liveness probe tells the kubelet when to restart a container. If it starts checking before a slow app is ready, it kills a healthy container on every start, and you get a loop that looks exactly like an app crash. The fix is a `startupProbe`: liveness and readiness checks stay paused until the startup probe passes once.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  namespace: payments
spec:
  replicas: 8
  selector:
    matchLabels:
      app: payments-api
  template:
    metadata:
      labels:
        app: payments-api
    spec:
      containers:
        - name: payments-api
          image: registry.example.in/payments-api:2.14.0
          ports:
            - containerPort: 8080
          env:
            - name: PAYMENT_GATEWAY_KEY
              valueFrom:
                secretKeyRef:
                  name: payments-secrets
                  key: gateway-key
          startupProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
            failureThreshold: 24
          livenessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 10
            failureThreshold: 3
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 1Gi
```

*The fixed Deployment: the env var the new version needs, plus a startup probe that gives the app up to 120 seconds to come up.*

- **env with secretKeyRef:** injects `PAYMENT_GATEWAY_KEY` from the `payments-secrets` Secret. Version 2.14.0 renamed this variable, and the manifest still sent the old name.
- **startupProbe:** checks every 5 seconds and allows 24 failures, so the app gets 5 x 24 = 120 seconds to start before any restart.
- **livenessProbe:** only begins after startup succeeds, then restarts the container if 3 checks in a row fail.
- **resources:** a memory request and limit so the container is not OOMKilled by surprise.

---

## 7. Advik's Incident, Replayed Properly

Here is the same Friday evening with the right habits. The whole thing takes about six minutes and nobody deletes a single Pod.

1. **Stop the damage first:** `kubectl rollout undo deployment/payments-api -n payments` brings back the healthy version and all 8 replicas.
2. **Confirm the pattern:** `kubectl get pods` shows only the new ReplicaSet crashing, so the change is the suspect.
3. **Read the last state:** `kubectl describe pod` shows Exit Code 1 after 2 seconds, an app startup failure.
4. **Read the crashed logs:** `kubectl logs --previous` says `PAYMENT_GATEWAY_KEY is not set`.
5. **Fix the manifest:** map the Secret to the new variable name and add a startup probe while you are there.
6. **Roll forward and watch:** apply, then `kubectl rollout status` until every replica is ready.

```bash
kubectl rollout undo deployment/payments-api -n payments
kubectl apply -f payments-api.yaml
kubectl rollout status deployment/payments-api -n payments --timeout=5m
```

```plaintext
deployment.apps/payments-api rolled back
deployment.apps/payments-api configured
Waiting for deployment "payments-api" rollout to finish: 2 out of 8 new replicas have been updated...
Waiting for deployment "payments-api" rollout to finish: 6 of 8 updated replicas are available...
deployment "payments-api" successfully rolled out
```

If the logs had been empty and the container died too fast to look inside, Advik could start a copy of the Pod with a shell instead of the real command, then run the app by hand to see what it complains about.

```bash
kubectl debug payments-api-6c9f7b8d4-x2k9q -n payments -it \
  --copy-to=payments-debug --container=payments-api -- sh
```

*Creates a new Pod named payments-debug with the same spec, but the payments-api container runs sh. Delete it when you are done.*

> 💡 **What changed**
> 
> The cluster, the tools and the bug were the same. What changed was the order of questions: roll back to protect users, then read Last State, then read logs with --previous. Restarting a crashing Pod only resets the timer.

---

## 8. Common Myths

**✅ Pros**

- Reality: CrashLoopBackOff is a waiting state; the real error is inside the container.
- Reality: deleting the Pod only resets the backoff timer and loses the evidence.
- Reality: a healthy app can loop if its liveness probe starts too early.
- Reality: exit code 0 can still loop, because a Deployment expects the process to keep running.

**❌ Cons**

- Myth: CrashLoopBackOff is a Kubernetes bug you need to work around.
- Myth: deleting the Pod a few times usually fixes it.
- Myth: if the app code is fine, the Pod cannot crash loop.
- Myth: a clean exit code 0 means nothing is wrong.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running kubectl logs without --previous | You read the empty current container and see nothing | Always add -p for a crashing container |
| Deleting Pods to "fix" it | Evidence disappears and users stay affected | Roll back first, then investigate |
| Ignoring Last State in describe | You miss the exit code and reason | Read State, Last State and Events together |
| Liveness probe without a startup probe on slow apps | Healthy containers are killed during warm up | Add a startupProbe sized to the real start time |
| Exiting on the first failed database connection | Every rollout crash loops until the database is ready | Retry with backoff inside the app |

---

## 10. Interview Questions on This Topic

CrashLoopBackOff is one of the most asked Kubernetes troubleshooting questions, often as a live scenario.

| Question | What a strong answer includes |
|---|---|
| What is CrashLoopBackOff? | A waiting state after repeated exits, with a doubling delay capped at 5 minutes |
| How do you debug it? | get pods, describe for Last State and events, logs --previous, then the exit code |
| Exit code 137 vs 143? | 137 is SIGKILL, often OOMKilled; 143 is SIGTERM, often a probe restart |
| Why does it loop with exit code 0? | restartPolicy Always restarts any exit; the process must stay in the foreground |
| How do you stop probes killing slow apps? | A startupProbe with enough periodSeconds x failureThreshold |

#### A weak answer and a strong one

> CrashLoopBackOff means the pod is crashing, so I would delete the pod and redeploy it.

> It means the container started but keeps exiting, so the kubelet waits longer between restarts, up to five minutes. I check describe for Last State and the exit code, then kubectl logs --previous for the crashed run. Exit 1 points to the app or config, 137 to memory or a liveness kill. In production I roll back first. Last month a renamed env var caused this, and the previous logs showed it in one line.

The strong answer explains the mechanism, gives an order of commands and ends with a real incident.

---

## 11. Try This Today

Reproduce a crash loop on your laptop in about 15 minutes using kind or minikube, both free.

```bash
kind create cluster --name lab
kubectl run crasher --image=busybox:1.36 -- sh -c 'echo starting; sleep 3; echo config missing; exit 1'
kubectl get pod crasher -w
```

*Watch the status move between Running, Error and CrashLoopBackOff. Press Ctrl+C after a few restarts.*

```plaintext
NAME      READY   STATUS             RESTARTS     AGE
crasher   1/1     Running            0            4s
crasher   0/1     Error              0            7s
crasher   1/1     Running            1 (2s ago)   9s
crasher   0/1     Error              1 (5s ago)   12s
crasher   0/1     CrashLoopBackOff   1 (14s ago)  21s
```

- **Then:** run `kubectl logs crasher` and `kubectl logs crasher -p` and compare the two.
- **Decode:** pull the exit code with the JSONPath command from section 4.
- **Change it:** replace `exit 1` with `exit 0` and notice it still loops.
- **Clean up:** `kind delete cluster --name lab`.

---

## 12. Key Takeaways

- CrashLoopBackOff means the container started and keeps exiting; it is a symptom, not the cause.
- The kubelet waits 10 seconds, then doubles the wait up to 5 minutes between restarts.
- Use get pods, describe (Last State, Exit Code, Events) and logs --previous, in that order.
- Exit codes point the way: 1 app error, 127 bad command, 137 SIGKILL, 143 SIGTERM, 0 not long running.
- In production, roll back first and debug second; deleting Pods only resets the timer.
- Next up is **ImagePullBackOff**, which covers the opposite case, where the container never starts because the node cannot pull its image.
