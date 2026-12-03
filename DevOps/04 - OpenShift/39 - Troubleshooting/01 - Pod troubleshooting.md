# Pod troubleshooting

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pod-troubleshooting

Yuvan was the only platform engineer on shift at a logistics company in Pune when the order tracking service got its Monday release. Version 2.3 went out at 11:05 AM on the company's OpenShift cluster, six replicas behind a route that answers about 1.2 lakh tracking requests an hour. By 11:20 the Slack channel was loud. Customer support said tracking pages were slow, the dashboard showed p95 latency jumping from 180 ms to 1.4 seconds, and the rollout had not finished.

Yuvan opened the console and saw two new pods marked *Running*. Running sounded fine, so Yuvan deleted them, hoping fresh pods would behave. The new pods came back exactly the same. Then Yuvan restarted the old pods too, which briefly took capacity down to four and made latency worse. Fifty minutes went into guessing. The real answer was printed in one line of `oc describe` output the whole time, and the fix took three minutes once Yuvan read it.

![Map of this topic. A black header node reads Pod troubleshooting and points to six parts. Read the status, the STATUS and READY columns. Getting inside with oc rsh, oc exec and oc debug. The triage order: get, describe, events, logs. OpenShift causes such as SCC, quotas and probes. Logs that matter, current and previous. And interview questions, what they really ask.](../images/openshift-pod-troubleshooting/1796028780563-288765451.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Troubleshooting Really Means

> 💡 **In one line**
> 
> Pod troubleshooting is the habit of reading what OpenShift already tells you about a pod, its status, conditions, events and logs, in a fixed order, so you find the real cause before you change anything.

A pod goes through a short life: it is created, scheduled to a node, its images are pulled, its containers start, and its probes decide whether it can take traffic. A problem at any of these steps shows up differently. A pod stuck before scheduling says `Pending`. A pod that cannot pull its image says `ImagePullBackOff`. A pod that starts and dies says `CrashLoopBackOff`. A pod that runs but fails its readiness probe says `Running` with `0/1` in the READY column, which is exactly what fooled Yuvan.

OpenShift is Kubernetes underneath, so everything you know from `kubectl` works with `oc`. OpenShift adds a few causes of its own, mostly Security Context Constraints (SCC) and project quotas, covered in section 6.

---

## 2. Read the Status Column First

The first command never changes. It tells you which step of the pod's life broke, and that decides your next command.

| What you see | What it means | Look here next |
|---|---|---|
| Pending | No node accepted the pod yet | Events in oc describe: resources, taints, PVC binding |
| ContainerCreating for minutes | Node is setting up volumes or network | Events: mount failures, CNI errors |
| ErrImagePull, ImagePullBackOff | Image name, tag, auth or registry problem | Events: the exact pull error |
| CreateContainerConfigError | A referenced Secret or ConfigMap key is missing | Events: which key is missing |
| CrashLoopBackOff | Container starts, exits, and is restarted with growing delays | oc logs --previous and the exit code |
| Running with 0/1 READY | Readiness probe is failing, no traffic is sent | Events: Unhealthy messages |
| OOMKilled in Last State | Container passed its memory limit | Limits and real usage with oc adm top |
| Init:0/1 or Init:CrashLoopBackOff | An init container has not finished | oc logs pod -c init-container-name |

> **Note**
> 
> READY shows ready containers out of total containers. `1/2` on a pod with a sidecar means one container is healthy and the other is not. Always read READY together with STATUS.

---

## 3. The Triage Order: Get, Describe, Events, Logs

![Decision flow for a broken pod, top to bottom. A black node reads A pod looks wrong, from an alert, 503s or a stuck rollout. It leads to the yellow step oc get pods -o wide, read STATUS, READY and RESTARTS. From there three branches: Pending, never got a node; Waiting, an image or config problem; and Running but unhealthy, restarts or 0/1 Ready. Pending leads to oc describe pod for scheduler events and quota. Waiting leads to oc describe pod for pull errors and missing keys. Running but unhealthy leads to the yellow step oc logs --previous for probe events and the exit code. All three end at a black node: fix the cause, then watch the rollout.](../images/openshift-pod-troubleshooting/1796028781446-789906876.png)

*The STATUS column tells you which evidence to read next.*

```bash
oc project shop-prod
oc get pods -l app=order-tracker -o wide
```

*Use a label selector so you see every replica of one app together. `-o wide` adds the pod IP and the node.*

This is what Yuvan saw on an OpenShift 4.18 cluster; your names and ages will differ.

```plaintext
NAME                             READY   STATUS    RESTARTS   AGE   IP             NODE                        NOMINATED NODE   READINESS GATES
order-tracker-6d8f7c9b5-2xkqp    0/1     Running   0          14m   10.128.2.47    worker-2.ocp.example.in     <none>           <none>
order-tracker-6d8f7c9b5-h7wzn    0/1     Running   0          14m   10.131.0.62    worker-3.ocp.example.in     <none>           <none>
order-tracker-7b9c4d6f8-4lmtv    1/1     Running   0          3d    10.129.2.18    worker-1.ocp.example.in     <none>           <none>
order-tracker-7b9c4d6f8-9qvcx    1/1     Running   0          3d    10.128.2.33    worker-2.ocp.example.in     <none>           <none>
order-tracker-7b9c4d6f8-kd5rw    1/1     Running   0          3d    10.131.0.19    worker-3.ocp.example.in     <none>           <none>
order-tracker-7b9c4d6f8-p2mtz    1/1     Running   0          3d    10.129.2.41    worker-1.ocp.example.in     <none>           <none>
order-tracker-7b9c4d6f8-x8bnl    1/1     Running   0          3d    10.128.2.25    worker-2.ocp.example.in     <none>           <none>
```

Two different pod template hashes tell the story. The `6d8f7c9b5` pods are the new version and are not ready. The five `7b9c4d6f8` pods are the old version still carrying all the traffic. With six replicas and the default rolling update of 25 percent, OpenShift may add 2 extra pods and remove only 1 old pod, then it waits for the new ones to become ready. They never did, so the rollout froze.

---

## 4. Reading oc describe and Events

`oc describe pod` joins the pod spec, container states and recent events into one page. Read the bottom first, because the Events section usually names the cause.

```bash
oc describe pod order-tracker-6d8f7c9b5-2xkqp
```

```plaintext
Containers:
  order-tracker:
    State:          Running
      Started:      Mon, 30 Nov 2026 11:05:41 +0530
    Ready:          False
    Restart Count:  0
    Readiness:      http-get http://:8080/healthz delay=0s timeout=1s period=10s #success=1 #failure=3
Conditions:
  Type              Status
  Initialized       True
  Ready             False
  ContainersReady   False
  PodScheduled      True
Events:
  Type     Reason          Age                 From               Message
  ----     ------          ----                ----               -------
  Normal   Scheduled       14m                 default-scheduler  Successfully assigned shop-prod/order-tracker-6d8f7c9b5-2xkqp to worker-2.ocp.example.in
  Normal   AddedInterface  14m                 multus             Add eth0 [10.128.2.47/23] from ovn-kubernetes
  Normal   Pulled          14m                 kubelet            Container image "image-registry.openshift-image-registry.svc:5000/shop-prod/order-tracker:2.3.0" already present on machine
  Normal   Created         14m                 kubelet            Created container order-tracker
  Normal   Started         14m                 kubelet            Started container order-tracker
  Warning  Unhealthy       9s (x84 over 14m)   kubelet            Readiness probe failed: HTTP probe failed with statuscode: 404
```

Everything is green until the last line. Scheduling worked, the image was present, the container started, and then the readiness probe got HTTP 404 eighty four times. The probe asks for `/healthz`. Something changed between the app and its probe.

#### Events for the whole project

```bash
oc get events --sort-by=.lastTimestamp | tail -n 5
oc get events --field-selector type=Warning
```

*Events also exist for ReplicaSets, Deployments and PVCs, not only pods. Sorting by time shows what happened last.*

```plaintext
LAST SEEN   TYPE      REASON              OBJECT                                     MESSAGE
14m         Normal    ScalingReplicaSet   deployment/order-tracker                   Scaled up replica set order-tracker-6d8f7c9b5 to 2
14m         Normal    ScalingReplicaSet   deployment/order-tracker                   Scaled down replica set order-tracker-7b9c4d6f8 to 5 from 6
14m         Normal    Started             pod/order-tracker-6d8f7c9b5-h7wzn          Started container order-tracker
9s          Warning   Unhealthy           pod/order-tracker-6d8f7c9b5-2xkqp          Readiness probe failed: HTTP probe failed with statuscode: 404
6s          Warning   Unhealthy           pod/order-tracker-6d8f7c9b5-h7wzn          Readiness probe failed: HTTP probe failed with statuscode: 404
```

> **Note**
> 
> Events are kept for about one hour by default. If the problem started yesterday, events may already be gone, so check logs and your monitoring as well.

---

## 5. Logs and Getting Inside the Pod

Once events point at the app, the app's own output explains why.

```bash
oc logs order-tracker-6d8f7c9b5-2xkqp --tail=20
oc logs deployment/order-tracker --tail=20
oc logs order-tracker-6d8f7c9b5-2xkqp -c order-tracker --previous
```

*The first reads one pod. The second picks a pod of the deployment for you. `--previous` reads the container that died before the current one, which is the only way to see why a crashed container exited.*

```plaintext
2026-11-30T05:35:41Z INFO  order-tracker 2.3.0 listening on :8080
2026-11-30T05:35:41Z INFO  health endpoints moved to /health/live and /health/ready
2026-11-30T05:35:51Z WARN  404 GET /healthz ua=kube-probe/1.31
2026-11-30T05:36:01Z WARN  404 GET /healthz ua=kube-probe/1.31
```

There it is. Version 2.3 moved its health endpoints, but the Deployment still probes the old path. The kubelet does exactly what it was told and keeps the pod out of the Service.

#### Three ways to get a shell

| Command | What it does | Use it when |
|---|---|---|
| oc rsh pod-name | Opens a shell in a running container | The pod is up and you want to look around |
| oc exec pod-name -- curl -s localhost:8080/health/ready | Runs one command inside the container | You want one quick check, maybe in a script |
| oc debug deployment/order-tracker | Starts a copy of the pod with a shell, no probes and no labels | The container crashes too fast to rsh into |
| oc adm top pods -l app=order-tracker | Shows live CPU and memory per pod | You suspect throttling or memory pressure |

`oc debug` deserves special mention. The copy runs the same image, environment and volumes, but the command is replaced with a shell and the probes are removed, so it cannot be killed while you investigate. Because labels are stripped, no Service sends it traffic.

---

## 6. Causes Only OpenShift Adds

Most pod problems are plain Kubernetes problems. These two are where OpenShift often surprises people.

#### Security Context Constraints and the random UID

By default pods are admitted under the `restricted-v2` SCC. The container runs as a random high UID from the project's range, with group 0. An image that only lets user 1001 write to `/app/data` will fail with *Permission denied* the moment the app writes a file.

```bash
oc get pod order-tracker-7b9c4d6f8-4lmtv -o jsonpath='{.metadata.annotations.openshift\.io/scc}{"\n"}'
oc rsh order-tracker-7b9c4d6f8-4lmtv id
```

```plaintext
restricted-v2
uid=1000680000(1000680000) gid=0(root) groups=0(root),1000680000
```

The right fix is in the image, not in a more powerful SCC. Give group 0 the same rights as the owner on the folders the app writes to:

```dockerfile
FROM registry.access.redhat.com/ubi9/nodejs-20:1
WORKDIR /opt/app-root/src
COPY --chown=1001:0 . .
USER 0
RUN mkdir -p /opt/app-root/src/data && chgrp -R 0 /opt/app-root/src/data && chmod -R g=u /opt/app-root/src/data
USER 1001
EXPOSE 8080
CMD ["node", "server.js"]
```

*Any random UID in group 0 can now write to the data folder.*

#### Quotas that stop pods from existing

If a project's ResourceQuota is full, the pod is never created, so `oc get pods` shows nothing new at all. The error sits on the ReplicaSet, which is why reading project events matters.

```plaintext
Warning  FailedCreate  replicaset/order-tracker-6d8f7c9b5  Error creating: pods "order-tracker-6d8f7c9b5-zt4pk" is forbidden: exceeded quota: compute-quota, requested: limits.memory=512Mi, used: limits.memory=8Gi, limited: limits.memory=8Gi
```

---

## 7. Yuvan's Rollout, Fixed Properly

![The incident in two rows. Top row, left to right: deploy v2.3 with 6 replicas and a rolling update; 2 new pods start and the app listens on 8080; the yellow step, the probe hits /healthz and the app answers 404. Bottom row: the yellow step, pods stay 0/1 and no endpoints are added; the rollout freezes while 5 old pods carry traffic; and the black outcome, the probe path is fixed and 6 of 6 pods are ready.](../images/openshift-pod-troubleshooting/1796028782261-394703972.png)

*A probe pointing at a path the app no longer serves keeps every new pod out of service.*

Here is the same incident handled with the triage order. It takes under five minutes.

1. **Look:** `oc get pods -l app=order-tracker` shows two new pods at `0/1 Running` with zero restarts. Zero restarts rules out a crash.
2. **Describe:** `oc describe pod` shows *Readiness probe failed: HTTP probe failed with statuscode: 404* on `/healthz`.
3. **Confirm from inside:** `oc exec` into a new pod and curl `localhost:8080/health/ready`, which returns 200.
4. **Fix the probe, not the pods:** update the readiness and liveness paths in the Deployment. Do not delete pods; the new ones would come back with the same wrong probe.
5. **Watch:** `oc rollout status deployment/order-tracker` until all six replicas are updated and ready.
6. **Prevent it:** keep probe paths in the same Git repo and pull request as the app code, so a path change and its probe change ship together.

```bash
oc set probe deployment/order-tracker --readiness --get-url=http://:8080/health/ready
oc set probe deployment/order-tracker --liveness --get-url=http://:8080/health/live
oc rollout status deployment/order-tracker
```

*`oc set probe` edits the pod template, which starts a fresh rollout with the correct paths.*

```plaintext
deployment.apps/order-tracker probes updated
deployment.apps/order-tracker probes updated
Waiting for deployment "order-tracker" rollout to finish: 2 out of 6 new replicas have been updated...
Waiting for deployment "order-tracker" rollout to finish: 4 out of 6 new replicas have been updated...
Waiting for deployment "order-tracker" rollout to finish: 1 old replicas are pending termination...
deployment "order-tracker" successfully rolled out
```

The team then moved the fixed probes into the Deployment YAML in Git, so the next GitOps sync would not undo the change:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-tracker
  namespace: shop-prod
spec:
  replicas: 6
  selector:
    matchLabels:
      app: order-tracker
  template:
    metadata:
      labels:
        app: order-tracker
    spec:
      containers:
        - name: order-tracker
          image: image-registry.openshift-image-registry.svc:5000/shop-prod/order-tracker:2.3.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /health/ready
              port: 8080
            periodSeconds: 10
            failureThreshold: 3
          livenessProbe:
            httpGet:
              path: /health/live
              port: 8080
            periodSeconds: 10
            failureThreshold: 3
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi

```

*Probes and resources live next to the image tag, so they change together.*

Yuvan also saved a small script for the next on call shift. It prints status, container states, the last events, the SCC and both sets of logs in one go:

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: pod-triage.sh <namespace> <pod>}"
pod="${2:?usage: pod-triage.sh <namespace> <pod>}"

echo "== status =="
oc get pod "$pod" -n "$ns" -o wide

echo "== container states =="
oc get pod "$pod" -n "$ns" -o jsonpath='{range .status.containerStatuses[*]}{.name}{" ready="}{.ready}{" restarts="}{.restartCount}{" state="}{.state}{"\n"}{end}'

echo "== last 15 events =="
oc describe pod "$pod" -n "$ns" | sed -n '/^Events:/,$p' | tail -n 15

echo "== scc =="
oc get pod "$pod" -n "$ns" -o jsonpath='{.metadata.annotations.openshift\.io/scc}{"\n"}'

echo "== logs, current and previous =="
oc logs "$pod" -n "$ns" --all-containers --tail=30 || true
oc logs "$pod" -n "$ns" --all-containers --previous --tail=30 || true

```

*Run it as `./pod-triage.sh shop-prod order-tracker-6d8f7c9b5-2xkqp`. It only reads, it never changes anything.*

> 💡 **What changed**
> 
> The cluster, the app and the bug were the same. The difference was reading before acting. Deleting pods treats symptoms, while describe, events and logs point at the cause. Latency went back to 180 ms as soon as the six new pods passed their probes.

---

## 8. Common Myths

**✅ Pros**

- Reality: Running only means a process started. READY tells you whether it gets traffic.
- Reality: a deleted pod is recreated from the same template with the same bug.
- Reality: events and logs usually name the cause in plain words.
- Reality: the anyuid SCC hides an image problem; fixing group permissions is safer.

**❌ Cons**

- Myth: if the status says Running, the pod is fine.
- Myth: deleting a broken pod is a quick fix.
- Myth: you need special tools to debug pods on OpenShift.
- Myth: Permission denied means you should grant anyuid.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting pods before reading anything | Evidence disappears and the same pod returns | Run get, describe, events and logs first |
| Reading only current logs after a crash | The new container has not logged the error yet | Use oc logs --previous |
| Ignoring the READY column | 0/1 Running looks healthy at a glance | Read READY and STATUS together |
| Looking only at pods when none appear | Quota errors sit on the ReplicaSet | Check oc get events for FailedCreate |
| Fixing SCC errors with anyuid | Container runs as root and widens the attack surface | Fix group 0 permissions in the image |
| Patching the live object only | The next GitOps sync reverts the fix | Commit the change to Git as well |

---

## 10. Interview Questions on This Topic

Pod debugging is often asked as a live scenario in OpenShift interviews.

| Question | What a strong answer includes |
|---|---|
| A pod shows 0/1 Running. What do you check? | Readiness probe events in describe, the probe path and port, curl from inside |
| How do you see why a crashed container died? | oc logs --previous, Last State, exit code, OOMKilled reason |
| A deployment scaled up but no new pods exist. Why? | Quota or admission errors on the ReplicaSet, read with oc get events |
| What does oc debug do differently from oc rsh? | Starts a copy with a shell, no probes or labels, works when the container crashes |
| Why might an image work in Docker but fail on OpenShift? | restricted-v2 SCC, random UID with group 0, file permissions |

#### A weak answer and a strong one

> If a pod is not working I delete it and let the deployment create a new one. If that fails I check the logs.

> I start with oc get pods to read STATUS and READY, then oc describe to see container states and events, then oc logs, with --previous if it restarted. Last month a release left new pods at 0/1 Running. Describe showed a readiness 404 on /healthz because the app had moved to /health/ready. I fixed the probe with oc set probe, watched oc rollout status, and moved the change into Git.

---

## 11. Try This Today

Break a pod on purpose and find the cause in under five minutes, using the free Red Hat Developer Sandbox or OpenShift Local on your laptop.

- **Deploy:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --port=8080` and wait for `1/1 Running`.
- **Break it:** `oc set probe deployment/web --readiness --get-url=http://:8080/nothing-here`.
- **Find it:** `oc get pods`, then `oc describe pod` and read the Unhealthy event. Note how STATUS still says Running.
- **Fix it:** set the readiness URL back to `/` and watch `oc rollout status deployment/web`.

---

## 12. Key Takeaways

- The STATUS and READY columns tell you which step of the pod's life broke.
- Always read in order: oc get pods, oc describe pod, oc get events, oc logs, with --previous after a restart.
- Running with 0/1 READY means a failing readiness probe, so the pod gets no traffic.
- oc debug gives you a safe copy of a crashing pod with a shell and no probes.
- OpenShift adds SCC and random UID issues and quota errors that sit on ReplicaSets.
- Next up is **CrashLoopBackOff**, which explains why containers keep restarting, how the backoff timer works and how to read exit codes.
