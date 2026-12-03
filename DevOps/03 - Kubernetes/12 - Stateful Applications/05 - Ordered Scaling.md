# Ordered Scaling

*Kubernetes › Stateful Applications*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-ordered-scaling

Aadhya was a platform engineer at a payments company in Chennai. Support agents searched customer transactions through a five node OpenSearch cluster running as a StatefulSet called `search` on EKS, with pods `search-0` to `search-4`. After a cost review, finance asked the team to cut the cluster to three nodes, a saving of about ₹1.6 lakh a month. Traffic had dropped after the festival season, so three nodes were plenty.

On a Thursday evening Aadhya ran `kubectl scale statefulset search --replicas=3`. Kubernetes removed `search-4`, waited for it to shut down, then removed `search-3`. Exactly as designed. But some indices kept one replica, and for a few shards the primary sat on `search-4` and the replica on `search-3`. Both copies vanished within two minutes. The cluster went red, two indices became unsearchable, and for 40 minutes support agents could not look up refunds for about 2,300 customers who were calling in.

![Map of this topic. A black header node, Ordered Scaling, points to a dashed box with six parts. Scale up, lowest new ordinal first. Scale down, highest ordinal first. The health rule, where unhealthy pods block scaling. Claims on scale down, whenScaled and reattach. Drain before you shrink, move data then scale. Interview questions, what they really ask.](../images/kubernetes-ordered-scaling/1796029111119-743992754.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Ordered Scaling Is

> 💡 **In one line**
> 
> Ordered scaling means a StatefulSet adds pods one at a time from the lowest new ordinal upwards, and removes them one at a time from the highest ordinal downwards, waiting for each step to finish before the next.

This is the same rule you saw in ordered deployment, applied to every change in the replica count. It comes from `podManagementPolicy: OrderedReady`, which is the default.

The big benefit is predictability. With a Deployment, you cannot know which pods a scale down will remove. With a StatefulSet you know exactly: going from 5 to 3 always removes `search-4` and then `search-3`. Aadhya's mistake was not knowing this. It was not using it.

---

## 2. Scaling Up: Lowest New Ordinal First

When replicas go up, the controller creates the missing ordinals in ascending order. Before creating each one, all existing pods with lower ordinals must be Running and Ready.

```bash
kubectl scale statefulset search --replicas=5
kubectl get pods -l app=search -w
```

*Scaling up from 3 to 5. Output from Aadhya's EKS cluster; your ages will differ.*

```plaintext
statefulset.apps/search scaled
NAME       READY   STATUS    RESTARTS   AGE
search-0   1/1     Running   0          6d
search-1   1/1     Running   0          6d
search-2   1/1     Running   0          6d
search-3   0/1     Pending   0          0s
search-3   0/1     ContainerCreating   0          3s
search-3   0/1     Running   0          9s
search-3   1/1     Running   0          48s
search-4   0/1     Pending   0          0s
search-4   0/1     ContainerCreating   0          2s
search-4   0/1     Running   0          8s
search-4   1/1     Running   0          45s
```

`search-4` was not even created until `search-3` joined the OpenSearch cluster and passed its readiness probe. For systems that rebalance data whenever a node joins, adding one member at a time keeps the rebalancing calm.

---

## 3. Scaling Down: Highest Ordinal First

When replicas go down, the controller removes pods in reverse order. It deletes the highest ordinal, waits until that pod is completely gone, and only then deletes the next one.

![Two rows showing both directions. Top row: scale 3 to 5 with kubectl scale, shown in black. search-3 is created and waits until Ready. search-4 is created only after search-3 is Ready, highlighted yellow. Bottom row: scale 5 to 3 with kubectl scale, in black. search-4 is removed first and fully shut down, highlighted yellow. Then search-3 is removed, and the claims stay behind.](../images/kubernetes-ordered-scaling/1796029112074-977271338.png)

*Up goes from low to high. Down goes from high to low. Always one at a time.*

```bash
kubectl scale statefulset search --replicas=3
kubectl get pods -l app=search -w
```

```plaintext
statefulset.apps/search scaled
NAME       READY   STATUS        RESTARTS   AGE
search-0   1/1     Running       0          6d
search-1   1/1     Running       0          6d
search-2   1/1     Running       0          6d
search-3   1/1     Running       0          6d
search-4   1/1     Terminating   0          6d
search-4   0/1     Terminating   0          6d
search-3   1/1     Terminating   0          6d
search-3   0/1     Terminating   0          6d
```

Each removal takes as long as the pod needs to shut down, up to its `terminationGracePeriodSeconds`. OpenSearch nodes usually stop in a few seconds, but a database flushing to disk can take much longer, and the whole scale down waits for it.

---

## 4. The Health Rule That Blocks Scaling

The ordering comes with a safety check. Before the controller changes any pod, every pod that should stay must be Running and Ready.

- **Scaling up:** if `search-1` is not Ready, `search-3` will not be created.
- **Scaling down:** if `search-0` fails after `search-4` is gone, the controller will not remove `search-3` until `search-0` is Running and Ready again.
- **Changing the target midway:** if you scale from 5 to 3 and then quickly back to 5, the controller simply works towards the latest number from wherever it is.

This is why a StatefulSet can look stuck with four pods after you asked for three. It is not broken. It is refusing to shrink a cluster that is already unhealthy.

```bash
kubectl get pods -l app=search
```

*You asked for 3 replicas a while ago, yet 4 pods remain.*

```plaintext
NAME       READY   STATUS             RESTARTS      AGE
search-0   0/1     CrashLoopBackOff   4 (31s ago)   6d
search-1   1/1     Running            0             6d
search-2   1/1     Running            0             6d
search-3   1/1     Running            0             6d
```

The scale down is waiting on `search-0`. Fix that pod and the controller removes `search-3` on its own.

---

## 5. What Happens to Data on Scale Down

Removing a pod does not remove its claim by default. The `persistentVolumeClaimRetentionPolicy.whenScaled` field decides.

| Setting | What happens to the claim | What happens later | Good for |
|---|---|---|---|
| whenScaled: Retain (default) | Kept, disk still billed | Same claim reattached with old data | Databases, search, queues |
| whenScaled: Delete | Deleted after the pod is gone | Fresh empty claim | Caches and data you can rebuild |
| whenDeleted: Retain (default) | Kept when the whole StatefulSet is deleted | Recreating the StatefulSet reattaches it | Anything you cannot rebuild |

This default saved Aadhya. The disks of `search-3` and `search-4` were still there, holding the missing shards.

```bash
kubectl get pvc -l app=search
```

```plaintext
NAME              STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
data-search-0     Bound    pvc-0b7e2c41-9d3a-4f8e-a1c6-2e5d8f7b9a10   200Gi      RWO            gp3            <unset>                 6d
data-search-1     Bound    pvc-4c91d5e8-2a7f-4b63-9e10-7f3a6c2d8b54   200Gi      RWO            gp3            <unset>                 6d
data-search-2     Bound    pvc-7a3f8e12-6c4b-4d95-b2a1-9e8c5f1d3a67   200Gi      RWO            gp3            <unset>                 6d
data-search-3     Bound    pvc-a2d6c9f3-8e1b-4a7d-9c54-1b6f4e2a8d93   200Gi      RWO            gp3            <unset>                 6d
data-search-4     Bound    pvc-e5b8a1d7-3f9c-4e26-8d71-5a2c9b6e4f08   200Gi      RWO            gp3            <unset>                 6d
```

Aadhya scaled back to 5. The controller recreated `search-3` and then `search-4`, each mounted its old claim, OpenSearch found the shard copies on disk, and the cluster turned green 12 minutes later. Retained claims turned a data loss incident into an outage.

---

## 6. Draining Data Before You Scale Down

Kubernetes only knows about pods. It does not know which OpenSearch node holds which shard, or which Kafka broker leads which partition. The fix is to use the predictable order: you know which pods will leave, so empty them first, then scale.

![Safe scale down in two rows. Top row: pick the target, 5 down to 3. Name the leavers, search-4 and search-3, highlighted yellow. Exclude them using the allocation exclude _name setting, also yellow. Bottom row: wait for zero shards on both leavers. Run kubectl scale with replicas=3. The cluster is green with no data lost, shown in black.](../images/kubernetes-ordered-scaling/1796029112918-591192701.png)

*Because the leavers are always the highest ordinals, you can empty them before Kubernetes removes them.*

With the API port forwarded using `kubectl port-forward svc/search 9200:9200`, this script tells OpenSearch to move every shard off the two leaving nodes and waits until they are empty.

```bash
#!/bin/bash
set -euo pipefail
OS="https://localhost:9200"
AUTH="admin:${OS_ADMIN_PASSWORD}"
curl -sk -u "$AUTH" -X PUT "$OS/_cluster/settings" \
  -H 'Content-Type: application/json' \
  -d '{"persistent":{"cluster.routing.allocation.exclude._name":"search-3,search-4"}}'
while true; do
  left=$(curl -sk -u "$AUTH" "$OS/_cat/shards?h=node" | awk '$1=="search-3" || $1=="search-4"' | wc -l)
  echo "shards still on search-3 and search-4: $left"
  [ "$left" -eq 0 ] && break
  sleep 30
done
curl -sk -u "$AUTH" "$OS/_cat/allocation?v&h=node,shards"
```

*drain.sh. Node names match pod names because the chart sets node.name from the pod name.*

```plaintext
{"acknowledged":true,"persistent":{"cluster":{"routing":{"allocation":{"exclude":{"_name":"search-3,search-4"}}}}},"transient":{}}
shards still on search-3 and search-4: 46
shards still on search-3 and search-4: 31
shards still on search-3 and search-4: 12
shards still on search-3 and search-4: 0
node     shards
search-0     38
search-1     37
search-2     37
search-3      0
search-4      0
```

Now `kubectl scale statefulset search --replicas=3` removes two empty nodes. Afterwards, clear the exclusion by setting it to `null`, so the names do not block future nodes with the same names.

> 💡 **The pattern behind it**
> 
> Ordered scaling gives you a promise about which pods leave. Turn that promise into a runbook: drain the highest ordinals inside the application, confirm they are empty, then scale. The same idea works for Kafka partition reassignment, Cassandra decommission and removing a member from an etcd or ZooKeeper quorum.

---

## 7. Autoscaling a StatefulSet

A HorizontalPodAutoscaler can target a StatefulSet because it has a scale subresource. The ordering rules still apply, so every change happens one pod at a time. The HPA, though, knows nothing about draining data. Use it only for stateful apps that rebalance safely on their own, and slow it down.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: search
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: StatefulSet
    name: search
  minReplicas: 3
  maxReplicas: 6
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
  behavior:
    scaleUp:
      policies:
        - type: Pods
          value: 1
          periodSeconds: 300
    scaleDown:
      stabilizationWindowSeconds: 1800
      policies:
        - type: Pods
          value: 1
          periodSeconds: 900
```

*hpa-search.yaml*

- **scaleUp policy:** at most one new pod every 5 minutes, giving each new node time to take on shards.
- **stabilizationWindowSeconds: 1800:** the HPA must see low load for 30 minutes before it shrinks anything.
- **scaleDown policy:** at most one pod removed every 15 minutes.

> **Note**
> 
> Aadhya did not enable the HPA for search in the end. Node removal needs the drain step, and a person running the runbook twice a year is safer than an autoscaler doing it at 3 AM.

---

## 8. Aadhya's Cluster, Shrunk Safely

1. **Check health:** `_cluster/health` must be green and all five pods Ready, or the scale down will stall anyway.
2. **Raise replicas:** set `number_of_replicas` to at least 1 on every index so no shard has a single copy.
3. **Drain the leavers:** run drain.sh to exclude `search-3` and `search-4` and wait for zero shards.
4. **Scale:** `kubectl scale statefulset search --replicas=3` and watch `search-4` then `search-3` terminate.
5. **Clean up:** clear the exclusion setting, confirm green, then delete `data-search-3` and `data-search-4` once a snapshot exists.

The second attempt ran on a Tuesday afternoon. Draining took 26 minutes, the scale down took under a minute, and support agents never saw a failed search. The cluster has run on three nodes since, and the ₹1.6 lakh monthly saving is real because the two leftover disks were deleted on purpose.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: scale down always removes the highest ordinals, so you can drain them first.
- Reality: Kubernetes knows nothing about shards or partitions; the app must move data.
- Reality: retained claims keep the data, and scaling back up reattaches it.
- Reality: an unhealthy remaining pod stops the scale down on purpose.

**❌ Cons**

- Myth: you cannot predict which StatefulSet pods a scale down removes.
- Myth: a StatefulSet moves data off a pod before removing it.
- Myth: scaling down deletes the removed pods' disks straight away.
- Myth: a scale down that stops halfway means the controller is broken.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scaling down without draining | Both copies of a shard or partition can vanish | Drain the highest ordinals in the app first |
| Removing several nodes with single copies of data | Data becomes unavailable or lost | Make sure every shard has a replica on a staying node |
| Deleting retained claims too quickly | No way back if the drain missed something | Delete old claims only after the cluster is healthy and backed up |
| Aggressive HPA on a stateful app | Constant rebalancing and risky removals at night | Slow policies, long stabilization, or manual scaling |
| Scaling while a pod is unhealthy | The scale down stalls halfway | Fix health first, then scale |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| In what order does a StatefulSet scale up and down? | Up ascending, down descending, one at a time, OrderedReady default |
| Why remove the highest ordinal first? | Predictable leavers, lower ordinals often hold roles like primary or seed |
| What blocks a scale down? | Any remaining pod not Running and Ready, slow termination |
| What happens to claims when you scale down? | Kept by default with whenScaled Retain, reattached on scale up |
| How do you shrink a data cluster safely? | Drain the leaving ordinals in the app, confirm empty, then scale |

#### A weak answer and a strong one

> StatefulSets scale one pod at a time, so scaling down is safe for databases.

> Scale up adds the lowest new ordinals one at a time, each waiting for the ones before to be Ready. Scale down removes the highest ordinal first and waits for it to fully stop, and it pauses if any remaining pod is unhealthy. Kubernetes does not move data, so for OpenSearch I exclude the leaving nodes from allocation, wait for zero shards, then scale. Claims are retained by default, which once let us recover shards just by scaling back up.

---

## 11. Try This Today

Use kind or minikube on your laptop. It is free and takes about 15 minutes.

- **Create a cluster:** `kind create cluster --name scale-lab`.
- **Deploy:** a StatefulSet `web` with 2 `nginx:1.27` replicas, a headless Service and a 1Gi `volumeClaimTemplate`.
- **Scale up:** `kubectl scale statefulset web --replicas=5` in one terminal and `kubectl get pods -w` in another. Note the order.
- **Scale down:** go back to 2 and watch `web-4`, `web-3` and `web-2` leave in that order.
- **Check claims:** `kubectl get pvc` still lists five claims. Scale to 5 again and confirm a file written in `web-4` is still there.
- **Block it:** break `web-0` with a bad readiness probe, then scale down and watch it stall.

---

## 12. Key Takeaways

- With OrderedReady, scale up adds pods from the lowest new ordinal upwards, one at a time.
- Scale down removes the highest ordinal first and waits for it to fully stop before the next.
- Any remaining pod that is not Running and Ready pauses scaling until it recovers.
- Claims of removed pods are kept by default and reattached when you scale back up.
- Kubernetes does not move application data, so drain the highest ordinals before you shrink.
- Next up is **Ordered Termination**, which looks at how StatefulSet pods shut down, what grace periods and preStop hooks do, and why deleting a StatefulSet gives no ordering guarantee.
