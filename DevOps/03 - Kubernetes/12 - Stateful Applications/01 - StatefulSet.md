# StatefulSet

*Kubernetes › Stateful Applications*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-statefulset

Charvi was a platform engineer at an online exam company in Chennai. Results, answer sheets and timers lived in a three member MongoDB replica set, and the previous engineer had run it on Kubernetes as a normal Deployment with 3 replicas. The first attempt used one shared PersistentVolumeClaim, and two of the three Pods sat in `ContainerCreating` forever with a *Multi-Attach error*, because an EBS volume can attach to only one node. The quick fix was `emptyDir`. It worked, so everyone moved on.

Then came a Sunday mock test with 12,000 students. At 10:05 AM a planned node upgrade replaced two of the Pods. They came back with new random names like `mongo-7f9c6d5b8-x2kqp`, new IPs and empty disks. The replica set config still pointed at the old Pod IPs, so there was no primary. For 40 minutes nobody could submit an answer. Charvi spent that time on a call with a very unhappy head of product.

The Deployment had done exactly what it promised: keep 3 identical, replaceable Pods running. A database is not identical or replaceable. Each member has a name the others know and data that is its own. Kubernetes has a separate controller for that.

![Map of this topic. At the top is a black header node, StatefulSet, pointing to six parts. Stable identity, mongo-0, 1 and 2. Ordered rollouts, scale and partition. Why not a Deployment, names and disks change. StatefulSet at work, Charvi's exam night. The manifest, Service and claims. And interview questions, what they really ask.](../images/kubernetes-statefulset/1796028966060-26110616.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a StatefulSet Is

> 💡 **In one line**
> 
> A StatefulSet is a workload controller that runs a set of Pods where each Pod gets a fixed ordinal name, its own persistent volume and a stable DNS entry, and Pods are created, scaled and updated in a predictable order.

A Deployment treats Pods like cattle. Any Pod can replace any other, names are random, and they all share the same volumes if you give them any. A StatefulSet treats each Pod as a numbered member: `mongo-0`, `mongo-1`, `mongo-2`. If `mongo-1` dies, the replacement is again called `mongo-1` and mounts the same disk.

Typical users are databases (PostgreSQL, MySQL, MongoDB), message brokers (Kafka, RabbitMQ), search engines (Elasticsearch, OpenSearch) and coordination systems (ZooKeeper, etcd). In production, many teams run these through an operator, which itself creates StatefulSets underneath.

---

## 2. Deployment vs StatefulSet

|  | Deployment | StatefulSet |
|---|---|---|
| Pod names | Random suffix, like web-5d8f7c9b6-k2xqp | Ordinal, like mongo-0, mongo-1 |
| Storage | All Pods share the volumes in the template | Each Pod gets its own PVC from volumeClaimTemplates |
| Network identity | Reached through a normal Service | Stable per Pod DNS through a headless Service |
| Startup order | All at once | 0, then 1, then 2 by default |
| Scale down | Any Pod can be removed | Highest ordinal removed first |
| Rolling update | New ReplicaSet, surge Pods | Pod by Pod, highest ordinal first, supports partition |
| Good for | Stateless APIs, web apps, workers | Databases, brokers, clustered stores |

---

## 3. The Three Guarantees

![A StatefulSet named mongo with 3 replicas, shown as a black node at the top. It creates three Pods highlighted in yellow: mongo-0 with DNS name mongo-0.mongo, mongo-1 with mongo-1.mongo and mongo-2 with mongo-2.mongo. Each Pod has its own white PersistentVolumeClaim below it: data-mongo-0, data-mongo-1 and data-mongo-2, each its own 20Gi disk.](../images/kubernetes-statefulset/1796028967337-180689507.png)

*Every Pod has a fixed name, a fixed DNS entry and a disk that follows it.*

- **Stable identity:** Pod names are `<statefulset>-<ordinal>`, from 0 to replicas minus 1. The name survives restarts and rescheduling to another node.
- **Stable storage:** `volumeClaimTemplates` creates one PVC per Pod, named `<template>-<pod>`, such as `data-mongo-1`. A replacement Pod with the same name binds the same PVC.
- **Ordered operations:** with the default `OrderedReady` policy, Pod N+1 is created only after Pod N is Running and Ready, and scale down goes from the highest ordinal downwards.

The network side needs a **headless Service**, one with `clusterIP: None`, named in the StatefulSet's `serviceName`. It gives every Pod a DNS name like `mongo-0.mongo.exams.svc.cluster.local`. The next lesson goes deep into how that works.

---

## 4. The Manifest

This is the manifest Charvi wrote to replace the Deployment. It assumes a StorageClass named `gp3` backed by the EBS CSI driver.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: mongo
  namespace: exams
spec:
  clusterIP: None
  selector:
    app: mongo
  ports:
    - name: mongo
      port: 27017
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: mongo
  namespace: exams
spec:
  serviceName: mongo
  replicas: 3
  podManagementPolicy: OrderedReady
  selector:
    matchLabels:
      app: mongo
  updateStrategy:
    type: RollingUpdate
    rollingUpdate:
      partition: 0
  persistentVolumeClaimRetentionPolicy:
    whenDeleted: Retain
    whenScaled: Retain
  template:
    metadata:
      labels:
        app: mongo
    spec:
      terminationGracePeriodSeconds: 30
      containers:
        - name: mongod
          image: mongo:8.0.4
          args: ["--replSet", "rs0", "--bind_ip_all"]
          ports:
            - containerPort: 27017
              name: mongo
          readinessProbe:
            exec:
              command: ["mongosh", "--quiet", "--eval", "db.adminCommand('ping').ok"]
            initialDelaySeconds: 10
            periodSeconds: 10
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
          volumeMounts:
            - name: data
              mountPath: /data/db
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes: ["ReadWriteOnce"]
        storageClassName: gp3
        resources:
          requests:
            storage: 20Gi
```

*A headless Service plus a StatefulSet. Every field that makes it stateful is explained below.*

- **serviceName:** the headless Service that owns the Pod DNS names. It must exist; Kubernetes does not create it for you.
- **podManagementPolicy:** `OrderedReady` (default) or `Parallel`, which starts and stops Pods together.
- **updateStrategy:** `RollingUpdate` with an optional `partition`, or `OnDelete`, where Pods update only when you delete them.
- **persistentVolumeClaimRetentionPolicy:** whether PVCs are deleted when the StatefulSet is deleted or scaled down. `Retain` is the default for both, and the safe choice for databases.
- **volumeClaimTemplates:** the PVC blueprint. Each Pod gets its own claim, here 20Gi of ReadWriteOnce storage.

---

## 5. Watching It Come Up

```bash
kubectl create namespace exams
kubectl apply -f mongo.yaml
kubectl get pods -n exams -l app=mongo -w
```

*`-w` streams changes, so you can see the ordered startup.*

On an EKS cluster the stream looks like this; ages will differ.

```plaintext
NAME      READY   STATUS              RESTARTS   AGE
mongo-0   0/1     Pending             0          0s
mongo-0   0/1     ContainerCreating   0          4s
mongo-0   0/1     Running             0          19s
mongo-0   1/1     Running             0          31s
mongo-1   0/1     Pending             0          0s
mongo-1   0/1     ContainerCreating   0          5s
mongo-1   0/1     Running             0          18s
mongo-1   1/1     Running             0          30s
mongo-2   0/1     Pending             0          0s
mongo-2   0/1     ContainerCreating   0          4s
mongo-2   0/1     Running             0          20s
mongo-2   1/1     Running             0          32s
```

`mongo-1` did not even start until `mongo-0` passed its readiness probe. Now look at the claims:

```bash
kubectl get pvc -n exams
```

```plaintext
NAME           STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
data-mongo-0   Bound    pvc-3f1c9a2e-7b4d-4e0a-9c1f-2d8e6a5b4c31   20Gi       RWO            gp3            <unset>                 2m
data-mongo-1   Bound    pvc-8a2d4c6e-1f3b-4a5c-8e7d-9b0c1a2f3e45   20Gi       RWO            gp3            <unset>                 90s
data-mongo-2   Bound    pvc-c7e5b3a1-9d2f-4b6e-a8c0-4f1e2d3c5b67   20Gi       RWO            gp3            <unset>                 58s
```

Finally, Charvi initialised the replica set using the stable DNS names instead of Pod IPs. This is the step that would have saved the mock test.

```bash
kubectl exec -n exams mongo-0 -- mongosh --quiet --eval 'rs.initiate({_id: "rs0", members: [{_id: 0, host: "mongo-0.mongo.exams.svc.cluster.local:27017"}, {_id: 1, host: "mongo-1.mongo.exams.svc.cluster.local:27017"}, {_id: 2, host: "mongo-2.mongo.exams.svc.cluster.local:27017"}]})'
```

```plaintext
{
  ok: 1,
  '$clusterTime': {
    clusterTime: Timestamp({ t: 1764483912, i: 1 }),
    signature: {
      hash: Binary.createFromBase64('AAAAAAAAAAAAAAAAAAAAAAAAAAA=', 0),
      keyId: Long('0')
    }
  },
  operationTime: Timestamp({ t: 1764483912, i: 1 })
}
```

Give the members about 15 seconds to hold an election, then ask each one for its state.

```bash
kubectl exec -n exams mongo-0 -- mongosh --quiet --eval 'rs.status().members.map(m => m.name + " " + m.stateStr)'
```

```plaintext
[
  'mongo-0.mongo.exams.svc.cluster.local:27017 PRIMARY',
  'mongo-1.mongo.exams.svc.cluster.local:27017 SECONDARY',
  'mongo-2.mongo.exams.svc.cluster.local:27017 SECONDARY'
]
```

> **Note**
> 
> This lab skips authentication to stay short. A production MongoDB needs a keyFile or x.509 between members, user accounts and backups, which is why most teams use an operator on top of the StatefulSet.

---

## 6. Scaling and What Happens to Disks

```bash
kubectl scale statefulset/mongo -n exams --replicas=5
kubectl scale statefulset/mongo -n exams --replicas=3
kubectl get pvc -n exams
```

*Scale up adds mongo-3 then mongo-4. Scale down removes mongo-4 first, then mongo-3.*

```plaintext
statefulset.apps/mongo scaled
statefulset.apps/mongo scaled
NAME           STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
data-mongo-0   Bound    pvc-3f1c9a2e-7b4d-4e0a-9c1f-2d8e6a5b4c31   20Gi       RWO            gp3            <unset>                 41m
data-mongo-1   Bound    pvc-8a2d4c6e-1f3b-4a5c-8e7d-9b0c1a2f3e45   20Gi       RWO            gp3            <unset>                 40m
data-mongo-2   Bound    pvc-c7e5b3a1-9d2f-4b6e-a8c0-4f1e2d3c5b67   20Gi       RWO            gp3            <unset>                 40m
data-mongo-3   Bound    pvc-1b9e7d5c-3a8f-4c2e-b6d4-8e0f2a4c6d89   20Gi       RWO            gp3            <unset>                 3m
data-mongo-4   Bound    pvc-5d3b1f9e-7c6a-4e8d-a2b0-c4e6f8a0b2d1   20Gi       RWO            gp3            <unset>                 2m
```

The Pods are gone but `data-mongo-3` and `data-mongo-4` are still there, because `whenScaled: Retain`. If you scale back to 5, those Pods mount their old data again. That is safe, but it also means you keep paying for the EBS volumes until you delete the claims yourself.

Scaling the StatefulSet only changes Pods. It does not add the new members to the MongoDB replica set or remove them. The application, or its operator, must handle membership.

---

## 7. Rolling Updates and Partitions

A StatefulSet updates one Pod at a time, from the highest ordinal down to 0, waiting for each to be Ready. A `partition` lets you stop part way: only Pods with an ordinal greater than or equal to the partition get the new template. That is a built in canary for databases.

![Two rows showing a partitioned rolling update. Top row: a new image is set with partition 2. Only mongo-2 is updated first, highlighted in yellow. The team checks it, logs, replication lag and errors. Bottom row: the partition is lowered to 0 to release the rest, highlighted in yellow. mongo-1 then mongo-0 are updated one at a time. All Pods updated, highest ordinal first, shown in black as the final outcome.](../images/kubernetes-statefulset/1796028968346-309730697.png)

*A partition lets one member run the new version before the rest follow.*

```bash
kubectl patch statefulset mongo -n exams -p '{"spec":{"updateStrategy":{"rollingUpdate":{"partition":2}}}}'
kubectl set image statefulset/mongo -n exams mongod=mongo:8.0.9
kubectl get pods -n exams -l app=mongo -o custom-columns='NAME:.metadata.name,IMAGE:.spec.containers[0].image'
```

*Patch the partition first, then change the image, then check which Pods run which version.*

```plaintext
statefulset.apps/mongo patched
statefulset.apps/mongo image updated
NAME      IMAGE
mongo-0   mongo:8.0.4
mongo-1   mongo:8.0.4
mongo-2   mongo:8.0.9
```

```bash
kubectl patch statefulset mongo -n exams -p '{"spec":{"updateStrategy":{"rollingUpdate":{"partition":0}}}}'
kubectl rollout status statefulset/mongo -n exams
```

```plaintext
statefulset.apps/mongo patched
Waiting for 1 pods to be ready...
Waiting for partitioned roll out to finish: 2 out of 3 new pods have been updated...
partitioned roll out complete: 3 new pods have been updated...
```

---

## 8. Charvi's Exam Night, Replayed

1. **Move off the Deployment:** a headless Service plus a StatefulSet with `volumeClaimTemplates`, one 20Gi gp3 disk per member.
2. **Use names, not IPs:** initialise the replica set with `mongo-N.mongo.exams.svc.cluster.local` hosts.
3. **Protect members:** a PodDisruptionBudget with `maxUnavailable: 1`, so a node upgrade takes down one member at a time.
4. **Spread them:** a topology spread constraint on the zone label so each member lives in a different zone.
5. **Upgrade carefully:** partition 2 first, watch replication lag, then partition 0.

A month later the cloud team ran the same kind of node upgrade during a weekday practice test. `mongo-2` was drained, MongoDB elected a new primary in about 10 seconds, and the Pod came back on a new node as `mongo-2`, mounted `data-mongo-2` and caught up from the oplog. Students saw one slow save at most.

> 💡 **What changed**
> 
> The database did not change and neither did the cluster. Charvi only stopped pretending that three database members were interchangeable. Fixed names and fixed disks let MongoDB do its own recovery.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: a StatefulSet gives identity and disks; replication and failover come from the app or an operator.
- Reality: deleting a StatefulSet keeps the PVCs by default, so the data is still there.
- Reality: stateless apps are simpler and faster to roll out as Deployments.
- Reality: StatefulSet Pods still move between nodes; the disk follows them within its zone.

**❌ Cons**

- Myth: a StatefulSet makes any database highly available by itself.
- Myth: deleting a StatefulSet always wipes the data.
- Myth: every app with a database connection needs a StatefulSet.
- Myth: StatefulSet Pods are pinned to one node forever.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting the headless Service | Pods have no stable DNS names | Create it and set serviceName to its name |
| Using Pod IPs in cluster config | Members are lost after any restart | Use mongo-0.mongo.ns.svc.cluster.local style names |
| Changing volumeClaimTemplates and applying | The API rejects changes to volumeClaimTemplates | Resize PVCs directly or recreate with care |
| Expecting scale down to free disks | Old PVCs keep costing money | Delete unused PVCs or set whenScaled: Delete |
| Force deleting a stuck Pod on a lost node | Two Pods with the same identity can run | Confirm the node is really down first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Deployment vs StatefulSet? | Ordinal names, per Pod PVCs, stable DNS, ordered operations |
| Why a headless Service? | clusterIP None gives each Pod its own DNS record |
| What happens to PVCs on scale down? | Retained by default; persistentVolumeClaimRetentionPolicy can delete |
| How do you canary a StatefulSet? | RollingUpdate with partition, then lower it |
| OrderedReady vs Parallel? | One by one waiting for Ready, versus all at once |

#### A weak answer and a strong one

> A StatefulSet is used for databases because it saves the data.

> A StatefulSet gives each Pod an ordinal name, its own PVC from volumeClaimTemplates and a stable DNS name through a headless Service, and it creates, scales and updates Pods in order. It does not replicate data; MongoDB or an operator does that. We moved a replica set from a Deployment with emptyDir to a StatefulSet, used DNS names in rs.initiate, and node upgrades stopped causing outages.

The strong answer lists the guarantees, is clear about what a StatefulSet does not do and ends with a real migration.

---

## 11. Try This Today

Use kind, which is free, runs in Docker and ships a default StorageClass called `standard`.

- **Create a cluster:** `kind create cluster --name sts` and `kubectl create namespace exams`.
- **Deploy:** apply the manifest from section 4 with `storageClassName: standard`, `storage: 1Gi` and smaller requests such as `cpu: 100m` and `memory: 256Mi`. Watch the ordered startup with `-w`.
- **Prove identity:** write data, then `kubectl delete pod mongo-1 -n exams` and check that the new Pod is again `mongo-1` with the same PVC.
- **Practise a canary:** set partition 2, change the image tag, and list images per Pod. Clean up with `kind delete cluster --name sts`.

---

## 12. Key Takeaways

- A StatefulSet gives each Pod an ordinal name, its own PVC and a stable DNS entry.
- It needs a headless Service named in serviceName for per Pod DNS.
- By default Pods start in order, scale down from the highest ordinal and keep their PVCs.
- Rolling updates go from the highest ordinal down, and partition gives a safe canary.
- Replication and failover still belong to the application or its operator.
- Next up is **Stable Network Identity**, which explains how headless Services and DNS give every StatefulSet Pod a name that never changes.
