# Pod Replacement

*Kubernetes › ReplicaSet & Replication*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-replacement

Samar ran the platform for an edtech company in Chennai where teachers uploaded recorded lectures. A `video-encoder` Deployment with 5 Pods turned each upload into smaller files for students on slow mobile data. One Monday evening a single Pod got stuck at 95% CPU and stopped finishing jobs. Samar did what every Kubernetes tutorial seemed to suggest: `kubectl delete pod`. Eight seconds later a fresh Pod was running. Problem solved, or so it looked.

It was not. The stuck Pod had been holding 1.6 GB of half encoded videos in an `emptyDir` volume, and they vanished with it. 140 teachers had to upload their lectures again. Worse, the logs and the stuck process were gone too, so nobody could see why it froze. The same thing happened three more times that week, and each time Samar deleted the evidence along with the Pod. The replacement worked perfectly. Samar just did not know what a replacement actually replaces.

![Map of this topic. A black header node, Pod Replacement, points to six parts. Delete to replacement, step by step. What is new, the name, UID, IP and node. What is lost, emptyDir data, logs and memory. Quarantine a Pod, relabel it and keep the evidence. Evictions and drains, where budgets keep enough Pods up. And interview questions, what they really ask.](../images/kubernetes-pod-replacement/1796029011300-71571284.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Replacement Means

> 💡 **In one line**
> 
> Pod replacement is a controller, usually a ReplicaSet, creating a brand new Pod from its template when one of its Pods is deleted, evicted or fails, so the count goes back to the desired number.

The key word is **new**. Kubernetes never repairs or moves a Pod. A Pod is bound to one node for its whole life, and once it is gone, it is gone. What comes back is a different Pod built from the same recipe. It has the same labels and the same container spec, but a new name, a new UID, usually a new IP and sometimes a new node.

This is different from a container restart, which you saw in the previous topic. A restart keeps the same Pod and only starts the process again. Replacement throws the whole Pod away, including anything stored inside it.

> Pods are cattle, not pets. A replacement is a new animal, not the old one after a nap.

---

## 2. Step by Step: From Delete to Replacement

Here is exactly what happens in the cluster after you delete one of the 5 encoder Pods.

![Pod replacement in two rows. First row: the Pod is deleted and the API server sets a deletionTimestamp. The Pod becomes Terminating, gets SIGTERM and is taken out of the Service. The ReplicaSet, highlighted in yellow, counts 4 active Pods out of 5. Second row: a new Pod object, highlighted in yellow, is created with a new name and UID. The scheduler and kubelet pick a node, pull the image and start it. The final black node shows it Ready, back to 5 of 5.](../images/kubernetes-pod-replacement/1796029012174-572322355.png)

*The ReplicaSet does not wait for the old Pod to finish shutting down before it creates the new one.*

1. **The API server marks the Pod:** it sets `deletionTimestamp` and a grace period, 30 seconds by default. The Pod object still exists.
2. **Traffic stops:** the Pod is removed from the Service's EndpointSlices, so new requests go elsewhere.
3. **The kubelet shuts it down:** it runs any preStop hook, sends SIGTERM, waits for the grace period, then sends SIGKILL if needed.
4. **The ReplicaSet reacts straight away:** a Pod with a deletionTimestamp no longer counts as active, so it sees 4 of 5 and creates a new Pod object.
5. **Scheduling and start:** the scheduler picks a node, the kubelet pulls the image if needed, and the containers start.
6. **Back in service:** once the readiness probe passes, the new Pod joins the EndpointSlices and gets traffic.

> **Note**
> 
> Because of step 4, the old and new Pods overlap for a short time. Plan node capacity for that small bump.

---

## 3. Watching a Replacement Live

Open two terminals. In the first, watch the Pods. In the second, delete one. The outputs below are from a Kubernetes 1.31 cluster; your names and times will differ.

```bash
kubectl get pods -l app=video-encoder -w
```

*Terminal 1. Each status change prints a new line.*

```bash
kubectl delete pod video-encoder-5b7c9d6f84-k2m7x
```

*Terminal 2.*

```plaintext
video-encoder-5b7c9d6f84-k2m7x   1/1     Terminating         0          6h12m
video-encoder-5b7c9d6f84-tq8vn   0/1     Pending             0          0s
video-encoder-5b7c9d6f84-tq8vn   0/1     Pending             0          0s
video-encoder-5b7c9d6f84-tq8vn   0/1     ContainerCreating   0          0s
video-encoder-5b7c9d6f84-k2m7x   0/1     Terminating         0          6h12m
video-encoder-5b7c9d6f84-tq8vn   1/1     Running             0          8s
```

*Terminal 1 after the delete. The new Pod appears while the old one is still Terminating.*

The ReplicaSet records what it did as an event on itself, not on the Pod.

```bash
kubectl get events --field-selector involvedObject.kind=ReplicaSet --sort-by=.lastTimestamp
```

*The output below is trimmed to the latest event.*

```plaintext
LAST SEEN   TYPE     REASON             OBJECT                                MESSAGE
14s         Normal   SuccessfulCreate   replicaset/video-encoder-5b7c9d6f84   Created pod: video-encoder-5b7c9d6f84-tq8vn
```

The new name comes from the ReplicaSet name plus a random 5 character suffix. The middle part, `5b7c9d6f84`, is the pod template hash, which stays the same because the template did not change.

---

## 4. What Is New and What Is Lost

Compare old and new identities with custom columns, so you can see exactly what changed.

```bash
kubectl get pods -l app=video-encoder -o custom-columns=NAME:.metadata.name,UID:.metadata.uid,IP:.status.podIP,NODE:.spec.nodeName | head -3
```

```plaintext
NAME                             UID                                    IP            NODE
video-encoder-5b7c9d6f84-r8hzd   0c3e2a71-58d4-4b0e-9f6a-2d1b7c84e913   10.244.2.18   worker-2
video-encoder-5b7c9d6f84-tq8vn   9a41f6c2-7e0b-4d35-8c12-5f3e9b0a6d27   10.244.3.41   worker-3
```

| Item | After a container restart | After a Pod replacement |
|---|---|---|
| Pod name and UID | Same | New |
| Pod IP | Same | Usually new |
| Node | Same | Whichever node the scheduler picks |
| emptyDir volume data | Kept | Lost |
| Previous container logs | Available with logs --previous | Gone with the old Pod |
| PersistentVolumeClaim data | Kept | Kept, if the new Pod mounts the same claim |
| In memory state, open connections | Lost | Lost |

This table is the whole lesson in short. Anything that must survive a replacement has to live outside the Pod: in a PersistentVolume, a database, object storage like S3, or a log system that ships logs off the node.

---

## 5. Graceful Termination: Leaving Cleanly

A replacement is only safe if the old Pod can finish its work. Samar's encoder needed up to 6 minutes for a long lecture, but got 30 seconds by default before SIGKILL. Two settings fix that: a longer `terminationGracePeriodSeconds` and an app that stops taking new jobs on SIGTERM and finishes the current one.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: video-encoder
spec:
  replicas: 5
  selector:
    matchLabels:
      app: video-encoder
  template:
    metadata:
      labels:
        app: video-encoder
    spec:
      terminationGracePeriodSeconds: 420
      containers:
        - name: encoder
          image: registry.example.com/video-encoder:1.9.2
          env:
            - name: OUTPUT_BUCKET
              value: s3://lectures-encoded
          lifecycle:
            preStop:
              exec:
                command: ["sh", "-c", "sleep 5"]
          volumeMounts:
            - name: scratch
              mountPath: /tmp/work
          resources:
            requests:
              cpu: "2"
              memory: 2Gi
            limits:
              memory: 2Gi
      volumes:
        - name: scratch
          emptyDir:
            sizeLimit: 5Gi
```

*video-encoder.yaml. Finished files go straight to S3, emptyDir is only scratch space, and each Pod gets 7 minutes to finish its job.*

The short preStop sleep gives the EndpointSlice change a few seconds to reach every node before the app starts shutting down, so no new work is routed to a Pod that is leaving. The grace period clock includes the preStop time.

---

## 6. Quarantine Instead of Delete

When one Pod misbehaves, deleting it destroys the evidence. A better trick uses how ReplicaSets work. A ReplicaSet owns only Pods that match its selector. Change the Pod's label so it no longer matches, and the ReplicaSet lets it go and creates a replacement. If the Service uses the same label, the Pod also stops getting traffic.

![Quarantine flow. A black node says one Pod misbehaves, CPU stuck at 95%. It points to a yellow step, change its app label to app=video-encoder-debug. That leads to two white nodes: the ReplicaSet releases it and creates a replacement, and the Service drops it so there is no more user traffic. Both lead to a black node, debug calmly with logs and exec, then delete it.](../images/kubernetes-pod-replacement/1796029012994-720204856.png)

*Relabelling takes the Pod out of service without killing it, so you can still look inside.*

```bash
kubectl label pod video-encoder-5b7c9d6f84-x7wpd app=video-encoder-debug --overwrite
kubectl get pods -L app | grep video-encoder
```

*Take the stuck Pod out, then list Pods with their app label as a column.*

```plaintext
pod/video-encoder-5b7c9d6f84-x7wpd labeled
video-encoder-5b7c9d6f84-bn5lc   1/1     Running   0          6s     video-encoder
video-encoder-5b7c9d6f84-r8hzd   1/1     Running   0          2d     video-encoder
video-encoder-5b7c9d6f84-x7wpd   1/1     Running   0          2d     video-encoder-debug
```

The stuck Pod is still running, with no owner and no traffic. Now you can take `kubectl logs`, `kubectl exec` into it for a thread dump, or copy files out with `kubectl cp`. Delete it yourself when you are done, because nothing else will.

> **Note**
> 
> This works the other way too. A bare Pod whose labels match a ReplicaSet's selector gets adopted, and if that makes too many, the ReplicaSet deletes one. Keep labels unique per app.

---

## 7. Evictions, Drains and Disruption Budgets

Not every replacement starts with you. The kubelet evicts Pods when a node runs short of memory or disk, and `kubectl drain` evicts them before node maintenance or an autoscaler scale down. Either way, the ReplicaSet sees fewer active Pods and replaces them elsewhere.

```bash
kubectl get pods --field-selector=status.phase=Failed
kubectl delete pods --field-selector=status.phase=Failed
```

*Pods evicted by node pressure stay behind as Failed records. They no longer count, and you can clean them up.*

```plaintext
NAME                             READY   STATUS    RESTARTS   AGE
video-encoder-5b7c9d6f84-w2c9k   0/1     Evicted   0          3h
pod "video-encoder-5b7c9d6f84-w2c9k" deleted
```

For planned disruptions, a **PodDisruptionBudget** stops a drain from removing too many Pods at once. The Eviction API checks it; a plain `kubectl delete pod` does not.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: video-encoder
spec:
  minAvailable: 4
  selector:
    matchLabels:
      app: video-encoder
```

*video-encoder-pdb.yaml. A drain may evict only one encoder at a time and waits until its replacement is Ready.*

---

## 8. Samar's Fix, Done Properly

Samar sat down with the backend team and changed how the service handled replacement, one item at a time.

1. **Move state out:** finished videos go straight to S3; emptyDir holds only scratch files that can be rebuilt.
2. **Make jobs resumable:** the job queue only marks a job done after the S3 upload, so a replaced Pod's job is picked up again.
3. **Leave cleanly:** the encoder stops pulling jobs on SIGTERM, and the grace period went up to 420 seconds.
4. **Quarantine, do not delete:** the runbook now says relabel the stuck Pod and save evidence first.
5. **Protect maintenance:** a PodDisruptionBudget with minAvailable 4 keeps node drains from emptying the service.

```bash
#!/usr/bin/env bash
set -euo pipefail

pod="$1"
ns="${2:-default}"
dir="evidence-$pod-$(date +%Y%m%d-%H%M)"
mkdir -p "$dir"

kubectl -n "$ns" describe pod "$pod" > "$dir/describe.txt"
kubectl -n "$ns" logs "$pod" --all-containers > "$dir/logs.txt"
kubectl -n "$ns" logs "$pod" --all-containers --previous > "$dir/logs-previous.txt" 2>/dev/null || true
kubectl -n "$ns" label pod "$pod" app=video-encoder-debug --overwrite
echo "Evidence saved in $dir, Pod quarantined"
```

*quarantine.sh. Save the describe output and logs, then take the Pod out of rotation.*

The next freeze came on a Thursday. The on call engineer ran the script, the ReplicaSet had a replacement Ready in 9 seconds, and not a single teacher had to upload again. The saved thread dump showed a deadlock in the encoding library, which the team fixed with a version upgrade the same week.

> 💡 **What changed**
> 
> Replacement was always fast and reliable. What changed was that Samar stopped treating a Pod as something worth keeping, moved everything precious outside it, and only threw a Pod away after taking what was needed from it.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: a replacement is a new Pod with a new name, UID and usually IP.
- Reality: the ReplicaSet creates the new Pod while the old one is still Terminating.
- Reality: emptyDir data and old logs leave with the old Pod.
- Reality: Kubernetes never moves a running Pod between nodes.

**❌ Cons**

- Myth: Kubernetes restarts the same Pod after you delete it.
- Myth: the new Pod waits until the old one is fully gone.
- Myth: files written inside the Pod survive a replacement.
- Myth: Pods are live migrated to a healthy node.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting a broken Pod first | Logs and the stuck process are lost | Save evidence or relabel to quarantine |
| Keeping real data in emptyDir | Data vanishes on replacement | Use a PersistentVolume or object storage |
| Default 30 second grace for long jobs | Work is killed halfway through | Raise terminationGracePeriodSeconds and handle SIGTERM |
| Calling Pods by IP | Clients break when the IP changes | Always go through a Service |
| No PodDisruptionBudget | A drain can evict every replica at once | Set minAvailable or maxUnavailable |

---

## 10. Interview Questions on This Topic

These questions check whether you understand Pods as disposable.

| Question | What a strong answer includes |
|---|---|
| What happens when you delete a Pod owned by a ReplicaSet? | deletionTimestamp, graceful shutdown, a new Pod created right away, new name and IP |
| Restart vs replacement? | Restart keeps the Pod and emptyDir; replacement creates a new Pod and loses them |
| How do you debug one bad Pod without losing it? | Relabel it out of the selector, then logs, exec and cp |
| Does a PodDisruptionBudget stop kubectl delete pod? | No, only evictions through the Eviction API, such as drains |
| Can Kubernetes move a Pod to another node? | No, it deletes it and the controller creates a new one elsewhere |

#### A weak answer and a strong one

> If a Pod is deleted, Kubernetes brings it back automatically.

> The ReplicaSet notices the Pod has a deletionTimestamp, stops counting it and creates a new Pod from its template while the old one shuts down gracefully. The new Pod has a new name, UID and usually a new IP, and emptyDir data and old logs are gone. So I keep state outside the Pod, set a proper grace period, and when one Pod misbehaves I relabel it to quarantine it before deleting anything.

The strong answer explains the mechanism, names what is lost and gives a practical habit.

---

## 11. Try This Today

Use a free kind or minikube cluster; this takes about 20 minutes.

- **Set up:** `kubectl create deployment web --image=nginx:1.27 --replicas=3`.
- **Watch a replacement:** run `kubectl get pods -w` in one terminal and delete a Pod in another. Note when the new Pod appears.
- **Lose some data:** `kubectl exec` into a Pod, write a file under `/tmp`, delete the Pod, and check that the replacement does not have it.
- **Quarantine:** relabel one Pod with `app=web-debug --overwrite`, confirm a fourth Pod appears with `kubectl get pods -L app`, then delete the quarantined one.
- **Budget:** apply a PodDisruptionBudget with `minAvailable: 2` and try `kubectl drain` on a worker node of a multi node kind cluster.

---

## 12. Key Takeaways

- A replacement is a brand new Pod from the template, with a new name, UID and usually IP.
- The ReplicaSet creates it as soon as the old Pod has a deletionTimestamp, so both overlap briefly.
- emptyDir data, old logs and in memory state are lost; keep anything precious outside the Pod.
- Relabel a misbehaving Pod to quarantine it, and save evidence before deleting.
- PodDisruptionBudgets protect against drains and other evictions, not plain deletes.
- Next up is **Why Services?**, which shows how a Service gives clients one stable address even though Pod IPs change with every replacement.
