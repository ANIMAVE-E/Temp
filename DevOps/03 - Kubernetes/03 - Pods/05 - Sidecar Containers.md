# Sidecar Containers

*Kubernetes › Pods*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-sidecar-containers

Samar was an SRE at an edtech company in Hyderabad. Every night at 1:30 AM a Kubernetes CronJob called `report-mailer` built progress reports for about 1.2 lakh students and emailed them to parents. The app was old and wrote its logs to a file, so a teammate had added a Fluent Bit container next to it in the same Pod to ship those logs to OpenSearch.

On a Monday morning the support inbox had 340 angry emails. No reports had gone out for two nights. Samar found the Job from Saturday still showing `1/2 Running`. The report container had finished in 22 minutes and exited cleanly, but Fluent Bit was built to run forever, so the Pod never completed. The CronJob had `concurrencyPolicy: Forbid`, so Kubernetes skipped every new run while the old one was "still running". Worse, the first few seconds of each run's logs were missing, because the app sometimes started before Fluent Bit was ready.

Both problems come from the same thing: treating a helper container like a normal app container. Kubernetes now has a proper answer for this, called native sidecar containers, and this lesson shows how Samar used it.

![Map of this topic. A black header node, Sidecar Containers, points to a dashed box with six parts. What a sidecar is, a helper beside the app. Classic sidecars, three painful problems. Native sidecars, restartPolicy: Always. Building one, a Fluent Bit log shipper. Common uses, proxies, agents and reloaders. Interview questions, what they really ask.](../images/kubernetes-sidecar-containers/1796028299228-870074147.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Sidecar Container Is

> 💡 **In one line**
> 
> A sidecar container is a helper container that runs in the same Pod as the main app for the app's whole life, sharing its network and volumes, to add a feature like log shipping or a proxy without changing the app's code.

Containers in one Pod share a network namespace, so they reach each other on `localhost`, and they can mount the same volumes. That makes a sidecar ideal for jobs the app should not care about: shipping logs, encrypting traffic, refreshing secrets or reloading config.

The difference from the last lesson is simple. An init container does a job and exits before the app starts. A sidecar starts before or with the app and **keeps running** beside it.

![Layout of Samar's Pod. A black node, One Pod with one IP and shared volumes, contains two containers. The report-mailer app container, in white, writes /var/log/app/run.log. The log-shipper sidecar, in yellow, runs Fluent Bit and tails the file. Both containers point to an emptyDir volume mounted in both. The sidecar also sends logs to OpenSearch, where they are searchable centrally.](../images/kubernetes-sidecar-containers/1796028300694-629606389.png)

*The app writes a file. The sidecar reads the same file through a shared volume and ships it out.*

---

## 2. Classic Sidecars and Their Three Problems

For years, a sidecar was just a second entry under `spec.containers`. Kubernetes saw no difference between it and the app. That caused three well known problems.

| Problem | What happens | Samar's symptom |
|---|---|---|
| No start order | App and helper start together in any order | First seconds of logs lost before Fluent Bit was ready |
| Jobs never finish | The Pod completes only when all containers exit | Job stuck at 1/2 Running for two days |
| No stop order | All containers get SIGTERM at the same time | Last log lines lost if the shipper exits first |

Teams used workarounds: a `postStart` hook that sleeps, a shared file the app touches so the sidecar knows when to quit, or a wrapper script that kills the helper. They all worked a little and broke in odd ways.

---

## 3. Native Sidecars: restartPolicy Always on an Init Container

Kubernetes fixed this by giving init containers a new field. If an entry under `spec.initContainers` sets `restartPolicy: Always`, it becomes a **native sidecar**. The feature arrived as alpha in 1.28, became beta and on by default in 1.29, and has been stable since 1.33.

![Lifecycle of a native sidecar in a Job, in two rows. First row: the sidecar starts first, an init container with restartPolicy Always, shown in yellow. Its startup probe passes, meaning Fluent Bit is healthy. Then the main container runs the report job. Second row: the main container exits 0 because the work is finished. The sidecar then stops, getting SIGTERM after the main container, shown in yellow. Finally the Job is Complete and the Pod Succeeded, shown in black.](../images/kubernetes-sidecar-containers/1796028301735-128551408.png)

*A native sidecar starts before the app and stops after it, and it no longer blocks a Job from completing.*

- **Start order:** it starts in its place in the init list. The kubelet moves on once it has started, and if it has a `startupProbe`, only after that probe passes.
- **Keeps running:** unlike a classic init container, it does not need to exit. If it crashes, the kubelet restarts it, whatever the Pod's own restartPolicy.
- **Probes and hooks:** it can have startup, readiness and liveness probes and lifecycle hooks, which classic init containers cannot.
- **Stop order:** when the Pod shuts down, sidecars get SIGTERM only after the main containers have stopped, in the reverse of their declared order.
- **Jobs complete:** a Job's Pod succeeds when the main containers finish. Sidecars are then stopped and do not hold the Job open.

---

## 4. Building Samar's Log Shipper

First, the Fluent Bit config as a ConfigMap. It tails the app's log file, exposes a health endpoint on port 2020 and sends records to OpenSearch.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: fluent-bit-config
  namespace: reports
data:
  fluent-bit.conf: |
    [SERVICE]
        Flush         2
        Grace         10
        HTTP_Server   On
        HTTP_Listen   0.0.0.0
        HTTP_Port     2020
        Health_Check  On

    [INPUT]
        Name          tail
        Path          /var/log/app/*.log
        Tag           reports.*

    [OUTPUT]
        Name          opensearch
        Match         reports.*
        Host          opensearch.logging.svc.cluster.local
        Port          9200
        Index         report-mailer
        Suppress_Type_Name On
```

*Grace 10 gives Fluent Bit ten seconds to flush buffered records after SIGTERM.*

Now the CronJob. Look closely at where the sidecar lives: under `initContainers`, with its own `restartPolicy: Always`.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: report-mailer
  namespace: reports
spec:
  schedule: "30 1 * * *"
  timeZone: Asia/Kolkata
  concurrencyPolicy: Forbid
  jobTemplate:
    spec:
      backoffLimit: 2
      template:
        spec:
          restartPolicy: Never
          initContainers:
            - name: log-shipper
              image: fluent/fluent-bit:3.2
              restartPolicy: Always
              startupProbe:
                httpGet:
                  path: /api/v1/health
                  port: 2020
                periodSeconds: 2
                failureThreshold: 15
              resources:
                requests:
                  cpu: 50m
                  memory: 64Mi
                limits:
                  memory: 128Mi
              volumeMounts:
                - name: app-logs
                  mountPath: /var/log/app
                  readOnly: true
                - name: fb-config
                  mountPath: /fluent-bit/etc/
          containers:
            - name: report-mailer
              image: registry.example.in/report-mailer:5.3.1
              args:
                - --date=yesterday
                - --log-file=/var/log/app/run.log
              volumeMounts:
                - name: app-logs
                  mountPath: /var/log/app
          volumes:
            - name: app-logs
              emptyDir: {}
            - name: fb-config
              configMap:
                name: fluent-bit-config
```

*The Pod restartPolicy stays Never for the Job. The container level restartPolicy: Always is what makes log-shipper a sidecar.*

- **restartPolicy: Always on the container:** the one line that turns an init container into a native sidecar.
- **startupProbe:** the app does not start until Fluent Bit reports healthy, so no early log lines are lost. Fifteen tries every two seconds gives it 30 seconds.
- **readOnly mount:** the shipper only reads logs, so it cannot damage them.
- **timeZone:** runs at 1:30 AM India time, not UTC, which caught the team out before.

---

## 5. Watching It Run

Trigger a run by hand instead of waiting for 1:30 AM, then watch the Pod. These outputs are from a kind cluster on Kubernetes 1.34; names and timings will differ on yours.

```bash
kubectl create job report-test --from=cronjob/report-mailer -n reports
kubectl get pods -n reports -l job-name=report-test -w
```

```plaintext
NAME                READY   STATUS            RESTARTS   AGE
report-test-k8x2p   0/2     Init:0/1          0          1s
report-test-k8x2p   1/2     PodInitializing   0          4s
report-test-k8x2p   2/2     Running           0          5s
report-test-k8x2p   0/2     Completed         0          23m
```

READY counts the sidecar too, so a healthy Pod shows `2/2`. When the report finishes, the sidecar is stopped and the Pod reaches `Completed`. The Job now finishes properly.

```bash
kubectl get job report-test -n reports
kubectl logs job/report-test -n reports -c log-shipper --tail=3
```

```plaintext
NAME          STATUS     COMPLETIONS   DURATION   AGE
report-test   Complete   1/1           23m        24m
[2026/11/30 02:08:41] [ info] [output:opensearch:opensearch.0] thread worker #0 stopping...
[2026/11/30 02:08:41] [ info] [output:opensearch:opensearch.0] thread worker #0 stopped
[2026/11/30 02:08:41] [ info] [engine] service has stopped (0 pending tasks)
```

The shipper's last lines show a clean stop with zero pending tasks, which means every log record was flushed before the Pod ended. To confirm a container really is a native sidecar, read its restartPolicy from the spec.

```bash
kubectl get cronjob report-mailer -n reports \
  -o jsonpath='{.spec.jobTemplate.spec.template.spec.initContainers[0].restartPolicy}{"\n"}'
```

```plaintext
Always
```

---

## 6. Where Sidecars Show Up in Real Clusters

| Sidecar | What it does | Example tool |
|---|---|---|
| Log shipper | Reads log files the app writes and forwards them | Fluent Bit, Vector |
| Service mesh proxy | Handles mTLS, retries and traffic rules for the app | Envoy in Istio, linkerd2-proxy |
| Database proxy | Opens an authenticated tunnel to a managed database | Cloud SQL Auth Proxy |
| Secrets agent | Fetches and renews secrets into a shared volume | Vault Agent |
| Config reloader | Watches a ConfigMap and tells the app to reload | configmap-reload style tools |

> 💡 **Init, sidecar or app container?**
> 
> Ask two questions. Does it need to finish before the app starts? Then it is a classic init container. Does it support the app for the app's whole life without being the app's main job? Then it is a native sidecar. Everything else is a regular app container.

> **Note**
> 
> Sidecar resources add up with the app's. A 64Mi sidecar on 200 replicas is 12.5 GiB of requests across the cluster. Size sidecars carefully, because they multiply with every Pod.

---

## 7. Samar's Night, Replayed Properly

1. **Spot the stuck Job:** `kubectl get jobs -n reports` shows Saturday's Job still running after more than 50 hours.
2. **Unblock tonight:** delete the stuck Job so the CronJob can schedule again.
3. **Move the helper:** shift Fluent Bit from `containers` to `initContainers` with `restartPolicy: Always`.
4. **Add a startup probe:** the app waits for the shipper's health endpoint, so no log lines are lost.
5. **Test by hand:** `kubectl create job --from=cronjob/report-mailer` and confirm the Job reaches Complete.
6. **Resend the backlog:** run the report for the two missed dates with `--date`, and let support know.

That night the Job finished in 23 minutes, Fluent Bit flushed its last records, and all 1.2 lakh reports went out by 2 AM. The run log in OpenSearch started at the very first line.

---

## 8. Common Myths

**✅ Pros**

- Reality: native sidecars are declared under initContainers with restartPolicy: Always.
- Reality: native sidecars let Jobs complete once the main containers exit.
- Reality: native sidecars can use startup, readiness and liveness probes.
- Reality: a sidecar runs in the same Pod and shares its network and volumes, so one sidecar per Pod is normal.

**❌ Cons**

- Myth: a sidecar is a special top level field called sidecarContainers.
- Myth: any Job with a helper container will hang forever.
- Myth: containers under initContainers can never have probes.
- Myth: one sidecar in its own Pod can serve every app on the node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting the helper under containers in a Job | The Job never completes | Make it a native sidecar in initContainers |
| Setting restartPolicy: Always on the Pod of a Job | The API rejects it; Jobs allow only Never or OnFailure | Set restartPolicy: Always on the sidecar container only |
| No startupProbe on the sidecar | The app starts before the helper is ready | Add a startupProbe on a real health endpoint |
| Listing the sidecar after init steps that need it | Those earlier init containers run without the helper, for example with no proxy | Order sidecars before the init steps that need them |
| Ignoring sidecar resources | Requests multiply across hundreds of Pods | Set small, measured requests and memory limits |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a sidecar container? | Helper in the same Pod, shares network and volumes, runs for the app's life |
| How do you declare a native sidecar? | An initContainers entry with restartPolicy: Always, stable since 1.33 |
| Why did Jobs hang with sidecars before? | The Pod completes only when all regular containers exit |
| How is shutdown ordered? | Main containers stop first, then sidecars in reverse order |
| Sidecar or init container? | Must finish first means init; must keep running means sidecar |

#### A weak answer and a strong one

> A sidecar is a second container in the Pod that helps the main container, like for logging.

> A sidecar is a helper that shares the Pod's network and volumes and lives as long as the app. Classic sidecars had no start or stop order and kept Jobs running forever. Since Kubernetes 1.29 I declare them as init containers with restartPolicy: Always, add a startupProbe, and the kubelet starts them first and stops them last. That fixed a nightly CronJob of ours that hung for two days because Fluent Bit never exited.

The strong answer names the old problems, the exact field that fixes them and a real incident, which is exactly what interviewers want to hear.

---

## 11. Try This Today

Free on any laptop with Docker, in about 20 minutes.

- **Create a cluster:** `kind create cluster --name lab` (kind uses a recent Kubernetes, so native sidecars are on).
- **Write a Job:** with a main container `busybox:1.36` running `sh -c 'for i in 1 2 3 4 5; do echo line $i >> /logs/app.log; sleep 2; done'`, and a helper `busybox:1.36` running `tail -F /logs/app.log`, both mounting an emptyDir at `/logs`.
- **See the hang:** put the helper under `containers` and watch the Job stay Running after ten seconds.
- **Fix it:** move the helper to `initContainers` with `restartPolicy: Always` and watch the Job reach Complete.
- **Read both logs:** `kubectl logs job/NAME -c HELPER` shows the five lines the sidecar tailed.

---

## 12. Key Takeaways

- A sidecar is a helper container that shares the Pod's network and volumes and runs for the app's whole life.
- Classic sidecars under containers had no start order, no stop order and kept Jobs running.
- A native sidecar is an init container with `restartPolicy: Always`, stable since Kubernetes 1.33.
- Native sidecars start before the app, can use probes, stop after the app and let Jobs complete.
- Sidecar resources multiply across replicas, so size them carefully.
- Next up is **Ephemeral Containers**, which shows how to attach a temporary debugging container to a running Pod without restarting it.
