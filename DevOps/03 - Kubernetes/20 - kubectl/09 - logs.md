# logs

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-logs

Advik worked on the platform team of an edtech company in Noida. On a Sunday evening, 18,000 students joined a live revision class for a board exam. At 7:05 PM the `session-api` pods went into *CrashLoopBackOff*, and students saw a spinning wheel instead of the teacher.

Advik ran `kubectl logs` on a failing pod again and again. Every time it showed the same three healthy looking startup lines, because each run caught the new container just after it started. The line that explained the crash belonged to the container that had already died. It took 40 minutes, 23 restarts and a lot of angry chat messages before someone added one flag and the real error appeared: the app could not reach Redis and was exiting on purpose. This lesson is about reading logs properly, so that line shows up in the first minute.

![Map of this topic. At the top is kubectl logs. Below it are six parts: what logs shows, stdout and stderr. The key flags, -f, --previous and --since. Where logs live, files on the node. Advik's live class, a crash loop, explained. Many pods at once, selectors and prefixes. And interview questions, what they really ask.](../images/kubernetes-logs/1796029487927-838801063.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl logs Actually Shows

> 💡 **In one line**
> 
> kubectl logs prints what a container wrote to its standard output and standard error, read from log files the kubelet keeps on the node where the pod runs.

Kubernetes does not read your application's log files. It only captures **stdout** and **stderr**. That is why container friendly apps log to the console instead of to `/var/log/app.log`. If your app writes only to a file inside the container, `kubectl logs` shows nothing at all.

```bash
kubectl logs session-api-7b9c6d5f4-q8lzn -n live
```

*The simplest form: every line the current container has written that is still on the node.*

The outputs in this lesson are from a kind cluster on Kubernetes 1.31; your pod names and times will differ.

```plaintext
2026/11/30 13:35:02 starting session-api version=3.8.0
2026/11/30 13:35:02 loaded config from env
2026/11/30 13:35:02 connecting to redis at redis-master.cache:6379
```

These are exactly the lines Advik kept seeing. Nothing looks wrong, because this container is only two seconds old.

---

## 2. Where the Logs Really Live

![Path of a log line in two rows. Top row: the app writes to stdout and stderr. The container runtime writes those lines to a file in /var/log/pods on the node. The kubelet, highlighted in yellow, rotates that file and serves it. Bottom row: kubectl logs makes a pods/log request to the API server, which fetches the lines from the kubelet. The lines are streamed back to your terminal.](../images/kubernetes-logs/1796029488588-98605045.png)

*kubectl logs reads from the node. Once the files are gone, so are the logs.*

The container runtime, usually containerd, writes each line to a file under `/var/log/pods/NAMESPACE_POD_UID/CONTAINER/` on the node, with symlinks in `/var/log/containers`. When you run `kubectl logs`, the API server calls the `pods/log` subresource and the kubelet streams that file back.

- **Rotation:** the kubelet rotates container logs. By default each file goes up to 10Mi and up to 5 files are kept per container, set by `containerLogMaxSize` and `containerLogMaxFiles`.
- **One restart back:** the logs of the previous container instance are kept, so you can read why it died.
- **Gone with the pod:** when a pod is deleted or evicted and cleaned up, its log files go too.
- **Permissions:** reading logs needs `get` on `pods/log` in RBAC.

That last part matters for production. kubectl logs is for live debugging. For history, search and alerts, teams run a log agent such as Fluent Bit as a DaemonSet that ships these same files to Loki, Elasticsearch, OpenSearch or CloudWatch Logs.

---

## 3. The Flags That Matter

| Flag | What it does | Typical use |
|---|---|---|
| -f, --follow | Keeps streaming new lines | Watch while you test a request |
| -p, --previous | Shows the last terminated container's logs | Crash loops and restarts |
| --tail=N | Only the last N lines | Skip a huge history |
| --since=10m / --since-time | Only lines newer than a duration or a time | Focus on the incident window |
| --timestamps | Adds the runtime timestamp to each line | Match lines to graphs and alerts |
| -c NAME / --all-containers | Pick one container or read all of them | Sidecars and init containers |
| -l KEY=VALUE, --prefix | Read pods by label, with the pod name on each line | All replicas of one app |

#### Follow the last few lines live

```bash
kubectl logs -f --tail=20 --since=5m session-api-7b9c6d5f4-q8lzn -n live
```

*Start from the last 20 lines of the last 5 minutes and keep streaming. Press Ctrl+C to stop following; the pod is not affected.*

#### Read one container of a multi container pod

```bash
kubectl logs session-api-7b9c6d5f4-q8lzn -n live -c app
kubectl logs session-api-7b9c6d5f4-q8lzn -n live -c wait-for-redis
```

*The second line reads an init container. If an init container fails, the pod is stuck in Init and the app container has no logs yet.*

#### Line up logs with a graph

```bash
kubectl logs session-api-7b9c6d5f4-q8lzn -n live --timestamps --since-time=2026-11-30T13:30:00Z | grep -i error
```

*`--since-time` takes an RFC3339 time. The grep runs on your laptop, which is fine here.*

---

## 4. Crash Loops and --previous

This is the flag Advik was missing. When a container crashes and restarts, the plain command shows the *new* container. `--previous` shows the one that died.

```bash
kubectl get pods -n live -l app=session-api
```

*First see that the pod is restarting.*

```plaintext
NAME                          READY   STATUS             RESTARTS        AGE
session-api-7b9c6d5f4-q8lzn   0/1     CrashLoopBackOff   23 (2m10s ago)  41m
session-api-7b9c6d5f4-t5v2c   0/1     CrashLoopBackOff   22 (95s ago)    41m
```

```bash
kubectl logs session-api-7b9c6d5f4-q8lzn -n live --previous
```

```plaintext
2026/11/30 13:32:47 starting session-api version=3.8.0
2026/11/30 13:32:47 loaded config from env
2026/11/30 13:32:47 connecting to redis at redis-master.cache:6379
2026/11/30 13:32:52 fatal: dial tcp 10.96.44.12:6379: i/o timeout
```

The last line is the answer. If the container has never restarted, the command fails with `previous terminated container "app" in pod "session-api-7b9c6d5f4-q8lzn" not found`, which is also useful information.

> **Note**
> 
> Some crashes leave no log line. If the container was *OOMKilled*, the kernel killed it before it could write anything. Check `kubectl describe pod` for *Last State: Terminated, Reason: OOMKilled* whenever --previous looks clean.

![Decision for choosing kubectl logs flags. At the top is what do you need. Three branches: why it crashed, when the container restarted, highlighted in yellow, which leads to --previous for the last dead container. Watch it live while you test, which leads to -f with --since=5m to follow from now. All replicas when one error is somewhere, which leads to -l app=x with --prefix so the pod name is on each line.](../images/kubernetes-logs/1796029489305-238542550.png)

*Pick the flags from the question you are trying to answer.*

---

## 5. Reading Many Pods at Once

A Deployment with 12 replicas may have the error in only one of them. Reading pods one by one wastes time.

```bash
kubectl logs -n live -l app=session-api --prefix --tail=5 --max-log-requests=12
```

*With a selector, kubectl shows the last 10 lines per pod unless you set `--tail`. `--max-log-requests` (default 5) limits how many pods it follows at once with -f.*

```plaintext
[pod/session-api-7b9c6d5f4-q8lzn/app] 2026/11/30 13:35:02 connecting to redis at redis-master.cache:6379
[pod/session-api-7b9c6d5f4-t5v2c/app] 2026/11/30 13:35:41 connecting to redis at redis-master.cache:6379
```

`kubectl logs deploy/session-api` also works, but it picks a single pod of the Deployment. That is fine for a quick look and wrong for proving every replica is healthy. Tools like `stern` make multi pod tailing nicer, but the built in flags cover most needs.

---

## 6. Advik's Live Class, Replayed Properly

A month later the same Redis node failed during another live class. This time the team knew what to do, and students were back in 7 minutes.

1. **See the state:** `kubectl get pods -n live -l app=session-api` shows CrashLoopBackOff and rising restarts.
2. **Read the dead container:** `kubectl logs POD -n live --previous --tail=30` shows the Redis timeout.
3. **Check all replicas:** `kubectl logs -l app=session-api --prefix --previous --tail=3` confirms every pod fails the same way.
4. **Follow the dependency:** `kubectl logs -n cache redis-master-0 --tail=50` shows Redis restarting after a full disk.
5. **Save evidence:** run the script below before pods are replaced, so the postmortem has the real lines.
6. **Fix and watch:** after Redis recovers, `kubectl logs -f deploy/session-api -n live` shows clean startups.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:-live}"
app="${2:-session-api}"
out="incident-$(date +%Y%m%d-%H%M)"
mkdir -p "$out"

kubectl get pods -n "$ns" -l app="$app" -o name | while read -r pod; do
  name="${pod#pod/}"
  kubectl logs -n "$ns" "$pod" --all-containers --timestamps > "$out/$name.log"
  kubectl logs -n "$ns" "$pod" --all-containers --timestamps --previous > "$out/$name.previous.log" 2>/dev/null || true
done

ls -1 "$out"

```

*save-logs.sh: current and previous logs of every pod, with timestamps, in one folder. Pods with no previous container are skipped quietly.*

```plaintext
session-api-7b9c6d5f4-q8lzn.log
session-api-7b9c6d5f4-q8lzn.previous.log
session-api-7b9c6d5f4-t5v2c.log
session-api-7b9c6d5f4-t5v2c.previous.log
```

> 💡 **What changed**
> 
> The cluster logged exactly the same lines both nights. The difference was asking for the right container: --previous for the one that died, a selector with --prefix for every replica, and saving the evidence before it rotated away.

---

## 7. Common Myths

**✅ Pros**

- Reality: kubectl logs shows only stdout and stderr, not files the app writes inside the container.
- Reality: the logs live on the node and disappear with the pod, so production needs a log agent.
- Reality: --previous shows the container that crashed, which is usually where the answer is.
- Reality: an OOMKilled container often logs nothing, so describe the pod too.

**❌ Cons**

- Myth: kubectl logs shows every log file inside the container.
- Myth: kubectl logs keeps history forever, so central logging is optional.
- Myth: in a crash loop, the plain kubectl logs output shows the crash.
- Myth: if the logs are clean, the container did not crash.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping --previous in a crash loop | You read only fresh startup lines | Add --previous whenever RESTARTS is above zero |
| Using deploy/NAME to judge all replicas | kubectl reads only one pod | Use -l with --prefix |
| Running -f with no --tail on a busy pod | Thousands of old lines flood the terminal | Add --tail=20 or --since=5m |
| Logging to a file inside the container | kubectl logs is empty and the agent misses it | Log to stdout and stderr |
| Waiting to collect logs after an incident | Pods are replaced and files rotate away | Save logs with timestamps while it is happening |

---

## 9. Interview Questions on This Topic

Logs questions are almost always tied to a CrashLoopBackOff or failing deploy scenario.

| Question | What a strong answer includes |
|---|---|
| Where does kubectl logs get its data? | Runtime log files on the node, served by the kubelet via the pods/log subresource |
| A pod is in CrashLoopBackOff. Which command? | kubectl logs --previous, plus describe for the exit reason |
| How do you read logs of all replicas? | -l selector with --prefix, and --max-log-requests when following |
| Why are old logs missing? | Rotation by size, pod deletion, and no central log shipping |
| How do you keep logs long term? | A DaemonSet agent like Fluent Bit shipping to Loki, OpenSearch or CloudWatch |

#### A weak answer and a strong one

> I would run kubectl logs on the pod and check the error.

> For a CrashLoopBackOff I run kubectl logs with --previous, because the plain command shows the fresh container, and I check kubectl describe for the last state in case it was OOMKilled and logged nothing. To compare replicas I use a label selector with --prefix. kubectl logs reads files the kubelet keeps on the node, which rotate and vanish with the pod, so for history we ship logs with Fluent Bit to a central store.

The second answer names the exact flag for the scenario, covers the case where logs are empty, and shows the candidate knows the limits of node level logs.

---

## 10. Try This Today

Use a free kind or minikube cluster. It takes about 15 minutes.

- **Make a crash loop:** `kubectl run crashy --image=busybox:1.36 -- sh -c 'echo starting; sleep 5; echo fatal: cannot reach db; exit 1'`.
- **Watch it fail:** `kubectl get pod crashy -w` until RESTARTS is 2 or more.
- **Compare:** run `kubectl logs crashy` and then `kubectl logs crashy --previous`, and note which one shows the fatal line.
- **Many pods:** create `kubectl create deployment web --image=nginx:1.27 --replicas=3`, send a few requests, and read them with `kubectl logs -l app=web --prefix`.
- **See the files:** with kind, run `docker exec -it kind-control-plane ls /var/log/pods` to see where the lines live.

---

## 11. Key Takeaways

- kubectl logs shows a container's stdout and stderr, read by the kubelet from files on the node.
- In a crash loop, --previous shows the container that died; describe covers silent OOMKills.
- Use -f with --tail or --since to watch live, and --timestamps to match graphs.
- Use a label selector with --prefix to read all replicas; deploy/NAME reads only one pod.
- Node logs rotate and vanish with the pod, so production needs a central log pipeline.
- Next up is **top**, which shows live CPU and memory use of pods and nodes from the metrics server.
