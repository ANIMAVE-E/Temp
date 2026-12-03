# Container Logs

*Monitoring & Logging › Monitoring in Kubernetes & Docker*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-container-logs

Ishaan was the only SRE on shift at a food delivery startup in Hyderabad on a Friday evening. At 8:14 PM the team shipped version 3.8 of the orders service to the EKS cluster. Two minutes later the six order pods went into `CrashLoopBackOff`, right in the middle of the dinner rush. Customers could browse menus but could not place an order.

Ishaan did what most people do under pressure. A quick `kubectl rollout undo` brought back version 3.7, and orders started flowing again at 8:36 PM. Twenty two minutes, about 3,100 failed orders and close to ₹9 lakh in lost order value. The real pain came the next morning. The postmortem asked one simple question: why did 3.8 crash? Nobody could answer. The rollback had deleted the broken pods, and their logs had disappeared with them. Two engineers spent three hours rebuilding the release in staging just to see the error message again.

The error turned out to be one line: a renamed environment variable. That line had existed for twenty two minutes and then vanished. This lesson is about making sure that never happens to you.

![Map of this topic. A black header node reads Container Logs and points to six parts. stdout and stderr, how containers log. Rotation and drivers, stop disks filling up. Where logs live, files on the node. Shipping with Fluent Bit, logs that survive pods. Reading logs with docker logs and kubectl logs. Interview questions, what they really ask.](../images/monitoring-logging-container-logs/1796023811685-904978320.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Container Logs Actually Are

> 💡 **In one line**
> 
> Container logs are whatever a containerised process writes to its standard output and standard error streams, which the container runtime captures, stores in a file on the host and serves back through commands like docker logs and kubectl logs.

The key idea is that a container does not manage its own log files. The app simply prints. `stdout` is for normal output and `stderr` is for errors, and the runtime takes both streams and writes them somewhere. This is one of the rules of the Twelve Factor App approach: treat logs as a stream of events, not as files the app owns.

Popular images already follow this rule. The official nginx image links `/var/log/nginx/access.log` to `/dev/stdout` and `error.log` to `/dev/stderr`, so nginx thinks it writes files while the runtime actually receives a stream.

> **Note**
> 
> If your app writes to /app/logs/server.log inside the container, docker logs and kubectl logs will show nothing useful. The file also disappears when the container is removed.

---

## 2. Where the Logs Live on Disk

Captured logs are plain files on the host. Where they sit depends on what runs the container.

| Setup | Who writes the file | Path on the host |
|---|---|---|
| Docker Engine, json-file driver | dockerd | /var/lib/docker/containers/<id>/<id>-json.log |
| Kubernetes with containerd or CRI-O | containerd or CRI-O | /var/log/pods/<namespace>_<pod>_<uid>/<container>/0.log |
| Kubernetes convenience links | kubelet | /var/log/containers/<pod>_<namespace>_<container>-<id>.log |

Kubernetes has not used Docker log drivers since dockershim was removed in version 1.24. The runtime writes each line in the CRI log format: a timestamp, the stream, a tag (`F` for a full line, `P` for a partial one) and the message. On a worker node you can look at the raw file directly.

```bash
sudo tail -n 2 /var/log/pods/orders_orders-7d9f8b6c5d-x2kqp_*/orders/0.log
```

```plaintext
2026-11-30T14:31:02.418211Z stdout F {"time":"2026-11-30T14:31:02.418Z","level":"info","msg":"starting orders-service","version":"3.8.0"}
2026-11-30T14:31:02.533907Z stderr F {"time":"2026-11-30T14:31:02.533Z","level":"fatal","msg":"missing env REDIS_URL"}
```

*Sample from an EKS worker node. Your pod names and timestamps will differ.*

![How a log line travels on a Kubernetes node, top to bottom. The app process writes to stdout and stderr. The containerd shim captures both streams. They land in a log file on the node under /var/log/pods, highlighted in yellow. Two readers use that file: the kubelet, which reads the file on request, and the Fluent Bit agent, which tails the same file. The kubelet path leads to kubectl logs, shown in grey, which is gone when the pod goes. The Fluent Bit path leads to the central store, Loki, which keeps logs for 30 days.](../images/monitoring-logging-container-logs/1796023819991-389263408.png)

*kubectl logs only reads a file on the node. Only a shipping agent gets the line off the node.*

This picture explains Ishaan's missing logs. The file lives in a folder named after the pod. When the pod is deleted, the kubelet cleans that folder up, and kubectl logs has nothing left to read.

---

## 3. Reading Logs with docker logs and kubectl logs

#### On a single Docker host

```bash
docker logs --tail 50 --since 10m -t orders-api
docker logs -f orders-api 2>&1 | grep -i error
docker inspect -f '{{.HostConfig.LogConfig.Type}} {{.LogPath}}' orders-api
```

*`--tail` limits lines, `--since` limits time, `-t` adds timestamps and `-f` follows new lines. docker logs replays stderr on stderr, so `2>&1` is needed before grep.*

```plaintext
json-file /var/lib/docker/containers/9b1e4c7a2f.../9b1e4c7a2f...-json.log
```

*Output of the docker inspect line on an Ubuntu 24.04 host with Docker defaults.*

#### In Kubernetes

```bash
kubectl get pods -n orders
kubectl logs -n orders orders-7d9f8b6c5d-x2kqp --previous --tail=20
kubectl logs -n orders -l app=orders --tail=5 --prefix
kubectl logs -n orders deploy/orders -c orders --since=15m --timestamps
```

```plaintext
NAME                      READY   STATUS             RESTARTS      AGE
orders-7d9f8b6c5d-x2kqp   0/1     CrashLoopBackOff   5 (41s ago)   4m12s

{"time":"2026-11-30T14:31:02.418Z","level":"info","msg":"starting orders-service","version":"3.8.0"}
{"time":"2026-11-30T14:31:02.533Z","level":"fatal","msg":"missing env REDIS_URL"}
```

*What Ishaan would have seen with --previous before the rollback.*

| Flag | What it does | When you need it |
|---|---|---|
| -f | Streams new lines as they arrive | Watching a deploy or a live issue |
| --previous, -p | Shows the last terminated instance of the container | After a crash or restart |
| -c name | Picks one container in a multi container pod | Pods with sidecars |
| --all-containers | Shows every container in the pod | Not sure which container failed |
| -l app=orders | Reads from all pods matching a label (10 lines each by default) | Spotting a pattern across replicas |
| --prefix | Adds pod and container name to each line | Together with -l |
| --since, --tail | Limits by time or by number of lines | Busy services with huge logs |

`--previous` only goes back one restart, and only while the pod object still exists. That is useful in the moment, but it is not a storage plan.

---

## 4. Rotation and Log Drivers

Logs that are never rotated will eventually fill the disk. Docker's default `json-file` driver has no size limit at all, so a chatty container can quietly write 40 GB and take the whole host down. The fix is one file, `/etc/docker/daemon.json`.

```json
{
  "log-driver": "local",
  "log-opts": {
    "max-size": "20m",
    "max-file": "5"
  }
}
```

*Use the compressed local driver and keep at most 5 files of 20 MB per container. Restart Docker afterwards; only newly created containers pick up the change.*

```bash
docker run -d --name api --log-driver local --log-opt max-size=10m --log-opt max-file=3 nginx:1.27
```

*Per container override, useful for one noisy service.*

| Driver | Where logs go | docker logs works? | Typical use |
|---|---|---|---|
| json-file | JSON file under /var/lib/docker/containers | Yes | Default; always set max-size |
| local | Compressed files, rotated by default | Yes | Better default for single hosts |
| journald | systemd journal | Yes | Hosts that already collect journald |
| fluentd | A Fluentd or Fluent Bit forward endpoint | Yes, through the dual logging cache | Shipping straight from Docker hosts |
| awslogs | Amazon CloudWatch Logs | Yes, through the dual logging cache | Docker on EC2 without an agent |
| none | Nowhere | No | Almost never |

In Kubernetes the kubelet rotates container logs itself. The defaults are `containerLogMaxSize: 10Mi` and `containerLogMaxFiles: 5`, which you can change in the kubelet configuration. On managed services like EKS you set this through the node group launch template or node configuration.

```yaml
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
containerLogMaxSize: 50Mi
containerLogMaxFiles: 3
```

---

## 5. Shipping Logs with Fluent Bit

Logs survive pod deletion only if something copies them off the node first. The standard pattern is a node level agent running as a **DaemonSet**, one pod per node, that tails every file in `/var/log/containers`. Fluent Bit is the common choice because it is small and fast; Fluentd, Vector, the OpenTelemetry Collector and Grafana Alloy do the same job.

```bash
helm repo add fluent https://fluent.github.io/helm-charts
helm upgrade --install fluent-bit fluent/fluent-bit -n logging --create-namespace
```

*The chart creates the DaemonSet, the service account and the RBAC the kubernetes filter needs.*

```yaml
pipeline:
  inputs:
    - name: tail
      path: /var/log/containers/*.log
      multiline.parser: cri, docker
      tag: kube.*
      mem_buf_limit: 50MB
      skip_long_lines: on
  filters:
    - name: kubernetes
      match: kube.*
      merge_log: on
      keep_log: off
  outputs:
    - name: loki
      match: kube.*
      host: loki-gateway.monitoring.svc.cluster.local
      port: 80
      labels: "job=fluent-bit, namespace=$kubernetes['namespace_name'], app=$kubernetes['labels']['app']"
      line_format: json
```

*Fluent Bit YAML config. tail reads the files, the cri parser splits each line, the kubernetes filter adds pod metadata and merge_log lifts JSON fields to the top level.*

![Fluent Bit pipeline in two rows and a final step. First row, left to right: the tail input reads /var/log/containers/*.log, then the CRI parser splits out time, stream and message. Second row: the kubernetes filter, highlighted in yellow, adds pod, namespace and labels, then the Loki output sends logs labelled with namespace and app. Below that, Grafana Explore, shown in black, lets you search them with LogQL.](../images/monitoring-logging-container-logs/1796023823789-414878360.png)

*Every line gets pod metadata before it leaves the node, so you can search by namespace and app later.*

Keep Loki labels few and stable, like namespace and app. Pod names change on every deploy, so they belong inside the log line, not in labels, or the index grows out of control.

---

## 6. Write Logs That Are Easy to Search

Plain text lines are fine for a human tailing one pod. Across 60 pods they are painful. Log one JSON object per event and every field becomes searchable.

```python
import json
import logging
import sys
from datetime import datetime, timezone


class JsonFormatter(logging.Formatter):
    def format(self, record):
        entry = {
            "time": datetime.now(timezone.utc).isoformat(timespec="milliseconds"),
            "level": record.levelname.lower(),
            "msg": record.getMessage(),
        }
        entry.update(getattr(record, "fields", {}))
        return json.dumps(entry, separators=(",", ":"))


handler = logging.StreamHandler(sys.stdout)
handler.setFormatter(JsonFormatter())
log = logging.getLogger("orders")
log.addHandler(handler)
log.setLevel(logging.INFO)

log.info("order placed", extra={"fields": {"order_id": "ORD-88213", "amount_inr": 412}})
```

*Standard library only. Logs go to stdout, one JSON object per line.*

```plaintext
{"time":"2026-11-30T14:40:11.207+00:00","level":"info","msg":"order placed","order_id":"ORD-88213","amount_inr":412}
```

Some legacy apps can only write to a file. For those, add a **sidecar** that shares a volume and streams the file to its own stdout. Since Kubernetes 1.33, native sidecars are stable: an init container with `restartPolicy: Always` starts first and keeps running beside the app.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: legacy-invoice
  labels:
    app: legacy-invoice
spec:
  volumes:
    - name: app-logs
      emptyDir: {}
  initContainers:
    - name: log-streamer
      image: busybox:1.37
      restartPolicy: Always
      command: ["sh", "-c", "tail -n+1 -F /logs/invoice.log"]
      volumeMounts:
        - name: app-logs
          mountPath: /logs
  containers:
    - name: invoice
      image: registry.example.com/invoice:2.4.1
      volumeMounts:
        - name: app-logs
          mountPath: /var/log/invoice
```

*Then kubectl logs legacy-invoice -c log-streamer shows the file as a stream, and Fluent Bit ships it like any other container.*

---

## 7. Ishaan's Incident, Replayed Properly

Three weeks later the same team had Fluent Bit shipping to Loki with 30 days of retention, and every service logged JSON. A bad release went out again, this time in the payments service. Here is how it went.

1. **Spot it:** `kubectl get pods -n payments` shows restarts climbing on four pods.
2. **Read the crash:** `kubectl logs -n payments -l app=payments --previous --tail=3 --prefix` shows a fatal line about a missing secret key.
3. **Roll back without fear:** `kubectl rollout undo deploy/payments -n payments`, because the logs are already in Loki.
4. **Confirm recovery:** `kubectl rollout status deploy/payments -n payments` reports success in 70 seconds.
5. **Write the postmortem:** query the deleted pods' logs in Grafana Explore the next morning.

```plaintext
{namespace="payments", app="payments"} | json | level="fatal"
```

*LogQL query in Grafana Explore.*

```plaintext
2026-12-21 21:07:42  {"level":"fatal","msg":"missing secret key RAZORPAY_KEY_ID","version":"5.2.0"}
2026-12-21 21:07:44  {"level":"fatal","msg":"missing secret key RAZORPAY_KEY_ID","version":"5.2.0"}
```

*Illustrative Grafana result, trimmed to the main fields. The pods are gone; their logs are not.*

> 💡 **What changed**
> 
> The outage lasted four minutes instead of twenty two, and the root cause took one query instead of three hours in staging. Ishaan did not get faster at typing. The logs simply outlived the pods that wrote them.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing logs to files inside the container | kubectl logs shows nothing and the file dies with the container | Log to stdout and stderr, or stream the file with a sidecar |
| Leaving json-file without max-size | One noisy container fills the host disk | Set max-size and max-file, or use the local driver |
| Forgetting --previous | You read the fresh container, not the one that crashed | Use kubectl logs --previous after any restart |
| Treating node files as storage | Pod deletion, eviction or node scale down wipes them | Ship logs with a DaemonSet agent to a central store |
| Python print() without unbuffered output | Lines appear late or are lost when the process dies | Set PYTHONUNBUFFERED=1 or use the logging module |
| Pod name as a Loki label | Label cardinality explodes and queries slow down | Keep labels to namespace and app; put pod in the line |

---

## 9. Common Myths

**✅ Pros**

- Reality: node files are temporary and vanish with the pod, so central shipping is what makes logs durable.
- Reality: --previous shows only the last terminated instance, and only while the pod still exists.
- Reality: Docker's json-file driver keeps growing until you set max-size.
- Reality: Kubernetes ignores Docker log drivers; containerd or CRI-O writes the files and the kubelet rotates them.

**❌ Cons**

- Myth: Kubernetes keeps container logs safely for you.
- Myth: kubectl logs --previous can show any old crash.
- Myth: Docker rotates container logs by default.
- Myth: setting a log driver in daemon.json changes how Kubernetes pods log.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where do container logs come from? | stdout and stderr captured by the runtime and written to files on the host |
| How do you see logs of a crashed pod? | kubectl logs --previous, and the central store if the pod is gone |
| Why did a Docker host run out of disk? | json-file has no default limit; set max-size and max-file or use local |
| How do you collect logs in Kubernetes? | Node agent DaemonSet such as Fluent Bit tailing /var/log/containers, enriched with pod metadata |
| App only writes to a file. What now? | Shared emptyDir plus a sidecar that streams the file to stdout |

#### A weak answer and a strong one

> I would run kubectl logs on the pod and check the error.

> I would run kubectl logs with --previous, because the current container is a fresh restart. If the pod is already deleted, the node file is gone too, so I would query the central store. In my last team Fluent Bit ran as a DaemonSet, added namespace and app labels, and sent JSON logs to Loki with 30 days of retention, so a rollback never cost us the evidence.

The strong answer knows the limits of kubectl logs and shows a real pipeline. Interviewers often follow up with "and if the pod was evicted?", and this candidate has already answered it.

---

## 11. Try This Today

Use kind (Kubernetes in Docker) on your laptop. It is free and takes about 15 minutes.

```bash
kind create cluster --name logs-lab
kubectl run crashy --image=busybox:1.37 --restart=Always --command -- sh -c 'echo starting; sleep 5; echo "boom: config missing" >&2; exit 1'
kubectl get pod crashy -w
kubectl logs crashy --previous
kubectl delete pod crashy
kubectl logs crashy --previous
```

- **Step 1:** watch the restart count climb, then read the crash with `--previous`.
- **Step 2:** delete the pod and run the last command again. You get *pods "crashy" not found*. That is Ishaan's Friday in two seconds.
- **Step 3:** compare with plain Docker: `docker run --name crash2 busybox:1.37 sh -c 'echo hello; exit 1'`, then `docker logs crash2`. A stopped container keeps its logs until `docker rm`.
- **Step 4:** run `docker exec logs-lab-control-plane ls /var/log/pods` to see the real folders on the kind node.

---

## 12. Key Takeaways

- Containers log to stdout and stderr; the runtime captures both and writes files on the host.
- kubectl logs reads those node files, and --previous shows the last crashed instance only.
- When a pod is deleted or evicted, its node logs go with it.
- Set max-size and max-file for Docker, and know the kubelet rotates at 10Mi with 5 files by default.
- A DaemonSet agent like Fluent Bit ships logs to a central store so they outlive pods.
- Log JSON, keep central store labels low cardinality, and use a sidecar for apps that only write files.
- Next up is **Resource Utilization**, which shows how to measure CPU and memory use of containers and pods and size requests and limits with real numbers.
