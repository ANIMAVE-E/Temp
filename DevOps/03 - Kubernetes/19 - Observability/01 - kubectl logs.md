# kubectl logs

*Kubernetes › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubectl-logs

Vanya was a DevOps engineer at an event ticketing startup in Chennai. At 7 PM on a Friday, tickets for a big cricket match went on sale, and within minutes the support channel lit up: people had paid but received no confirmation SMS or email. The notification service ran as 6 Pods on Kubernetes, and `kubectl get pods` showed restart counts climbing, 9, 11, 14.

Vanya ran `kubectl logs` on one Pod and saw only healthy lines: service started, connected to Kafka, sent 412 messages. Nothing looked wrong. Thirty five minutes went by, 18,000 confirmations piled up in the queue, and the founder joined the call asking why paying customers thought the tickets had vanished.

The answer was sitting in the logs all along, just not in the container Vanya was reading. Every crash started a fresh container, and plain `kubectl logs` shows the fresh one. This topic is about reading container logs properly: which container, which Pod, which time window, and where those lines actually come from.

![Map of this topic. A black header node reads kubectl logs and points to six parts. Where logs live, stdout to a node file. Crashed containers, the --previous flag. Everyday flags, -f, --tail and --since. Logs at work, Vanya's ticket rush. Many containers, -c, -l and --prefix. And interview questions, what they really ask.](../images/kubernetes-kubectl-logs/1796029440888-736024683.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl logs Does

> 💡 **In one line**
> 
> kubectl logs prints what a container in a Pod has written to its standard output and standard error, fetched through the API server from the kubelet on the node where that container runs.

It is usually the first command you run after `kubectl get pods` shows something odd. It needs no agent, no logging stack and no extra setup. If the container prints it, `kubectl logs` can show it.

The flip side is important. It only sees stdout and stderr, only for containers that still exist on a node, and only as far back as the node has kept. It is a microscope for right now, not an archive.

---

## 2. Where Container Logs Actually Live

Kubernetes does not store logs in etcd or anywhere central. The container runtime, usually containerd, captures each container's stdout and stderr and writes them to a file on the node.

![Path of a log line in two rows. Top row: the app writes to stdout and stderr, containerd captures both streams, and the log file on the node under /var/log/pods, highlighted in yellow. Bottom row: the kubelet reads the file, the API server proxies the request, and kubectl logs prints in your terminal, shown in black.](../images/kubernetes-kubectl-logs/1796029441651-285179754.png)

*kubectl never connects to the container. It asks the API server, which asks the kubelet, which reads a file on the node.*

- **File path:** `/var/log/pods/<namespace>_<pod>_<uid>/<container>/0.log`, where the number is the restart count. `/var/log/containers/` holds symlinks to the same files.
- **Rotation:** the kubelet rotates these files. The defaults are `containerLogMaxSize: 10Mi` and `containerLogMaxFiles: 5`, and after a rotation `kubectl logs` reads only the current file.
- **Lifetime:** when a Pod is deleted or evicted, its log directory is cleaned up. A rollout that replaces Pods also replaces their logs.
- **Files inside the container:** if your app writes to `/app/logs/app.log` instead of stdout, `kubectl logs` shows nothing from it.

---

## 3. The Everyday Flags

These are the forms you will type most days. The outputs below come from a kind cluster running Kubernetes 1.33; your Pod names and timestamps will differ.

```bash
kubectl -n tickets logs notify-6c9f7d8b5-4xkqz --tail=3 --timestamps
```

*`--tail=3` shows the last 3 lines. `--timestamps` adds the time the runtime received each line.*

```plaintext
2026-11-28T19:44:10.118302947Z INFO  sent batch of 200 confirmations in 1.8s
2026-11-28T19:44:12.402917351Z INFO  sent batch of 200 confirmations in 2.1s
2026-11-28T19:44:13.007145882Z INFO  sent 412 messages since start
```

| Flag | What it does | Typical use |
|---|---|---|
| -f, --follow | Keeps streaming new lines until you press Ctrl+C | Watching a deploy or a live test |
| --tail=N | Shows only the last N lines | Busy services with huge logs |
| --since=15m | Lines from the last 15 minutes (s, m, h) | Incident windows |
| --since-time=2026-11-28T19:30:00Z | Lines after an exact RFC3339 time | Matching an alert time |
| --timestamps | Prefixes each line with the runtime timestamp | Apps that do not print their own time |
| -p, --previous | Logs of the last terminated container instance | CrashLoopBackOff and restarts |
| --limit-bytes=N | Stops after N bytes | Protecting your terminal from giant logs |

```bash
kubectl -n tickets logs -f notify-6c9f7d8b5-4xkqz --since=10m | grep -i error
```

*Follow the last 10 minutes and keep only error lines. grep runs on your laptop, not in the cluster.*

---

## 4. Pods With More Than One Container

Sidecars and init containers mean one Pod can hold several log streams. Name the one you want with `-c`.

```bash
kubectl -n tickets get pod notify-6c9f7d8b5-4xkqz -o jsonpath='{.spec.initContainers[*].name} | {.spec.containers[*].name}{"\n"}'
kubectl -n tickets logs notify-6c9f7d8b5-4xkqz -c otel-agent --tail=2
kubectl -n tickets logs notify-6c9f7d8b5-4xkqz -c wait-for-kafka
```

*List the container names, then read a sidecar and an init container by name.*

If you leave out `-c`, current kubectl picks a default container and tells you on stderr, like this:

```plaintext
Defaulted container "notify" out of: notify, otel-agent, wait-for-kafka (init)
```

The default is the first container in the spec, or the one named in the `kubectl.kubernetes.io/default-container` annotation. To see everything at once, use `--all-containers`, and add `--prefix` so you know which line came from where.

---

## 5. Crashed Containers and --previous

When a container crashes, the kubelet starts a new one in the same Pod. Plain `kubectl logs` reads the new container, which often looks perfectly healthy. The lines that explain the crash belong to the previous instance.

```bash
kubectl -n tickets logs notify-6c9f7d8b5-4xkqz --previous --tail=6
```

```plaintext
INFO  sent batch of 200 confirmations in 1.9s
ERROR failed to format message for booking BK-88213042
TypeError: Cannot read properties of null (reading 'replace')
    at formatPhone (/app/src/sms.js:42:23)
    at buildSms (/app/src/sms.js:18:15)
    at processBatch (/app/src/worker.js:77:11)
```

Only one previous instance is kept. If the container has never restarted, you get an error instead:

```plaintext
Error from server (BadRequest): previous terminated container "notify" in pod "notify-6c9f7d8b5-4xkqz" not found
```

> **Note**
> 
> If a container was killed for using too much memory, the app usually never logs anything about it. The kernel kills it from outside. Check `kubectl describe pod` for *Last State: Terminated, Reason: OOMKilled*.

---

## 6. Many Pods at Once

A problem that hits 6 Pods needs logs from all 6. A label selector does that, but note the defaults change: with `-l`, kubectl shows only the last 10 lines per Pod unless you set `--tail`.

```bash
kubectl -n tickets logs -l app=notify --prefix --since=30m --tail=-1 | grep TypeError
kubectl -n tickets logs deploy/notify --tail=5
```

*The first reads every notify Pod. The second picks just one Pod of the Deployment.*

```plaintext
[pod/notify-6c9f7d8b5-4xkqz/notify] TypeError: Cannot read properties of null (reading 'replace')
[pod/notify-6c9f7d8b5-9mtr2/notify] TypeError: Cannot read properties of null (reading 'replace')
[pod/notify-6c9f7d8b5-qz7wd/notify] TypeError: Cannot read properties of null (reading 'replace')
```

When following many Pods with `-f`, kubectl opens one stream per Pod and stops at 5 by default. Raise it with `--max-log-requests=10`. For anything bigger, or for logs older than the Pod itself, you need a proper log platform.

| Tool | Best for | Limit |
|---|---|---|
| kubectl logs | One Pod or a few, right now | No history after Pod deletion, no search |
| stern | Tailing many Pods by name pattern with colours | Still live only, no storage |
| Loki with Grafana, or the ELK stack | Search and history across the cluster | You run and pay for the storage |
| CloudWatch Logs, Azure Monitor, Google Cloud Logging | Managed collection on EKS, AKS, GKE | Ingestion and retention costs |

#### Picking the right command

Most real sessions combine two or three of these flags. This is the order Vanya now follows.

![Decision diagram. A black node asks what do you need and branches three ways. Pod keeps restarting, add --previous, highlighted in yellow. Several containers, use -c or --all-containers. Many Pods, use -l app=notify with --prefix. All three lead to narrow it down with --since, --tail and -f. That leads to a grey node, still nothing, describe the Pod and check events.](../images/kubernetes-kubectl-logs/1796029442431-290840237.png)

*Start from the symptom, pick the flag, then narrow the time window.*

Logs can also be empty for a simpler reason: the container never started. For a Pod stuck in ContainerCreating or ImagePullBackOff, kubectl says so directly.

```plaintext
Error from server (BadRequest): container "notify" in pod "notify-6c9f7d8b5-xw4pl" is waiting to start: trying and failing to pull image
```

> 💡 **The mental model**
> 
> kubectl logs reads a file that lives on one node for as long as one container lives. Use it for the next ten minutes of debugging, and ship logs to a central store for everything you might need tomorrow.

---

## 7. Vanya's Incident, Replayed Properly

Here is the same Friday evening once Vanya knew where to look.

1. **Spot the pattern:** `kubectl -n tickets get pods -l app=notify` shows 6 Pods with rising restarts.
2. **Read the crash, not the restart:** `kubectl logs ... --previous` shows the TypeError in `formatPhone`.
3. **Check the spread:** `-l app=notify --prefix` shows the same error on every Pod, so it is the data, not one bad node.
4. **Find the trigger:** the booking ID in the log leads to bookings made through a partner app that sends a null phone number.
5. **Fix and ship:** skip messages without a phone number, send them to a dead letter topic, and email those customers instead.
6. **Keep the evidence:** save logs from every Pod before the rollout replaces them.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: collect-logs.sh NAMESPACE SELECTOR}"
selector="${2:?usage: collect-logs.sh NAMESPACE SELECTOR}"
out="logs-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$out"

for pod in $(kubectl -n "$ns" get pods -l "$selector" -o name); do
  name="${pod#pod/}"
  kubectl -n "$ns" logs "$pod" --all-containers --timestamps > "$out/$name.log"
  kubectl -n "$ns" logs "$pod" --all-containers --timestamps --previous > "$out/$name.previous.log" 2>/dev/null || rm -f "$out/$name.previous.log"
done

count=$(find "$out" -name '*.log' ! -name '*.previous.log' | wc -l | tr -d ' ')
echo "saved logs for $count pods in $out"
```

*collect-logs.sh: saves current and previous logs from every matching Pod into a timestamped folder.*

```bash
./collect-logs.sh tickets app=notify
```

```plaintext
saved logs for 6 pods in logs-20261128-194530
```

The whole diagnosis took under four minutes. The fix rolled out at 7:52 PM, the 18,000 queued confirmations drained in about eleven minutes, and the next week the team started shipping all Pod logs to Loki so a deleted Pod would never take its evidence with it.

---

## 8. Common Myths

**✅ Pros**

- Reality: kubectl logs only sees stdout and stderr; files written inside the container stay invisible.
- Reality: logs live on the node and disappear when the Pod is deleted or evicted.
- Reality: after a restart, the crash is usually in --previous, not in the current logs.
- Reality: deploy/name reads one Pod; use -l with --prefix to see them all.

**❌ Cons**

- Myth: if the app writes a log file, kubectl logs will find it.
- Myth: Kubernetes keeps every container's logs forever in etcd.
- Myth: kubectl logs always shows why a Pod crashed.
- Myth: kubectl logs deploy/name shows logs from every replica.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading current logs of a restarting Pod | You see a clean startup and miss the crash | Add --previous |
| Using -l and trusting the output is complete | Only the last 10 lines per Pod are shown | Add --tail=-1 or a --since window |
| Logging to files inside the container | kubectl logs and most log agents see nothing | Log to stdout and stderr |
| Waiting until after a rollout to read logs | Old Pods and their logs are already gone | Collect logs first, or ship them centrally |
| Running kubectl logs on a Pending Pod | It errors because no container has started | Use kubectl describe pod and check events |

---

## 10. Interview Questions on This Topic

Expect these in the troubleshooting round of almost any Kubernetes interview.

| Question | What a strong answer includes |
|---|---|
| Where do container logs come from? | stdout and stderr captured by the runtime into files under /var/log/pods on the node |
| A Pod is in CrashLoopBackOff. What do you run? | kubectl logs --previous, then describe for exit code and OOMKilled |
| How do you read logs from a sidecar? | -c container name, or --all-containers with --prefix |
| Why are logs missing after a redeploy? | Logs live with the Pod on the node and go when it is deleted |
| How would you get logs for the whole service? | -l selector with --prefix for now, central logging like Loki or CloudWatch for history |

#### A weak answer and a strong one

> I would run kubectl logs on the Pod and look for errors.

> First kubectl get pods to see restarts. If it is restarting, kubectl logs with --previous, because the current container has just started and the crash is in the last one. If logs are empty I check describe for OOMKilled or a bad exit code. Logs only live on the node, so we ship them to Loki. That is how I found a null phone number crashing our notification Pods during a ticket sale.

---

## 11. Try This Today

- **Cluster:** create a free local cluster with `kind create cluster` or `minikube start`.
- **A crashing Pod:** `kubectl run crashy --image=busybox:1.36 -- sh -c 'echo started; sleep 20; echo boom >&2; exit 1'`
- **Compare:** after the first restart, run `kubectl logs crashy` and then `kubectl logs crashy --previous`, and spot the boom line in the second.
- **Explore flags:** try `-f`, `--timestamps`, `--since=1m` and `--tail=1`.
- **Look underneath:** run `docker exec -it kind-control-plane ls /var/log/pods` to see the real log files on the node.

---

## 12. Key Takeaways

- kubectl logs reads a container's stdout and stderr from a file on the node, through the API server and kubelet.
- Use --previous for crashes, -c or --all-containers for multi container Pods, and -l with --prefix for many Pods.
- With a selector, only 10 lines per Pod are shown unless you set --tail or --since.
- Logs vanish with the Pod, so save them during incidents and ship them to a central log platform.
- Next up is **kubectl describe**, which shows a resource's state, settings and recent events, the place to look when logs are empty.
