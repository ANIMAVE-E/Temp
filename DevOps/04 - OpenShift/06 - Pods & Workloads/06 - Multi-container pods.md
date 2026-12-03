# Multi-container pods

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-multi-container-pods

Kartik was a platform engineer at a logistics company in Pune that tracked about 9 lakh parcel scans a day. The shipment tracking API, a ten year old Java service, had been moved onto Red Hat OpenShift Container Platform without code changes. It ran as 40 pods across the cluster, and it wrote every log line to a file at `/var/log/app/app.log` inside the container. Nothing went to standard output.

That turned into a real problem during a customer audit. A large e-commerce client asked for the logs behind 312 disputed deliveries from the previous week. OpenShift cluster logging only collects what containers print to stdout and stderr, so the logs were simply not in the central store. Some were still inside running pods, the rest had vanished whenever a pod restarted. Kartik spent three evenings running `oc rsync` against 40 pods and still came back with gaps. The fix the team finally shipped took eleven lines of YAML: a second container in the same pod. This topic explains why that works.

![Map of this topic. A black header node reads Multi-container pods and points to six parts in a dashed box. What a pod shares, network, volumes and node. Working with containers, oc logs and exec with the c flag. Your first YAML, an app plus a log streamer. Kartik's log fix, files to stdout. Patterns and choices, sidecar, ambassador and adapter. Interview questions, what they really ask.](../images/openshift-multi-container-pods/1796026533169-736562306.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Multi-container Pod Is

> 💡 **In one line**
> 
> A multi-container pod is a single pod whose spec lists two or more containers that are always scheduled together on the same node, share one network identity and can share volumes, so they behave like tightly coupled processes on one small machine.

Most pods you meet have exactly one container, and that is the right default. A pod becomes multi-container when you add more entries under `spec.containers`. OpenShift, which runs on Kubernetes, treats the pod as the unit: the scheduler places the whole pod on one node, every container in it starts on that node, and the pod is deleted as one piece.

Think of the pod as a small virtual machine and each container as one process on it. The app is the main process. A helper process sits next to it, reads the same files and talks to it over `localhost`. The helper does a job the app cannot or should not do itself, such as shipping logs, refreshing certificates or translating a protocol.

> **Note**
> 
> This topic is about containers that run side by side for the whole life of the pod. Init containers, which run before the app starts, and native sidecars, which use `restartPolicy: Always` inside `initContainers`, have their own topics just before this one.

---

## 2. What Containers in One Pod Share

Containers in a pod are not fully merged. They share some Linux namespaces and keep others separate. Knowing exactly which is half of the interview answer.

| Thing | Shared between containers? | What it means in practice |
|---|---|---|
| Network namespace | Yes | One pod IP, one set of ports. Containers reach each other on localhost |
| Volumes | Only if each container mounts them | An emptyDir mounted in two containers is a shared folder |
| Node | Yes | All containers run on the same worker, chosen once for the pod |
| Root file system | No | Each container has its own image layers and its own /tmp |
| Process list | No by default | Set shareProcessNamespace: true to let containers see each other's processes |
| CPU and memory limits | No, set per container | Each container gets its own requests and limits |
| Restarts | Per container | If one container crashes, only that container restarts |

Because they share one network namespace, two containers in a pod cannot both listen on the same port. If the app listens on 8080, a proxy next to it must use another port such as 8443.

![Diagram of a two container pod. At the top, a black node shows Pod tracker-api with one IP on one node. It points to two white containers: the app container, a Java API on port 8080, and the log-streamer container, which tails the file to stdout. The app container writes app.log into a yellow emptyDir volume mounted at /var/log/app, and the log-streamer reads app.log from the same volume. The log-streamer then feeds a yellow Cluster logging node, which collects container stdout.](../images/openshift-multi-container-pods/1796026533817-511054185.png)

*Two containers, one shared folder. The helper turns a log file into stdout that cluster logging can collect.*

---

## 3. Writing Your First Multi-container Pod

Here is the Deployment Kartik's team shipped, trimmed to the parts that matter. The second container is the whole fix.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracker-api
  namespace: shipping
spec:
  replicas: 3
  selector:
    matchLabels:
      app: tracker-api
  template:
    metadata:
      labels:
        app: tracker-api
      annotations:
        kubectl.kubernetes.io/default-container: app
    spec:
      containers:
        - name: app
          image: image-registry.openshift-image-registry.svc:5000/shipping/tracker-api:1.8.2
          ports:
            - containerPort: 8080
          volumeMounts:
            - name: app-logs
              mountPath: /var/log/app
          resources:
            requests:
              cpu: 500m
              memory: 768Mi
            limits:
              memory: 1Gi
          securityContext:
            allowPrivilegeEscalation: false
            capabilities:
              drop: ["ALL"]
        - name: log-streamer
          image: registry.access.redhat.com/ubi9/ubi-minimal:9.6
          command: ["sh", "-c", "tail -n +1 -F /var/log/app/app.log"]
          volumeMounts:
            - name: app-logs
              mountPath: /var/log/app
              readOnly: true
          resources:
            requests:
              cpu: 20m
              memory: 32Mi
            limits:
              memory: 64Mi
          securityContext:
            allowPrivilegeEscalation: false
            capabilities:
              drop: ["ALL"]
      volumes:
        - name: app-logs
          emptyDir:
            sizeLimit: 2Gi
```

*Both containers mount the same emptyDir. The streamer mounts it read only and prints the file to its own stdout.*

- **containers:** a list. Every entry needs a unique `name`, because every `oc` command that targets one container uses that name.
- **emptyDir:** a scratch folder created when the pod lands on a node and deleted when the pod goes away. `sizeLimit` stops a runaway log from filling the node disk.
- **tail -n +1 -F:** prints the whole file from the first line, then follows it. Capital `-F` keeps following even when the file is rotated or created later.
- **default-container annotation:** tells `oc logs`, `oc exec` and `oc rsh` which container to use when you do not pass `-c`.
- **securityContext:** written so the pod passes the default `restricted-v2` security context constraint. OpenShift gives every container in the pod a UID from the project's range, so both containers can read the same files.

---

## 4. Working With the Containers

Apply the file and check the pod. The outputs below are from an OpenShift 4.18 cluster; your names, ages and IPs will differ.

```bash
oc apply -f tracker-api.yaml
oc get pods -l app=tracker-api
```

```plaintext
deployment.apps/tracker-api created
NAME                           READY   STATUS    RESTARTS   AGE
tracker-api-7c9d8b6f5d-x2kqp   2/2     Running   0          41s
tracker-api-7c9d8b6f5d-m8wzt   2/2     Running   0          41s
tracker-api-7c9d8b6f5d-q4hnc   2/2     Running   0          41s
```

**READY 2/2** means two containers exist in the pod and both are ready. A pod is marked Ready only when every regular container in it is ready, so a broken helper can take the whole pod out of its Service.

#### Reading logs from one container

```bash
oc logs tracker-api-7c9d8b6f5d-x2kqp -c log-streamer --tail=3
oc logs tracker-api-7c9d8b6f5d-x2kqp --all-containers=true --prefix --tail=1
```

```plaintext
2026-11-30 10:42:07 INFO  ScanController - parcel PNQ8841203 scanned at hub HUB-PNQ-02
2026-11-30 10:42:07 INFO  ScanController - parcel PNQ8841217 scanned at hub HUB-PNQ-02
2026-11-30 10:42:08 WARN  CarrierClient - retry 1 for carrier BLUEDART, timeout 3000 ms
[pod/tracker-api-7c9d8b6f5d-x2kqp/app] Started TrackerApplication in 14.2 seconds
[pod/tracker-api-7c9d8b6f5d-x2kqp/log-streamer] 2026-11-30 10:42:08 WARN  CarrierClient - retry 1 for carrier BLUEDART, timeout 3000 ms
```

If a pod has no default-container annotation and you leave out `-c`, `oc logs` picks the first container and prints a line such as *Defaulted container "app" out of: app, log-streamer*. That is easy to miss when you are reading the wrong container's logs at 2 AM.

#### Getting a shell in a specific container

```bash
oc rsh -c log-streamer tracker-api-7c9d8b6f5d-x2kqp
oc exec tracker-api-7c9d8b6f5d-x2kqp -c app -- ls -lh /var/log/app
```

```plaintext
total 38M
-rw-r--r--. 1 1000680000 1000680000 38M Nov 30 10:42 app.log
```

The file owner is a number like `1000680000`, not a name. That is the UID OpenShift assigned from the project's range, and it is the same UID for both containers, which is why the streamer can read what the app wrote.

#### Seeing each container's state

```bash
oc get pod tracker-api-7c9d8b6f5d-x2kqp -o jsonpath='{range .status.containerStatuses[*]}{.name}{"\t"}{.ready}{"\t"}{.restartCount}{"\n"}{end}'
```

```plaintext
app	true	0
log-streamer	true	0
```

---

## 5. How OpenShift Treats a Multi-container Pod

- **Scheduling:** the scheduler adds up the requests of all regular containers. Here that is 520m CPU and 800Mi memory, and the pod only lands on a node with that much free.
- **Quotas:** a project ResourceQuota counts the summed requests too, so a helper in 40 pods quietly adds 40 times its requests to your bill.
- **Restarts:** the kubelet restarts a crashed container on its own. The other container keeps running and the pod IP stays the same.
- **Readiness:** probes are per container, but Service traffic follows the pod's Ready condition, which needs every container ready.
- **Security:** the SCC is chosen for the whole pod, and its rules apply to every container in it. A helper that wants to run as root fails admission for the whole pod.

---

## 6. Common Patterns and When to Use Them

| Pattern | What the helper does | Real example |
|---|---|---|
| Sidecar | Adds a feature next to the app | Log shipper, certificate refresher, Git sync for config files |
| Ambassador | Proxies outgoing calls from the app | A local proxy on localhost:6379 that forwards to the right Redis shard |
| Adapter | Changes the app's output into a standard shape | An exporter that turns app status pages into Prometheus metrics |

The pattern names matter less than one question: does this helper need to live and die with one copy of the app? If it does, the same pod is right. If it serves many app copies, or needs its own scaling, it belongs in its own Deployment.

![Decision flow for placing a helper process. A black node at the top reads A new helper process, where should it run. It leads to a yellow question: needs localhost or shared files with one app copy. If no, the answer is a white node, Separate Deployment with its own scaling and Service. If yes, it leads to a second yellow question: same lifecycle and scale, one helper per app copy. If no, the answer is again Separate Deployment. If yes, the final black node reads Same pod, add a second container.](../images/openshift-multi-container-pods/1796026534710-265951809.png)

*Put a helper in the same pod only when it shares localhost or files and must scale one to one with the app.*

> 💡 **A quick test**
> 
> If you scale the app from 3 to 30 replicas, should the helper also go from 3 to 30? If the answer is yes, it can live in the pod. If the helper is a database, a cache or a queue, the answer is almost always no.

---

## 7. Kartik's Audit Problem, Fixed Properly

Here is how the team moved from missing logs to a clean setup in one afternoon.

1. **Confirm the gap:** `oc logs` on the app container printed only the startup banner, while `oc exec ... -- ls -lh /var/log/app` showed a 38M file.
2. **Reject the shortcut:** a shell script that started both Java and tail in one container was tried first. When tail died, nothing restarted it, and when Java crashed, the script kept the container alive.
3. **Add the volume:** an emptyDir with a 2Gi size limit, mounted at `/var/log/app` in the app container.
4. **Add the streamer:** a 32Mi UBI minimal container running `tail -F`, mounting the same volume read only.
5. **Roll out and verify:** `oc rollout status deployment/tracker-api`, then every pod showed READY 2/2.
6. **Check the store:** logs from all 40 pods appeared in the cluster log store under the container name `log-streamer` within a minute.

The next audit request took Kartik eight minutes and a single search query. The app team later added a stdout appender, and the streamer was removed with a one line change, which is exactly how a helper container should end its life.

---

## 8. Common Myths

**✅ Pros**

- Reality: one container per pod is the default; add a second one only for a tightly coupled helper.
- Reality: containers in a pod share the network, but files are shared only through volumes both containers mount.
- Reality: a crashed container restarts on its own; the pod and its IP stay.
- Reality: helper requests add to scheduling and quota, so small helpers still cost real capacity.

**❌ Cons**

- Myth: putting the database in the app's pod makes it faster and simpler.
- Myth: containers in a pod share one file system, so any file is visible to all.
- Myth: if one container crashes, the whole pod is recreated on another node.
- Myth: a tiny helper container is free because it is small.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running two processes in one container with a script | A dead process is never restarted and probes lie | Give each process its own container in the pod |
| Two containers listening on the same port | The second one fails with address already in use | Give each container a different port |
| Forgetting -c in oc logs | You read the first container's logs and miss the error | Pass -c or set the default-container annotation |
| No sizeLimit on a shared emptyDir | A log flood fills the node disk and pods get evicted | Set sizeLimit and rotate the file |
| Putting a database next to the app | Scaling the app also scales the database | Run the database in its own StatefulSet |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why would you put two containers in one pod? | Tight coupling: shared localhost or files and the same lifecycle and scale |
| What do containers in a pod share? | Network namespace and IP, mounted volumes, the node; not root file systems or limits |
| Sidecar vs ambassador vs adapter? | Adds a feature, proxies outgoing calls, standardises output |
| How is a multi-container pod scheduled? | Requests of all containers are summed and the whole pod goes to one node |
| One container keeps crashing. What happens? | That container restarts with back off, the other keeps running, pod may go not ready |

#### A weak answer and a strong one

> A multi-container pod is when you put many containers in a pod. It is used for microservices.

> A multi-container pod runs tightly coupled containers on one node with one network namespace, so they talk on localhost and share files through volumes like emptyDir. I use it when the helper must scale one to one with the app, such as a log streamer that turns a legacy app's log file into stdout. Anything with its own scaling, like a database, gets its own workload.

The strong answer names what is shared, gives the rule for when to use it and backs it with a real example. It also shows the candidate knows when not to use the pattern.

---

## 11. Try This Today

You can do this in about 20 minutes on the free Developer Sandbox for Red Hat OpenShift, on OpenShift Local, or on any free Kubernetes cluster such as kind, using `kubectl` in place of `oc`.

- **Deploy:** save the YAML from section 3, change the app image to `registry.access.redhat.com/ubi9/ubi-minimal:9.6` with the command `sh -c 'while true; do date >> /var/log/app/app.log; sleep 2; done'`, and apply it.
- **Check:** run `oc get pods` and confirm READY shows 2/2.
- **Read:** run `oc logs` with `-c log-streamer` and watch the dates arrive every two seconds.
- **Break it:** change the streamer command to `sh -c 'sleep 30; exit 1'` and apply again. Watch the new pods show READY 1/2 while only that container's RESTARTS count climbs.

---

## 12. Key Takeaways

- A multi-container pod runs tightly coupled containers on one node with one shared network namespace.
- Files are shared only through volumes that each container mounts, usually an emptyDir.
- Use `-c` or the default-container annotation so `oc logs` and `oc exec` hit the right container.
- Requests are summed for scheduling and quota, and the pod is Ready only when every container is ready.
- Put a helper in the pod only when it shares localhost or files and scales one to one with the app.
- Next up is **Restart policies**, which explains what the kubelet does when a container exits and how Always, OnFailure and Never change that.
