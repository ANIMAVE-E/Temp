# Sidecar containers

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-sidecar-containers

Trisha worked on the platform team of a payments company in Chennai. Every night at 1 AM a CronJob on OpenShift ran the settlement reconciliation, matching about 4.2 lakh card transactions against bank files so that 3,200 merchants got paid the next morning. The reconciliation app was old and wrote its logs to a file instead of standard output, so the cluster logging stack never saw them. A teammate fixed that by adding a small second container that tailed the log file to stdout.

The logs showed up in the console the next morning. So did a problem. The reconciliation had finished at 1:47 AM, but the pod still said `NotReady` with `1/2` containers ready. The tail container had no reason to stop, so the Job never completed. At 1 AM the next night the CronJob, set to `concurrencyPolicy: Forbid`, skipped the run because the old one was still active. Payouts for a whole day were late, and Trisha spent the morning answering calls from the merchant support team.

The second container was a sidecar, and the idea was right. The way it was declared was the problem. This lesson covers both the classic sidecar and the native sidecar that fixes exactly this.

![Map of this topic. A black header node reads Sidecar containers and points to a dashed box with six parts. Yellow: what a sidecar is, a helper in the same pod, and native sidecars, using restartPolicy Always. White: common uses, logs, proxies and auth, and OpenShift notes, SCC, mesh and resources. White: the classic pattern and its three problems. Grey: interview questions, what they really ask.](../images/openshift-sidecar-containers/1796026888902-770583340.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Sidecar Container Is

> 💡 **In one line**
> 
> A sidecar is a helper container that runs in the same pod as your app for the app's whole life, sharing its network and volumes, to add a feature like log shipping, a proxy or authentication without changing the app's code.

Compare it with the init containers from the last lesson. An init container does a setup step and exits before the app starts. A sidecar starts with the app and keeps running beside it. Both live in the same pod spec and share the same volumes and the same network namespace, so a sidecar reaches the app on `localhost`.

The value of the pattern is separation. The payments team owned the reconciliation code. The platform team owned logging. With a sidecar, each team ships its own image, and neither has to rebuild the other's.

---

## 2. What Sidecars Are Used For

| Use | What the sidecar does | Example on OpenShift |
|---|---|---|
| Log streaming | Reads log files from a shared volume and prints them to stdout | A UBI minimal container running tail -F |
| Service mesh proxy | Intercepts traffic in and out of the app for mTLS, retries and metrics | OpenShift Service Mesh injects an Envoy container named istio-proxy |
| Authentication | Sits in front of the app and asks users to log in | The openshift oauth-proxy image in front of an internal dashboard |
| Config reload | Watches a mounted ConfigMap and signals the app when it changes | A small reloader beside nginx or Prometheus |
| Database proxy | Opens a secure tunnel so the app connects to localhost | A cloud vendor's SQL proxy container |

The common thread: the helper is tied to one app instance. If the app scales to 10 pods, each gets its own sidecar. If the job is shared by every pod on a node, like collecting all container logs, a DaemonSet fits better. OpenShift's own logging collector runs that way.

---

## 3. How a Sidecar Shares the Pod

![Sidecar data flow. A black node, one pod with shared network and volumes, points to the app container, highlighted yellow, which writes to /var/log/app, and to the sidecar. The app writes into an emptyDir volume holding the shared log file. The sidecar log-tail reads that file and runs tail -F to stdout. A black node at the bottom shows cluster logging, where the collector reads stdout.](../images/openshift-sidecar-containers/1796026889917-104897414.png)

*The app and the sidecar never call each other. They meet through a shared volume, or through localhost for proxies.*

- **Shared volumes:** both containers mount the same `emptyDir`. The app writes, the sidecar reads, usually with `readOnly: true` on the sidecar side.
- **Shared network:** both containers have the same IP. A proxy sidecar listens on one port and forwards to the app on `localhost:8080`.
- **Separate everything else:** each container has its own image, its own process, its own resource limits and its own logs.

> **Note**
> 
> Two containers in one pod cannot both listen on the same port, because they share one network namespace. Plan ports when you add a proxy sidecar.

---

## 4. The Classic Sidecar and Its Three Problems

For years a sidecar was just a second entry under `containers`. This Deployment for a ledger API works fine that way, because a web app is meant to run forever anyway. It passes `kubeconform -strict` and yamllint.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ledger-api
  namespace: payments
spec:
  replicas: 3
  selector:
    matchLabels:
      app: ledger-api
  template:
    metadata:
      labels:
        app: ledger-api
    spec:
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/payments/ledger-api:5.2
          ports:
            - containerPort: 8080
          volumeMounts:
            - name: app-logs
              mountPath: /var/log/app
        - name: log-tail
          image: registry.access.redhat.com/ubi9/ubi-minimal:9.6
          command: ["tail", "-n", "+1", "-F", "/var/log/app/ledger.log"]
          volumeMounts:
            - name: app-logs
              mountPath: /var/log/app
              readOnly: true
          resources:
            requests:
              cpu: 10m
              memory: 16Mi
            limits:
              memory: 64Mi
      volumes:
        - name: app-logs
          emptyDir:
            sizeLimit: 1Gi
```

*A classic sidecar: log-tail is just a second app container.*

`tail -n +1 -F` prints the file from the first line and keeps following it, even when the app rotates the file. The same pattern in Trisha's Job caused the outage. Here is what the pod looked like the next morning, on an OpenShift 4 cluster:

```plaintext
NAME                              READY   STATUS     RESTARTS   AGE
settlement-recon-29012345-x7k2p   1/2     NotReady   0          14h
```

`NotReady` here means one container has completed and another is still running. The classic pattern has three known problems:

| Problem | What happens | Where it hurts |
|---|---|---|
| Jobs never finish | The sidecar keeps running after the main container exits | Jobs and CronJobs hang; Forbid skips later runs |
| No start order | All app containers start together, so the app may start before its proxy | Startup errors until the proxy is ready |
| No stop order | On shutdown the sidecar may stop before the app finishes | Last log lines or in flight requests are lost |

---

## 5. Native Sidecars: restartPolicy Always

Kubernetes added native sidecars to fix all three. You declare the sidecar under `initContainers` and give that container `restartPolicy: Always`. The feature became stable in Kubernetes 1.33, which OpenShift 4.20 is built on. On older 4.x releases, check the release notes of your version before relying on it.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: settlement-recon
  namespace: payments
spec:
  backoffLimit: 1
  template:
    spec:
      restartPolicy: Never
      initContainers:
        - name: log-tail
          image: registry.access.redhat.com/ubi9/ubi-minimal:9.6
          restartPolicy: Always
          command: ["tail", "-n", "+1", "-F", "/var/log/app/recon.log"]
          volumeMounts:
            - name: app-logs
              mountPath: /var/log/app
              readOnly: true
          resources:
            requests:
              cpu: 10m
              memory: 16Mi
            limits:
              memory: 64Mi
      containers:
        - name: recon
          image: image-registry.openshift-image-registry.svc:5000/payments/settlement-recon:2.4
          volumeMounts:
            - name: app-logs
              mountPath: /var/log/app
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
            limits:
              memory: 2Gi
      volumes:
        - name: app-logs
          emptyDir:
            sizeLimit: 1Gi
```

*Native sidecar: the same tail container, moved under initContainers with its own restartPolicy.*

![Native sidecar lifecycle in two rows. First row, left to right: the sidecar starts, an init container with restartPolicy Always, highlighted yellow. Then sidecar ready, once it is running or its startup probe passes. Then the app starts while the sidecar keeps running. Second row: the app exits 0 when the work is done, then the sidecar is stopped by the kubelet, last to shut down, highlighted yellow, and finally a black node, pod Succeeded, Job completes.](../images/openshift-sidecar-containers/1796026890927-519850057.png)

*A native sidecar starts before the app, keeps running beside it, and is stopped after it.*

- **Start order:** the kubelet starts the sidecar and moves on once it is running, or once its `startupProbe` passes if you set one. The app starts after that.
- **Keeps running:** unlike a normal init container, the kubelet does not wait for it to exit, and restarts it if it crashes.
- **Does not block completion:** once all regular containers have exited, the kubelet stops the sidecars, so the Job completes.
- **Stops last:** on pod deletion, app containers stop first and sidecars after them, in reverse order of declaration.
- **Probes allowed:** native sidecars may have startup, readiness and liveness probes, which normal init containers cannot.

The same Job, watched with `oc get pods -n payments -l job-name=settlement-recon -w`:

```plaintext
NAME                     READY   STATUS            RESTARTS   AGE
settlement-recon-q4m8d   0/2     Init:0/1          0          2s
settlement-recon-q4m8d   1/2     PodInitializing   0          4s
settlement-recon-q4m8d   2/2     Running           0          6s
settlement-recon-q4m8d   0/2     Completed         0          47m
```

The pod now reaches `Completed` as soon as the reconciliation exits. The sidecar's output is read like any container's logs:

```bash
oc logs job/settlement-recon -n payments -c log-tail | tail -3
```

```plaintext
2026-11-24 01:46:58 INFO matched 421907 of 421907 transactions
2026-11-24 01:46:59 INFO wrote payout file for 3200 merchants
2026-11-24 01:47:00 INFO reconciliation finished in 46m 41s
```

---

## 6. Resources and OpenShift Notes

- **Requests add up:** a native sidecar runs beside the app, so its requests are added to the app containers' total, not compared like a normal init container's. Trisha's pod needs 510m CPU and 1040Mi memory to schedule.
- **SCC applies:** sidecars run under the same SCC as the app, usually `restricted-v2`, so a sidecar that wants root or `NET_ADMIN` is rejected. OpenShift Service Mesh avoids that by setting up traffic redirection through its CNI plugin instead of a privileged container in your pod.
- **Service Mesh:** OpenShift Service Mesh adds the `istio-proxy` container for you when a namespace or pod is enrolled in the mesh. You will see 2/2 in READY for every meshed pod.
- **Limits matter:** a sidecar without a memory limit can push the whole pod over its node's capacity. Small, explicit limits keep helpers honest.
- **Watch the volume:** an emptyDir used for logs grows until something deletes files. `sizeLimit: 1Gi` gets the pod evicted rather than filling the node's disk.

> 💡 **Why native sidecars live under initContainers**
> 
> Kubernetes reused the one list that already had a start order. A container there with restartPolicy Always is started in order like an init container, but treated like a long running helper after that. That single field gives you start order, stop order and Job completion together.

---

## 7. Trisha's CronJob, Replayed Properly

1. **Spot the cause:** `oc get pods -l job-name=...` shows `1/2 NotReady`; `oc describe pod` shows recon Terminated with exit code 0 and log-tail still Running.
2. **Unblock tonight:** `oc delete job settlement-recon-29012345 -n payments` so the CronJob can schedule again, after copying the logs.
3. **Move the sidecar:** shift log-tail from `containers` to `initContainers` and add `restartPolicy: Always` to it.
4. **Test once by hand:** `oc create job recon-test --from=cronjob/settlement-recon -n payments` and watch it reach Completed.
5. **Add a guard:** set `activeDeadlineSeconds: 7200` on the Job template so a stuck run can never block the next night again.

The next run finished at 1:47 AM and the pod showed Completed one second later. The logs still reached the console, and the 3,200 merchants were paid on time.

---

## 8. Common Myths

**✅ Pros**

- Reality: a sidecar is any helper container in the pod; native sidecars are one way to declare it.
- Reality: a native sidecar lets a Job finish once its main containers exit.
- Reality: sidecars share the pod network, so they talk to the app on localhost.
- Reality: node wide tasks like collecting all logs belong in a DaemonSet, not a sidecar per pod.

**❌ Cons**

- Myth: a sidecar is a special Kubernetes object you create with its own YAML kind.
- Myth: any Job with a sidecar is doomed to hang forever.
- Myth: a sidecar needs a Service to reach the app in its own pod.
- Myth: every cross cutting concern should be a sidecar.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Classic sidecar in a Job | The Job never completes and blocks the CronJob | Use a native sidecar under initContainers |
| No resource limits on the sidecar | A leaky helper gets the whole pod OOMKilled | Give every sidecar requests and a memory limit |
| Two containers on the same port | The second one fails to bind and crashes | Pick separate ports for app and proxy |
| Reading only the app's logs | Proxy or auth errors stay hidden | Use oc logs pod -c sidecar-name |
| Unbounded emptyDir for logs | Node disk fills up | Set sizeLimit and rotate logs |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a sidecar container? | A helper in the same pod, sharing network and volumes, for the app's whole life |
| Give real examples. | Log streaming, service mesh proxy, oauth-proxy, config reloaders |
| Why did Jobs with sidecars hang? | Classic sidecars never exit, so the pod never completes |
| How do native sidecars work? | initContainers entry with restartPolicy Always, start first, stop last |
| Sidecar or DaemonSet? | Per pod helper versus one agent per node |

#### A weak answer and a strong one

> A sidecar is a second container in a pod that helps the main container, like for logging.

> A sidecar is a helper container in the same pod that shares the app's network and volumes, such as an Envoy proxy from the service mesh or a log tailer. Declared the classic way under containers, it has no start or stop order and keeps Jobs running forever. Native sidecars fix that: you put the container under initContainers with restartPolicy Always, so it starts first, stops last and lets Jobs complete. We moved a reconciliation CronJob to that after it hung for 14 hours.

The strong answer names real uses, the classic problem and the native fix, and backs it with a real incident.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or any cluster with native sidecar support, such as a recent kind cluster.

- **Classic first:** create a Job whose main container is `registry.access.redhat.com/ubi9/ubi-minimal:9.6` running `bash -c 'for i in 1 2 3; do echo line $i >> /logs/app.log; sleep 5; done'`, plus a tail sidecar under `containers`. Watch it stay at `NotReady`.
- **Then native:** move the tail container under `initContainers` with `restartPolicy: Always`, and watch the pod reach `Completed` in about 15 seconds.
- **Read both:** run `oc logs job/your-job -c log-tail` and confirm the three lines appear.
- **Clean up:** delete both Jobs with `oc delete job`.

---

## 12. Key Takeaways

- A sidecar is a helper container in the same pod that shares the app's network and volumes for its whole life.
- Common sidecars stream logs, proxy traffic for a service mesh, add login with oauth-proxy or reload config.
- Classic sidecars under containers have no start or stop order and keep Jobs from completing.
- Native sidecars are init containers with restartPolicy Always: they start first, stop last and let Jobs finish.
- On OpenShift, sidecars follow the same SCC, and their requests add to the pod's total.
- Next up is **Multi-container pods**, which looks at all the ways containers can share one pod, including ambassador and adapter patterns, and when a second pod is the better choice.
