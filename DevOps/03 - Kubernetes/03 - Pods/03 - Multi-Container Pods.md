# Multi-Container Pods

*Kubernetes › Pods*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-multi-container-pods

Esha was a platform engineer at an edtech company in Chennai that ran online exams for about 3 lakh school students. The results API was an old Java service that wrote its logs to a file, `/var/log/app/results.log`, instead of to the terminal. On Kubernetes that file lived inside the container, so every time a pod restarted, its logs vanished. When three parents disputed their children's marks, the audit team asked for the logs of those requests. There were none.

Esha's first fix was a second container in the same pod, a log shipper that read the file and sent it to Amazon CloudWatch. It worked well for the API. Then Esha copied the same idea into the nightly report card Job, and things went badly wrong. The report finished in 11 minutes, but the Job never completed. The log shipper kept running, the pod sat there for six hours, and the CronJob, set to never overlap, skipped the next two nights. Report cards for 40,000 students went out three days late.

Both problems came down to one topic: how several containers live together inside one pod.

![Map of this topic. At the top is Multi-Container Pods. Below it are six parts: when to combine, coupled helpers only. What they share, localhost and volumes. Four patterns, sidecar to adapter. kubectl with -c, logs and exec per container. Native sidecars, Esha's stuck report Job. And interview questions, what they really ask.](../images/kubernetes-multi-container-pods/1796028423514-337982967.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Multi-Container Pod Is

> 💡 **In one line**
> 
> A multi-container pod is a pod that runs a main application container plus one or more helper containers that must live on the same node, share the same network and volumes, and start and stop with the app.

Most pods hold one container, and that should stay your default. You add a second container only when a helper is so tightly bound to the app that running it anywhere else makes no sense: it reads the app's files, it proxies the app's traffic on localhost, or it translates the app's output. The helper is packaged as its own image, so the app team and the platform team can update them separately.

> One pod, one app. Extra containers are helpers for that app, never a second app.

---

## 2. When Containers Belong in the Same Pod

| Question | If yes | If no |
|---|---|---|
| Does the helper need the app's files? | Same pod, shared volume | Separate pods |
| Does it talk to the app only over localhost? | Same pod | Separate pods with a Service |
| Must it scale exactly with the app? | Same pod | Separate Deployment |
| Could it run on a different node? | Separate pods | Same pod |
| Is it a different product or team service? | Separate pods, always | Check the questions above |

A web app and its database fail almost every test: they scale differently, store data differently and can run on different nodes. They belong in separate pods. A web app and the log shipper reading its log folder pass every test.

---

## 3. What Containers in a Pod Share

- **Network:** one IP and one port space. The app listens on 8080 and the helper reaches it at `localhost:8080`. Two containers cannot bind the same port.
- **Volumes:** a volume declared once under `spec.volumes` can be mounted by any container, even at different paths. An `emptyDir` is created empty when the pod starts and deleted when the pod is removed.
- **Process namespace, optional:** with `shareProcessNamespace: true` containers can see and signal each other's processes. It is off by default.
- **Not shared:** each container keeps its own image filesystem, environment variables, CPU and memory limits, probes and restart count.

![Log shipping inside one pod, from top to bottom. The pod results-api, in black, has one IP and one shared volume. The app container writes results.log. The file lands in an emptyDir volume mounted at /var/log/app, in yellow. The Fluent Bit sidecar tails the same file. It sends the lines to CloudWatch Logs, in black, where they are kept after the pod dies.](../images/kubernetes-multi-container-pods/1796028424543-652959267.png)

*The shared emptyDir is the bridge between the app and its log shipper.*

---

## 4. The Four Classic Patterns

| Pattern | What the helper does | Real example |
|---|---|---|
| Sidecar | Adds a feature next to the app without changing it | Fluent Bit shipping log files; an Envoy proxy injected by Istio |
| Ambassador | Proxies outbound calls so the app only talks to localhost | A local proxy that hides a Redis cluster behind localhost:6379 |
| Adapter | Converts the app's output into a standard format | nginx-prometheus-exporter turning stub_status into Prometheus metrics |
| Init container | Runs to completion before the app starts | Waiting for a database or running a schema migration |

Ambassadors and adapters are really sidecars with a specific job. Service meshes such as Istio and Linkerd made the sidecar pattern famous by injecting a proxy container into every pod, although Istio also offers an ambient mode that avoids per pod proxies. Init containers get their own topic next, but one special kind of init container matters here, as Esha found out.

---

## 5. Building the Log Shipper Sidecar

Here is the pod Esha built for the results API. In production it sits inside a Deployment template; the bare pod keeps the example short.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: fluent-bit-config
data:
  fluent-bit.conf: |
    [INPUT]
        Name   tail
        Path   /var/log/app/*.log
        Tag    results

    [OUTPUT]
        Name              cloudwatch_logs
        Match             results
        region            ap-south-1
        log_group_name    /edtech/results-api
        log_stream_prefix pod-
        auto_create_group true
```

*configmap.yaml: tail every log file in the shared folder and send it to CloudWatch Logs in Mumbai.*

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: results-api
  annotations:
    kubectl.kubernetes.io/default-container: results-api
spec:
  serviceAccountName: results-logs
  containers:
    - name: results-api
      image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api:7.3.0
      ports:
        - containerPort: 8080
      volumeMounts:
        - name: app-logs
          mountPath: /var/log/app
      resources:
        requests:
          cpu: 500m
          memory: 768Mi
    - name: log-shipper
      image: fluent/fluent-bit:4.0
      volumeMounts:
        - name: app-logs
          mountPath: /var/log/app
          readOnly: true
        - name: fluent-bit-config
          mountPath: /fluent-bit/etc/
      resources:
        requests:
          cpu: 50m
          memory: 64Mi
  volumes:
    - name: app-logs
      emptyDir: {}
    - name: fluent-bit-config
      configMap:
        name: fluent-bit-config
```

*pod.yaml: two containers, one shared emptyDir. The shipper mounts it read only.*

- **default-container annotation:** makes `kubectl logs` and `exec` pick the app when you leave out `-c`.
- **serviceAccountName:** the AWS permission to write logs comes from this service account through EKS Pod Identity or IRSA, not from keys in the pod.
- **readOnly: true:** the shipper can read the logs but never change them.
- **resources:** the scheduler adds up the requests of all containers, so this pod needs 550m CPU and 832Mi memory on one node.

---

## 6. Working With Several Containers in kubectl

```bash
kubectl get pod results-api
kubectl get pod results-api -o jsonpath='{.spec.containers[*].name}{"\n"}'
kubectl logs results-api -c log-shipper --tail=3
kubectl exec -it results-api -c results-api -- sh
```

*`-c` picks the container. Without it, kubectl uses the default container.*

On the EKS cluster the output looks like this; your timestamps will differ.

```plaintext
NAME          READY   STATUS    RESTARTS   AGE
results-api   2/2     Running   0          5m12s
results-api log-shipper
[2026/11/30 09:12:41] [ info] [input:tail:tail.0] inotify_fs_add(): inode=2621447 watch_fd=1 name=/var/log/app/results.log
[2026/11/30 09:12:41] [ info] [output:cloudwatch_logs:cloudwatch_logs.0] Creating log stream pod-results in log group /edtech/results-api
[2026/11/30 09:12:42] [ info] [output:cloudwatch_logs:cloudwatch_logs.0] Created log stream pod-results
```

`READY 2/2` means both containers are ready. A pod is Ready only when every container passes its readiness check, so a broken sidecar can take the whole pod out of a Service. Use `kubectl logs results-api --all-containers` to read every container at once.

---

## 7. Native Sidecars and Esha's Stuck Job

A Job pod is done when all its containers exit. A log shipper is built to run forever, so the report container finished while the shipper kept the pod alive. That is what Esha saw at 5 AM:

```plaintext
NAME                          READY   STATUS     RESTARTS   AGE
report-cards-29933280-7xkq2   1/2     NotReady   0          6h12m
NAME                    STATUS    COMPLETIONS   DURATION   AGE
report-cards-29933280   Running   0/1           6h12m      6h12m
```

*Output of `kubectl get pods` and `kubectl get jobs`: the report is finished, the Job is not.*

Kubernetes now solves this with **native sidecars**, stable since version 1.33. You declare the helper under `initContainers` with `restartPolicy: Always`. Kubernetes starts it before the main containers, keeps it running alongside them, restarts it if it crashes, and stops it after the main containers exit.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: report-cards
spec:
  backoffLimit: 2
  template:
    spec:
      serviceAccountName: results-logs
      restartPolicy: Never
      initContainers:
        - name: log-shipper
          image: fluent/fluent-bit:4.0
          restartPolicy: Always
          volumeMounts:
            - name: app-logs
              mountPath: /var/log/app
              readOnly: true
            - name: fluent-bit-config
              mountPath: /fluent-bit/etc/
      containers:
        - name: report
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/report-cards:3.1.0
          volumeMounts:
            - name: app-logs
              mountPath: /var/log/app
      volumes:
        - name: app-logs
          emptyDir: {}
        - name: fluent-bit-config
          configMap:
            name: fluent-bit-config
```

*job.yaml: the same spec the report-cards CronJob uses as its jobTemplate, shown as a plain Job. The shipper is an init container with restartPolicy Always, which makes it a native sidecar.*

![Native sidecar in a Job, in two rows. First row: the sidecar starts first, as an init container with restartPolicy Always, in yellow. The main container runs and builds report cards. The main container exits with code 0 when the work is finished. Second row: the kubelet stops the sidecar with SIGTERM after the main container exits, in yellow. The pod reaches Succeeded and the Job is marked Complete, in black.](../images/kubernetes-multi-container-pods/1796028425486-68503722.png)

*A native sidecar starts before the app and stops after it, so Jobs can finish.*

1. Esha moved the shipper from `containers` to `initContainers` and added `restartPolicy: Always`.
2. Esha made the same change in the results API Deployment, so its shipper now starts first and catches the very first log line.
3. Esha ran the Job once by hand with `kubectl create job report-test --from=cronjob/report-cards`.
4. It finished in 11 minutes, the pod showed `Completed`, and every log line was already in CloudWatch.

```plaintext
NAME                          READY   STATUS      RESTARTS   AGE
report-cards-29934720-m2v8d   0/2     Completed   0          14m
NAME                    STATUS     COMPLETIONS   DURATION   AGE
report-cards-29934720   Complete   1/1           11m        14m
```

*The next night's run, from the same two commands.*

The next night the report cards went out at 2:15 AM, and when another parent raised a dispute a week later, the exact request log was in CloudWatch within seconds.

> 💡 **What changed**
> 
> The helper did not change at all. Telling Kubernetes it was a sidecar, not a peer of the app, let the kubelet start it first, stop it last and let the Job finish.

---

## 8. Common Myths

**✅ Pros**

- Reality: most pods should have one container; helpers are the exception.
- Reality: containers share network and volumes, but not filesystems or limits.
- Reality: native sidecars let Jobs complete while a helper runs beside them.
- Reality: one unready container makes the whole pod unready.

**❌ Cons**

- Myth: grouping several apps in one pod saves resources.
- Myth: containers in a pod see each other's files automatically.
- Myth: sidecars and Jobs can never work together.
- Myth: a failing sidecar does not affect the app's traffic.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| App and database in one pod | Cannot scale or update them separately | Separate pods with a Service between them |
| Regular sidecar in a Job | Job never completes | Use a native sidecar in initContainers |
| Forgetting -c in kubectl logs | You read the wrong container | Pass -c or set the default-container annotation |
| No requests on the sidecar | Node is overpacked and pods get evicted | Set small requests on every container |
| Two containers on one port | Second fails with address already in use | Give each container its own port |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| When would you use a multi-container pod? | Tightly coupled helpers that need shared files or localhost and the same lifecycle |
| Sidecar vs ambassador vs adapter? | Adds a feature, proxies outbound calls, converts output; with real examples |
| How do containers in a pod share data? | Shared volumes such as emptyDir, and localhost networking |
| What is a native sidecar? | Init container with restartPolicy Always, starts first, stops last, stable in 1.33 |
| Why does a Job with a log sidecar hang? | Pod completes only when all containers exit; the sidecar never does |

#### A weak answer and a strong one

> A multi-container pod runs more than one container, like a frontend and a backend together.

> A multi-container pod holds one app plus helpers that need its files or its localhost, such as a log shipper reading an emptyDir. I keep separate apps in separate pods. For helpers I use native sidecars, an init container with restartPolicy Always, because a regular sidecar once kept our nightly report Job from completing for six hours.

The strong answer sets a clear rule, names the mechanism and shows a real failure the candidate fixed.

---

## 11. Try This Today

Use kind on your laptop or the free Killercoda Kubernetes playground. About 15 minutes.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: two-box
spec:
  containers:
    - name: web
      image: nginx:1.27
      ports:
        - containerPort: 80
      volumeMounts:
        - name: html
          mountPath: /usr/share/nginx/html
    - name: writer
      image: busybox:1.37
      command: ["sh", "-c", "while true; do date > /html/index.html; sleep 5; done"]
      volumeMounts:
        - name: html
          mountPath: /html
  volumes:
    - name: html
      emptyDir: {}
```

*two-box.yaml: the writer updates a page every 5 seconds and nginx serves it.*

1. Apply it with `kubectl apply -f two-box.yaml` and wait for `READY 2/2`.
2. Run `kubectl exec two-box -c writer -- wget -qO- localhost` twice, 5 seconds apart. The writer reaches nginx on localhost and the date changes.
3. Run `kubectl logs two-box` without `-c` and read which container kubectl picked.
4. Bonus: turn the writer into a native sidecar under `initContainers` with `restartPolicy: Always` and compare the output of `kubectl describe pod two-box`.

---

## 12. Key Takeaways

- Keep one app per pod; add containers only for tightly coupled helpers.
- Containers in a pod share one IP, localhost and declared volumes, but keep their own filesystems and limits.
- Sidecar, ambassador and adapter are helper patterns; init containers run before the app.
- Use `-c` or the default-container annotation when a pod has several containers.
- Native sidecars, init containers with restartPolicy Always, start first, stop last and let Jobs complete.
- Next up is **Init Containers**, which covers containers that run to completion before your app starts, for setup, waiting and migrations.
