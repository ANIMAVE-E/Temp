# oc logs

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-logs

Laksh is an SRE at a food delivery company in Hyderabad. The orders service runs as 6 pods on an OpenShift cluster, and at 8:35 PM on a Friday, right in the dinner rush, the payment success rate on the dashboard dropped from 99% to 71%. A release had gone out at 8:10 PM. Laksh ran `oc get pods` and saw every pod in *Running* state, but with 7 or 8 restarts each.

So Laksh ran `oc logs` on one of them. The output was clean: a Spring Boot banner, a successful database connection, and *Started OrdersApplication in 6.4 seconds*. Nothing was wrong, according to the logs. Laksh tried three more pods and saw the same peaceful startup every time. Twenty five minutes and roughly 1,800 failed payments later, a senior engineer on the call typed one extra letter, `-p`, and the real error appeared on screen. The logs Laksh had been reading belonged to the fresh container that had just started. The crash had happened in the container before it.

![Map of this topic. A black header node reads oc logs and points to six parts. What it does, it reads container stdout. Previous logs, the crash before the restart. Where logs live, as files on the node. Builds and objects, such as bc, build and deployment. Everyday flags, follow, tail, since and label. Interview questions, what they really ask.](../images/openshift-oc-logs/1796027066270-176063115.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc logs Actually Does

> 💡 **In one line**
> 
> `oc logs` prints what a container in a pod wrote to standard output and standard error, for the current run or the previous one, and on OpenShift it also streams the logs of builds and of the pods behind a deployment.

`oc logs` is the OpenShift CLI version of `kubectl logs`. The `oc` binary bundles the upstream kubectl commands, so every flag you know from Kubernetes works the same way. On top of that, `oc` understands OpenShift resource types, so `oc logs bc/orders-api` shows the latest build of a build config, which plain kubectl cannot do.

The command only reads. It never restarts, changes or deletes anything, so it is the safest first command in any incident. The catch is that it only sees what the container printed to stdout and stderr. If your app writes to a file inside the container, such as `/app/logs/app.log`, `oc logs` will show nothing useful, and you will need `oc exec` to read that file, which is the next topic.

> If the app does not print it to stdout, oc logs cannot show it to you.

---

## 2. Where the Logs Come From

Understanding the path of a log line explains most of the surprises you will meet later. On OpenShift 4, the container runtime on every node is CRI-O. It captures whatever the container writes to stdout and stderr and saves each line to a file on that node. The kubelet reads that file when somebody asks, and the API server passes the stream back to your terminal.

![Path of a log line from top to bottom. Your app writes to stdout and stderr. CRI-O saves each line to a file. The log file sits on the node under /var/log/pods/ followed by the namespace, pod name and pod UID, highlighted in yellow. The kubelet reads the file on request. The API server proxies the stream to you. At the bottom, a black node shows oc logs printing lines in your terminal.](../images/openshift-oc-logs/1796027068176-885954581.png)

*A log line travels from the container to a file on the node, then through the kubelet and API server to your terminal.*

- **The file lives on the node:** so logs stay readable only while the pod exists on that node. Delete the pod and its log files go with it.
- **The kubelet rotates the files:** by size and keeps only a few of them, so a very chatty app loses old lines quickly.
- **Only one previous run is kept:** per container. If a container has restarted eight times, you can read the current run and the one before it, not all eight.

This is why every serious cluster also runs a log collector. On OpenShift that is usually Red Hat OpenShift Logging, which ships the same lines to a store such as LokiStack so you can search them after the pod is gone. `oc logs` is for right now. The log store is for last Tuesday.

---

## 3. The Basic Forms

You can point `oc logs` at a pod, at a workload, or at a group of pods by label. The outputs below are from an OpenShift 4.17 cluster; your pod names and timestamps will differ.

#### One pod

```bash
oc project food-prod
oc logs orders-api-6f8b9c7d5-k2x9p
```

*Reads the current run of the only container in the pod, in your current project.*

```plaintext
2026-11-28 20:31:02.114  INFO 1 --- [main] c.f.o.OrdersApplication : Starting OrdersApplication using Java 21.0.5
2026-11-28 20:31:06.873  INFO 1 --- [main] c.f.o.OrdersApplication : Started OrdersApplication in 6.4 seconds
2026-11-28 20:31:09.410  INFO 1 --- [http-nio-8080-exec-1] c.f.o.web.OrderController : POST /orders 201 48ms
```

#### A pod with more than one container

Pods with a sidecar, for example a service mesh proxy, have two or more containers. Without `-c`, recent clients pick a default container and print a line such as *Defaulted container "orders-api" out of: orders-api, istio-proxy* on stderr. Name the container yourself so you never read the wrong one.

```bash
oc logs orders-api-6f8b9c7d5-k2x9p -c istio-proxy --tail=2
```

*Read only the sidecar. Use --all-containers instead of -c to read every container, init containers included.*

```plaintext
2026-11-28T15:01:42.221Z	info	Readiness succeeded in 512.4ms
2026-11-28T15:01:43.004Z	info	Envoy proxy is ready
```

#### A deployment instead of a pod

```bash
oc logs deployment/orders-api --tail=3
```

*oc picks one pod of the deployment and says which one it chose.*

```plaintext
Found 6 pods, using pod/orders-api-6f8b9c7d5-k2x9p
2026-11-28 20:40:12.031  INFO 1 --- [http-nio-8080-exec-4] c.f.o.web.OrderController : POST /orders 201 52ms
2026-11-28 20:40:12.388  INFO 1 --- [http-nio-8080-exec-2] c.f.o.web.OrderController : GET /orders/88213 200 9ms
2026-11-28 20:40:13.170  INFO 1 --- [http-nio-8080-exec-7] c.f.o.web.OrderController : POST /orders 201 47ms
```

> **Note**
> 
> `oc logs deployment/name` shows one pod only. If the bug lives in pod number five, you will not see it. To read every pod at once, use a label selector with `-l`.

#### Every pod with a label

```bash
oc logs -l app=orders-api --prefix --tail=1
```

*With a selector, each pod shows its last 10 lines by default; here we ask for 1.*

```plaintext
[pod/orders-api-6f8b9c7d5-k2x9p/orders-api] 2026-11-28 20:41:02.551  INFO 1 --- [exec-3] POST /orders 201 44ms
[pod/orders-api-6f8b9c7d5-m7qlw/orders-api] 2026-11-28 20:41:02.812  INFO 1 --- [exec-1] GET /orders/88219 200 8ms
[pod/orders-api-6f8b9c7d5-z4n2c/orders-api] 2026-11-28 20:41:01.990  WARN 1 --- [exec-5] Slow query on order_items 1840ms
```

---

## 4. Flags You Will Use Every Day

Most real use of `oc logs` is a handful of flags combined. This table is worth keeping open in a tab.

| Flag | What it does | Example |
|---|---|---|
| -f, --follow | Keeps the stream open and prints new lines as they arrive | oc logs -f pod/api-x |
| -p, --previous | Shows the run before the last restart | oc logs -p pod/api-x |
| -c, --container | Picks one container in a multi container pod | oc logs api-x -c istio-proxy |
| --all-containers | Shows every container in the pod, init ones too | oc logs api-x --all-containers |
| --tail=N | Only the last N lines | oc logs api-x --tail=100 |
| --since=DURATION | Only lines newer than 10s, 5m, 2h and so on | oc logs api-x --since=15m |
| --since-time=TIME | Only lines after an RFC3339 timestamp | --since-time=2026-11-28T15:00:00Z |
| --timestamps | Adds the runtime timestamp to each line | oc logs api-x --timestamps |
| -l, --selector | Reads every pod matching a label | oc logs -l app=orders-api |
| --prefix | Tags each line with the pod and container | oc logs -l app=api --prefix |
| --max-log-requests | Allows more than 5 parallel streams with -f and -l | --max-log-requests=10 |

```bash
oc logs -f -l app=orders-api --prefix --since=5m --max-log-requests=10
```

*Follow all 6 orders pods from the last 5 minutes, each line tagged with its pod.*

Without `--max-log-requests`, following more than 5 pods at once fails with an error that tells you to raise the limit. `--timestamps` is useful when the app itself does not print a time, and when you want to compare lines across pods, because the runtime timestamp comes from the node, not from the app.

---

## 5. Previous Logs and Crash Loops

When a container exits, the kubelet starts a new one in the same pod and increases the RESTARTS count. From that moment, plain `oc logs` reads the new container. The output from the run that died, which is the one you care about, is only available with `--previous`, or `-p` for short.

```bash
oc get pods -l app=orders-api
oc logs orders-api-7c4d8f6b9-2hmzq -p --tail=6
```

```plaintext
NAME                         READY   STATUS    RESTARTS        AGE
orders-api-7c4d8f6b9-2hmzq   1/1     Running   8 (2m10s ago)   27m
orders-api-7c4d8f6b9-8rwtd   1/1     Running   7 (4m33s ago)   27m

2026-11-28 20:33:51.204 ERROR 1 --- [exec-9] c.f.o.pay.WebhookHandler : Payment callback failed
java.lang.IllegalStateException: Missing required config key payments.webhook.secret
	at com.food.orders.pay.WebhookHandler.verify(WebhookHandler.java:58)
	at com.food.orders.pay.WebhookHandler.handle(WebhookHandler.java:31)
2026-11-28 20:33:51.219 ERROR 1 --- [main] c.f.o.OrdersApplication : Fatal error, shutting down
```

Pair it with `oc describe pod`, which shows the *Last State* of the container: *Terminated*, the reason (Error, OOMKilled, Completed) and the exit code. An *OOMKilled* reason with exit code 137 tells you the kernel killed the process for using too much memory, and in that case the previous logs often stop mid line with no error at all.

![Decision flow from top to bottom. A black node says the pod is misbehaving, run oc get pods first. A yellow decision asks whether RESTARTS is above 0. If yes, a yellow node says run oc logs -p to read the run that crashed, followed by oc describe pod for the exit code and reason. If no, a white node says run oc logs --tail=100 on the live container, followed by oc logs -f to watch the next request. Both paths end in a black node, fix and verify that restarts stay at 0.](../images/openshift-oc-logs/1796027069269-683684751.png)

*Check the restart count before reading logs. It tells you which run to read.*

If the container has never restarted, `-p` fails with an error saying the previous terminated container was not found. That error is itself useful: it proves there was no crash and you should look at the live logs instead.

---

## 6. Logs for Builds and Other OpenShift Objects

OpenShift adds resource types that kubectl does not know about, and `oc logs` understands them.

```bash
oc logs -f bc/orders-api
oc logs build/orders-api-14
oc logs bc/orders-api --version=12
```

*Follow the latest build, read one specific build, or read build number 12 of a build config.*

```plaintext
Cloning "https://github.com/food-example/orders-api.git" ...
	Commit:	9f2c1ab4 (Read webhook secret from config)
STEP 1/6: FROM registry.access.redhat.com/ubi9/openjdk-21:latest
STEP 6/6: ENTRYPOINT ["java", "-jar", "/deployments/app.jar"]
Successfully pushed image-registry.openshift-image-registry.svc:5000/food-prod/orders-api@sha256:4be19c7d0a
Push successful
```

| Target | What oc logs shows |
|---|---|
| pod/NAME or NAME | The containers in that pod |
| deployment/NAME | One pod picked from the deployment |
| job/NAME | The pod the Job created |
| bc/NAME | The latest build of that build config |
| build/NAME | That exact build |
| dc/NAME | The latest rollout of an older DeploymentConfig, now deprecated in favour of Deployment |

For problems below the pod, such as the kubelet or CRI-O itself, an administrator uses `oc adm node-logs NODE -u kubelet`, which reads the node journal. That is a cluster admin tool, not something developers normally have access to.

---

## 7. Laksh's Incident, Replayed Properly

Here is how the Friday dinner rush goes once Laksh knows the restart count decides which logs to read. The whole diagnosis takes about four minutes.

1. **Look at the pods:** `oc get pods -l app=orders-api` shows Running with 7 or 8 restarts each. Restarts mean the interesting logs are in the previous run.
2. **Read the crash:** `oc logs orders-api-7c4d8f6b9-2hmzq -p --tail=50` shows *Missing required config key payments.webhook.secret*.
3. **Confirm the reason:** `oc describe pod` shows Last State Terminated, Reason Error, Exit Code 1. Not memory, not a probe.
4. **Check the scope:** `oc logs -l app=orders-api -p --prefix --tail=3` shows the same error in all 6 pods, so it is the release, not one bad node.
5. **Roll back and verify:** `oc rollout undo deployment/orders-api`, then `oc logs -f -l app=orders-api --prefix --since=1m` while payments recover.
6. **Save evidence:** collect the logs from every pod before they are replaced, for the post incident review.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="${1:?usage: collect-logs.sh NAMESPACE LABEL}"
label="${2:?usage: collect-logs.sh NAMESPACE LABEL}"
out="logs-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$out"
while read -r pod; do
  name="${pod#pod/}"
  oc logs -n "$ns" "$pod" --all-containers --timestamps > "$out/$name.log" 2>&1 || true
  oc logs -n "$ns" "$pod" --all-containers --previous --timestamps > "$out/$name.previous.log" 2>&1 || true
done < <(oc get pods -n "$ns" -l "$label" -o name)
tar -czf "$out.tar.gz" "$out"
echo "saved $out.tar.gz"
```

*collect-logs.sh saves the current and previous logs of every matching pod into one archive. Run it as ./collect-logs.sh food-prod app=orders-api.*

```plaintext
saved logs-20261128-204102.tar.gz
```

> 💡 **What changed**
> 
> Laksh used the same cluster and the same command. The difference was one question asked first: has this container restarted? If yes, the evidence is in the previous run, and plain oc logs will happily show a clean startup while customers fail to pay.

The missing secret was added to the release the next morning, and the team added `oc logs -p` to the first page of the on call runbook. Payment success was back at 99% by 8:48 PM.

---

## 8. Common Myths

**✅ Pros**

- Reality: oc logs only shows stdout and stderr, so apps should log to the console in containers.
- Reality: logs vanish with the pod, so a cluster log store is needed for history.
- Reality: deployment/name reads one pod; use -l with --prefix to see them all.
- Reality: clean current logs on a restarting pod usually mean you need -p.

**❌ Cons**

- Myth: oc logs shows every file the app writes inside the container.
- Myth: logs stay on the cluster forever once they are written.
- Myth: oc logs on a deployment shows logs from every pod.
- Myth: if oc logs looks clean, the app is healthy.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading current logs of a restarting pod | You see a clean startup, not the crash | Check RESTARTS, then use oc logs -p |
| Running oc logs -f with no --tail | Thousands of old lines scroll past before new ones | Add --tail=100 or --since=5m |
| Trusting deployment/name for all pods | The one broken pod is never read | Use -l app=name --prefix |
| Forgetting -c in sidecar pods | You read the proxy logs and miss the app | Name the container with -c or use --all-containers |
| Waiting to collect logs after a rollback | Old pods are deleted with their logs | Save logs first, then roll back |
| Logging to files inside the container | oc logs and the log collector see nothing | Log to stdout and stderr |

---

## 10. Interview Questions on This Topic

Log questions come up in almost every OpenShift or Kubernetes interview, usually as a troubleshooting scenario.

| Question | What a strong answer includes |
|---|---|
| A pod is in CrashLoopBackOff. How do you find out why? | oc logs -p for the crashed run, oc describe pod for exit code and reason, events |
| Where are container logs stored? | CRI-O writes them to files on the node, the kubelet serves them, rotation and one previous run |
| How do you see logs from all replicas? | -l with a label selector, --prefix, --max-log-requests when following |
| How do you see an OpenShift build log? | oc logs bc/name or build/name, --version for an older build |
| Logs are gone after the pod was deleted. What should exist? | A cluster log collector and store, such as OpenShift Logging with LokiStack |

#### A weak answer and a strong one

> I run oc logs on the pod and read the error.

> First I run oc get pods to check the restart count. If it is above zero, I read oc logs -p, because the current container has just started and will look clean. Then oc describe pod tells me whether it was an app error, an OOMKill with exit code 137 or a failed probe. If I need every replica, I use -l with --prefix. During a payment incident I found a missing config key this way in a few minutes.

The second answer shows the order of checks, explains why the previous run matters and ends with a real example. That is what separates someone who has been on call from someone who has only read the help text.

---

## 11. Try This Today

You can practise every command here for free on the Developer Sandbox for Red Hat OpenShift, or on OpenShift Local on your own machine. Plan about 20 minutes.

- **Create a crashing app:** `oc create deployment crashy --image=registry.access.redhat.com/ubi9/ubi-minimal -- sh -c 'echo starting; sleep 20; echo boom; exit 1'`
- **Watch it restart:** `oc get pods -w` until RESTARTS reaches 2, then press Ctrl+C.
- **Compare the runs:** run `oc logs deployment/crashy` and then `oc logs deployment/crashy -p`, and note which one shows *boom*.
- **Try the flags:** `--timestamps`, `--tail=1` and `-l app=crashy --prefix`, then `oc describe pod` to find the exit code.
- **Clean up:** `oc delete deployment crashy`.

---

## 12. Key Takeaways

- oc logs prints what a container wrote to stdout and stderr; it never changes anything.
- Logs are files on the node, rotated by size, and they disappear with the pod.
- Check the restart count first; a restarted container needs oc logs -p.
- Use -l with --prefix for every replica, -c for sidecars, and --tail or --since to keep output short.
- oc logs also reads OpenShift builds through bc/NAME and build/NAME.
- Next up is **oc exec**, which lets you run commands inside a running container when the logs alone are not enough.
