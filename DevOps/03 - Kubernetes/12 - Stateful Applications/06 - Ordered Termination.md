# Ordered Termination

*Kubernetes › Stateful Applications*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-ordered-termination

Yuvan was the platform engineer on night duty at a food delivery company in Hyderabad. Orders, rider assignments and payment events all flowed through a three broker Kafka cluster that ran as a StatefulSet on Kubernetes. One Sunday at 3 AM, a maintenance runbook needed the StatefulSet recreated to change a field that Kubernetes does not allow you to edit. The runbook said one thing: `kubectl delete statefulset kafka`, then apply the new manifest.

All three brokers received the stop signal within the same second. Each broker needed about 50 seconds to hand over leadership of its 1,800 partitions and flush data to disk, but the Pods had the default grace period of 30 seconds. Kubernetes killed them mid shutdown. When the new Pods came up, every broker ran log recovery, which took 52 minutes. About 2.3 lakh order events piled up, and riders in three cities saw assignments arrive late until the morning rush. The root cause was not Kafka. It was how the Pods were asked to leave.

![Map of this topic. A black header node reads Ordered Termination and points to six parts. Highest ordinal first, kafka-2 then 1 then 0. Watch it happen, scale, watch and wait. One Pod's shutdown, preStop, SIGTERM and SIGKILL. Tune the manifest, grace period, PDB and PVCs. The delete trap, no order on delete. Interview questions, what they really ask.](../images/kubernetes-ordered-termination/1796028748552-13622438.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Ordered Termination Means

> 💡 **In one line**
> 
> Ordered termination is the StatefulSet guarantee that, under the default OrderedReady policy, Pods are removed from the highest ordinal to the lowest, one at a time, and each Pod must be completely shut down before the next one starts terminating.

A StatefulSet gives every Pod a stable name with a number at the end: `kafka-0`, `kafka-1`, `kafka-2`. That number is the **ordinal**. Pods are created in increasing order, and they are removed in decreasing order. So `kafka-2` leaves first and `kafka-0`, which many clustered apps treat as the seed or first member, leaves last.

Why does this matter? Databases, message brokers and consensus systems like etcd, ZooKeeper, Kafka and Elasticsearch keep shared state across members. If every member stops at once, nobody is left to take over leadership, replicate the last writes or keep a quorum. Stopping them one by one lets the survivors absorb the change gracefully.

> A Deployment asks how many Pods should run. A StatefulSet also cares which Pod leaves first.

---

## 2. The Rule: Highest Ordinal First, One at a Time

The behaviour comes from the `podManagementPolicy` field. It has two values.

- **OrderedReady:** the default. On scale down, the controller terminates the highest ordinal Pod and waits until it is completely gone before touching the next one. On scale up, each new Pod must be Running and Ready before the next is created.
- **Parallel:** the controller creates or deletes all affected Pods at the same time without waiting. Faster, but you lose the ordering guarantee.

There is one more rule that surprises people. During a scale down under OrderedReady, the controller will not terminate a Pod while any of its lower ordinal Pods is unhealthy. If you scale from 3 to 1 and `kafka-0` crashes after `kafka-2` has gone, the controller waits until `kafka-0` is Running and Ready again before it removes `kafka-1`. This protects you from shrinking a cluster that is already in trouble.

Rolling updates use the same order. With the default `RollingUpdate` strategy, the controller replaces Pods from the highest ordinal to the lowest, one at a time, and waits for each updated Pod to be Running and Ready before moving on.

---

## 3. What Happens Inside One Pod's Shutdown

Ordering decides *which* Pod stops next. The shutdown of each single Pod follows the normal Kubernetes termination sequence, and knowing it is what lets you tune it.

![Shutdown of one Pod in two rows. First row: a delete request sets the deletionTimestamp, then the endpoint is marked not ready so traffic stops arriving, then the preStop hook runs first if defined, shown in yellow. Second row: SIGTERM is sent and the app flushes and exits, shown in yellow, then the grace period ends with a default of 30 seconds, then SIGKILL is sent only if a container is still running, shown in black.](../images/kubernetes-ordered-termination/1796028749268-524317009.png)

*Every Pod in the ordered sequence goes through these same steps.*

1. The API server sets a `deletionTimestamp` on the Pod and it shows as *Terminating*.
2. The EndpointSlice controller marks the Pod's endpoint as not ready, so Services stop sending it new traffic. This happens in parallel with the next steps, not before them.
3. The kubelet runs the `preStop` hook of each container, if one is defined.
4. After the hook finishes, the kubelet sends `SIGTERM` to process ID 1 in each container.
5. The kubelet waits up to `terminationGracePeriodSeconds`, counted from the start of the shutdown, so the preStop hook uses up part of the same budget.
6. Any container still running when time is up receives `SIGKILL`, which cannot be caught or delayed.

If a preStop hook is still running when the grace period ends, the kubelet grants a one time extra 2 seconds and then kills the container. If the Pod uses native sidecar containers, the kubelet stops them only after the main containers have exited, and in the reverse order of how they are listed.

> **Note**
> 
> Only the ordering between Pods is a StatefulSet feature. Grace periods, preStop hooks and signals apply to every Pod in Kubernetes, whichever controller created it.

---

## 4. The Trap: Deleting a StatefulSet Has No Order

This is exactly what hurt Yuvan. The Kubernetes documentation states that StatefulSets give **no guarantee** about the order in which Pods terminate when the StatefulSet object itself is deleted. A `kubectl delete statefulset` triggers cascading deletion, and the garbage collector removes the Pods without waiting for one to finish before starting the next. To get an ordered, graceful shutdown, scale the StatefulSet to 0 first and delete it after the Pods are gone.

| How Pods leave | Order you get | Respects PodDisruptionBudget? |
|---|---|---|
| Scale down with OrderedReady | Highest ordinal first, one at a time | No, it is not an eviction |
| Scale down with Parallel | All affected Pods at once | No |
| Rolling update (RollingUpdate) | Highest ordinal first, one at a time | No |
| kubectl delete statefulset | No ordering guarantee | No |
| kubectl drain on a node | Only the Pods on that node, via eviction | Yes, evictions check the PDB |
| Force delete a Pod | Immediate, no waiting at all | No |

Notice the last column. A PodDisruptionBudget protects you during voluntary disruptions that go through the Eviction API, like node drains and cluster autoscaler scale downs. It does not slow down your own scale or delete commands. Ordered termination and PDBs solve different problems, and a stateful app usually wants both.

---

## 5. Hands On: Watching an Ordered Shutdown

Start by checking which policy and grace period your StatefulSet actually has. The outputs below are from a kubeadm cluster running Kubernetes 1.34; names and ages on your cluster will differ.

```bash
kubectl -n streaming get statefulset kafka \
  -o jsonpath='{.spec.podManagementPolicy}{" "}{.spec.template.spec.terminationGracePeriodSeconds}{"\n"}'
```

*Prints the Pod management policy and the grace period in seconds.*

```plaintext
OrderedReady 30
```

Open a second terminal and watch the Pods with event types shown. The `--output-watch-events` flag prints ADDED, MODIFIED and DELETED, so you can see exactly when each Pod is truly gone.

```bash
kubectl -n streaming get pods -l app=kafka -w --output-watch-events
```

In the first terminal, scale to zero.

```bash
kubectl -n streaming scale statefulset kafka --replicas=0
```

```plaintext
statefulset.apps/kafka scaled
```

The watch terminal now shows the order clearly.

```plaintext
EVENT      NAME      READY   STATUS        RESTARTS   AGE
ADDED      kafka-0   1/1     Running       0          6d2h
ADDED      kafka-1   1/1     Running       0          6d2h
ADDED      kafka-2   1/1     Running       0          6d2h
MODIFIED   kafka-2   1/1     Terminating   0          6d2h
MODIFIED   kafka-2   0/1     Terminating   0          6d2h
DELETED    kafka-2   0/1     Terminating   0          6d2h
MODIFIED   kafka-1   1/1     Terminating   0          6d2h
MODIFIED   kafka-1   0/1     Terminating   0          6d2h
DELETED    kafka-1   0/1     Terminating   0          6d2h
MODIFIED   kafka-0   1/1     Terminating   0          6d2h
MODIFIED   kafka-0   0/1     Terminating   0          6d2h
DELETED    kafka-0   0/1     Terminating   0          6d2h
```

`kafka-1` does not even start terminating until `kafka-2` shows DELETED. That gap is ordered termination working. Only now is it safe to remove the StatefulSet object.

![Safe teardown in two rows. First row: scale to 0 sets replicas to zero, then kafka-2 stops and is fully gone first, then kafka-1 stops only after kafka-2, both in yellow. Second row: kafka-0 stops last, in yellow, then the StatefulSet is deleted with nothing left to kill, then a clean restart with no log recovery, shown in black.](../images/kubernetes-ordered-termination/1796028750049-85867472.png)

*Scale to zero first, delete second. The order comes from the scale, not from the delete.*

---

## 6. Tuning the Manifest for Clean Shutdowns

Ordering only helps if each Pod gets enough time to finish its own shutdown. Here is the StatefulSet Yuvan's team runs now.

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: kafka
  namespace: streaming
spec:
  serviceName: kafka-headless
  replicas: 3
  podManagementPolicy: OrderedReady
  persistentVolumeClaimRetentionPolicy:
    whenDeleted: Retain
    whenScaled: Retain
  selector:
    matchLabels:
      app: kafka
  template:
    metadata:
      labels:
        app: kafka
    spec:
      terminationGracePeriodSeconds: 120
      containers:
        - name: kafka
          image: apache/kafka:3.9.1
          ports:
            - containerPort: 9092
          lifecycle:
            preStop:
              exec:
                command: ["sh", "-c", "sleep 5"]
          volumeMounts:
            - name: data
              mountPath: /var/lib/kafka/data
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes: ["ReadWriteOnce"]
        resources:
          requests:
            storage: 50Gi
```

*A StatefulSet tuned for slow, careful shutdowns.*

- **podManagementPolicy: OrderedReady:** written out even though it is the default, so nobody flips it to Parallel without a review. The field cannot be changed after creation anyway.
- **terminationGracePeriodSeconds: 120:** measured, not guessed. The team timed a controlled shutdown at about 50 seconds and gave it more than double.
- **preStop sleep 5:** gives the endpoint update a few seconds to reach clients before SIGTERM arrives. It counts against the 120 seconds.
- **persistentVolumeClaimRetentionPolicy:** `Retain` for both cases keeps the PVCs, and so the data, when the StatefulSet is deleted or scaled down. This is also the default.

Add a PodDisruptionBudget so that node drains and autoscaler activity never take out more than one broker at a time.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: kafka-pdb
  namespace: streaming
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: kafka
```

---

## 7. Yuvan's Maintenance Night, Replayed Properly

Two weeks later the same change had to be made again. This time the runbook was a script, reviewed and tested on staging first.

```bash
#!/usr/bin/env bash
set -euo pipefail

NS="streaming"
STS="kafka"

kubectl -n "$NS" scale statefulset "$STS" --replicas=0

while [ "$SECONDS" -lt 600 ]; do
  left=$(kubectl -n "$NS" get pods -l app="$STS" -o name | wc -l | tr -d ' ')
  if [ "$left" -eq 0 ]; then
    echo "All $STS pods stopped after ${SECONDS}s"
    kubectl -n "$NS" delete statefulset "$STS"
    exit 0
  fi
  echo "Waiting, $left pod(s) still present"
  sleep 10
done

echo "Pods did not stop within 10 minutes, not deleting" >&2
exit 1
```

*teardown.sh scales to zero, waits until every Pod is gone and only then deletes the StatefulSet. It gives up safely after 10 minutes.*

```plaintext
statefulset.apps/kafka scaled
Waiting, 3 pod(s) still present
Waiting, 3 pod(s) still present
Waiting, 3 pod(s) still present
Waiting, 3 pod(s) still present
Waiting, 3 pod(s) still present
Waiting, 2 pod(s) still present
Waiting, 2 pod(s) still present
Waiting, 2 pod(s) still present
Waiting, 2 pod(s) still present
Waiting, 1 pod(s) still present
Waiting, 1 pod(s) still present
Waiting, 1 pod(s) still present
Waiting, 1 pod(s) still present
All kafka pods stopped after 131s
statefulset.apps "kafka" deleted
```

1. **Scale to zero:** `kafka-2` handed its partition leadership to the other brokers and exited cleanly in about 45 seconds.
2. **Next broker:** `kafka-1` started its shutdown only after `kafka-2` was deleted, and finished in about 40 seconds.
3. **Last broker:** `kafka-0` stopped last. Total shutdown was 2 minutes 11 seconds.
4. **Delete and reapply:** the old object went away and the new manifest was applied. The PVCs were retained, so the new Pods reattached the same data.
5. **Verify:** the brokers started without log recovery and consumers were caught up in about 4 minutes.

> 💡 **What changed**
> 
> Same cluster, same Kafka, same change. The difference was letting Kubernetes stop the brokers in order with enough time each, instead of deleting the StatefulSet and hoping. A 52 minute outage became a 6 minute maintenance window.

---

## 8. Common Myths

**✅ Pros**

- Reality: only scale down and rolling updates follow ordinal order; deleting the StatefulSet object gives no ordering guarantee.
- Reality: the preStop hook runs inside the grace period, so a long hook leaves less time for the app.
- Reality: a PodDisruptionBudget only guards evictions, such as node drains, not your own scale or delete commands.
- Reality: force deleting a StatefulSet Pod can let two Pods with the same identity run at once during a network split.

**❌ Cons**

- Myth: kubectl delete statefulset always stops Pods from the highest ordinal down.
- Myth: the preStop hook gets its own time on top of the grace period.
- Myth: a PDB with maxUnavailable 1 makes every shutdown happen one Pod at a time.
- Myth: --grace-period=0 --force is a safe shortcut for a slow StatefulSet Pod.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting the StatefulSet directly | Pods can stop together and lose quorum or unflushed data | Scale to 0, wait for Pods to go, then delete |
| Keeping the 30 second default grace period | Slow apps get SIGKILL mid shutdown | Time a real shutdown and set the grace period above it |
| Starting the app through sh -c without exec | SIGTERM goes to the shell and never reaches the app | Use exec in the entrypoint or run the binary directly |
| Using Parallel for a quorum based app | Several members stop at once | Keep OrderedReady for databases and brokers |
| Force deleting a stuck Pod first | Two Pods can claim the same identity and storage | Find out why it is stuck and check the node first |

---

## 10. Interview Questions on This Topic

Stateful workloads come up in mid level and senior DevOps interviews, often as a scenario question.

| Question | What a strong answer includes |
|---|---|
| In what order are StatefulSet Pods terminated? | Highest ordinal first, one at a time, each fully gone before the next, under OrderedReady |
| Does deleting a StatefulSet terminate Pods in order? | No guarantee; scale to 0 first, then delete |
| What is the difference between OrderedReady and Parallel? | Waiting for each Pod versus acting on all at once; immutable after creation |
| Walk through a Pod's termination | deletionTimestamp, endpoint not ready, preStop, SIGTERM, grace period, SIGKILL |
| How do you protect a stateful app during node drains? | PodDisruptionBudget, because drains use the Eviction API |

#### A weak answer and a strong one

> StatefulSet Pods are deleted in reverse order, so you just delete the StatefulSet and Kubernetes handles it.

> Under the default OrderedReady policy, scale down and rolling updates go from the highest ordinal to the lowest, and each Pod must be fully terminated before the next starts. Deleting the StatefulSet itself gives no ordering guarantee, so I scale to zero first and delete after. Each Pod still follows the normal sequence of preStop, SIGTERM and SIGKILL after the grace period, so I size terminationGracePeriodSeconds from a measured shutdown and add a PDB for node drains. We used this to turn a 52 minute Kafka recovery into a clean 2 minute shutdown.

The strong answer knows the delete trap, which is exactly what interviewers probe for, and connects the theory to the per Pod sequence and a real result.

---

## 11. Try This Today

You can see ordered termination with a free local cluster in about 20 minutes.

- **Create a cluster:** install kind and run `kind create cluster --name lab`.
- **Deploy a StatefulSet:** apply a 3 replica StatefulSet of `nginx:1.27` with a headless Service, and add a preStop hook of `sleep 10` so each shutdown is easy to see.
- **Watch:** run `kubectl get pods -w --output-watch-events` in a second terminal.
- **Compare:** scale to 0 and note the order, scale back to 3, then delete the StatefulSet directly and compare what the watch shows.
- **Clean up:** run `kind delete cluster --name lab`.

---

## 12. Key Takeaways

- Under OrderedReady, StatefulSet scale down and rolling updates remove Pods from the highest ordinal to the lowest, one at a time.
- Deleting the StatefulSet object gives no ordering guarantee, so scale to zero first and delete afterwards.
- Each Pod still follows preStop, SIGTERM, the grace period and SIGKILL, and the preStop hook uses part of the grace period.
- Set terminationGracePeriodSeconds from a measured shutdown, not the 30 second default.
- PodDisruptionBudgets protect against evictions like node drains, not against your own commands.
- Next up is **DaemonSet**, which runs exactly one copy of a Pod on every node for agents like log collectors and monitoring exporters.
