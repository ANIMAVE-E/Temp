# StatefulSets

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-statefulsets

Aditya was the only platform engineer at a logistics startup in Pune. The company tracked about 4,000 delivery drivers, and every scan of a parcel landed in a PostgreSQL database running on their OpenShift cluster. Someone had deployed that database a year ago as a normal Deployment with one replica and a 20 GB PersistentVolumeClaim. It had worked fine, so nobody looked at it again.

Then Aditya bumped the PostgreSQL image for a security fix. The Deployment did what Deployments do: it started a new pod before stopping the old one. The new pod landed on a different node and sat in `ContainerCreating` because the EBS volume was still attached to the old node. For 18 minutes drivers in three cities could not mark parcels as delivered, and the support team took over 600 calls. Aditya fixed it by deleting the old pod by hand. The real fix was a different kind of workload: a **StatefulSet**.

![Map of this topic. A black header node named StatefulSets points to a dashed box with six parts in two columns. What a StatefulSet is, pods with an identity, in yellow. Scaling and updates, ordinals and partitions, in yellow. Why Deployments break, shared names and one disk. Aditya's rollout, replayed the right way. A real manifest, PostgreSQL on OpenShift. And interview questions, what they really ask, in grey.](../images/openshift-statefulsets/1796026540499-957578340.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a StatefulSet Actually Is

> 💡 **In one line**
> 
> A StatefulSet is a Kubernetes workload controller, used unchanged in OpenShift, that runs pods with a fixed name, a fixed network identity and their own persistent volume each, and that creates, updates and removes those pods in a strict order.

A Deployment treats pods like cattle. They get random names such as `orders-7c9f6d5b8-xk2lp`, any pod can replace any other, and they all share the same volume claim if you give them one. That is perfect for stateless web apps and APIs.

Databases, message brokers and search clusters are different. A PostgreSQL primary, a Kafka broker or an Elasticsearch node needs to come back with the *same name* and the *same data* after a restart. A StatefulSet gives each pod an ordinal number starting at 0, so the pods are always `postgres-0`, `postgres-1` and so on, and each ordinal is tied to its own PersistentVolumeClaim for life.

---

## 2. Why Deployments Break Stateful Apps

Here is the event Aditya saw on the stuck pod. It is the classic symptom of a ReadWriteOnce volume being shared by a Deployment during a rollout.

```bash
oc describe pod tracking-db-6b8d9f7c4-q7wzn | tail -4
```

*The Events section at the bottom of oc describe pod tells you why a pod is stuck.*

```plaintext
Events:
  Type     Reason              Age   From                     Message
  ----     ------              ----  ----                     -------
  Warning  FailedAttachVolume  17m   attachdetach-controller  Multi-Attach error for volume "pvc-3f1c9a2e-55b1-4d0e-9a51-7e2b6c0d81aa" Volume is already exclusively attached to one node and can't be attached to another
```

|  | Deployment | StatefulSet |
|---|---|---|
| Pod names | Random suffix, changes on every restart | Fixed ordinal: db-0, db-1, db-2 |
| Storage | One PVC shared by all replicas | One PVC per pod from volumeClaimTemplates |
| Network identity | Only the Service IP | Stable DNS name per pod through a headless Service |
| Start and stop order | All at once | In order by default, 0 first, highest removed first |
| Rolling update | New pod before old one goes (surge) | Old pod deleted first, then recreated with the same name |
| Good for | APIs, frontends, workers | Databases, brokers, clustered apps with peers |

A Deployment with `strategy: Recreate` would also have avoided the double attach. But it still gives the pod a random name, and you can never grow it to more replicas that each own their data. That is exactly what a StatefulSet is built for.

---

## 3. The Three Guarantees

![A black StatefulSet node named web with replicas 3 points to a yellow headless Service named web with clusterIP None. The Service points to three white pods in a row: web-0 with DNS name web-0.web, web-1 with DNS name web-1.web and web-2 with DNS name web-2.web. Below them, each pod points to its own yellow claim: data-web-0, data-web-1 and data-web-2, each its own 10Gi volume.](../images/openshift-statefulsets/1796026541435-926192548.png)

*Each ordinal gets its own DNS name and its own volume, and keeps both across restarts.*

- **Stable name:** pods are named `<statefulset>-<ordinal>`. If `web-1` dies, the controller recreates a pod called `web-1`, never a random new name.
- **Stable network identity:** a headless Service (one with `clusterIP: None`) gives each pod a DNS record such as `web-1.web.shop.svc.cluster.local`. Peers in a cluster can find each other by name.
- **Stable storage:** each entry in `volumeClaimTemplates` creates one PVC per pod, named `<template>-<statefulset>-<ordinal>`. The recreated `web-1` always mounts `data-web-1` again.

On top of these, the default `podManagementPolicy: OrderedReady` starts `web-0` first and waits until it is Running and Ready before creating `web-1`. Scale down removes the highest ordinal first. If your app does not care about order, `podManagementPolicy: Parallel` starts and stops all pods at once, which is faster.

---

## 4. A Real Manifest: PostgreSQL on OpenShift

This is the manifest Aditya wrote to replace the Deployment. It uses the Red Hat PostgreSQL 16 image, which is built to run under OpenShift's default `restricted-v2` security context constraint. That matters: OpenShift runs the container as a random UID from the project's range, so images that insist on running as root or as UID 999 will fail with permission errors on the data directory.

```bash
oc create secret generic postgres-creds \
  --from-literal=POSTGRESQL_USER=tracking \
  --from-literal=POSTGRESQL_PASSWORD='change-me-please' \
  --from-literal=POSTGRESQL_DATABASE=tracking
```

*The Red Hat PostgreSQL image reads these three environment variables on first start to create the user and database.*

```yaml
apiVersion: v1
kind: Service
metadata:
  name: postgres
  labels:
    app: postgres
spec:
  clusterIP: None
  selector:
    app: postgres
  ports:
    - name: postgres
      port: 5432
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: postgres
  labels:
    app: postgres
spec:
  serviceName: postgres
  replicas: 1
  selector:
    matchLabels:
      app: postgres
  template:
    metadata:
      labels:
        app: postgres
    spec:
      terminationGracePeriodSeconds: 60
      containers:
        - name: postgres
          image: registry.redhat.io/rhel9/postgresql-16:latest
          ports:
            - containerPort: 5432
              name: postgres
          envFrom:
            - secretRef:
                name: postgres-creds
          readinessProbe:
            exec:
              command: ["/usr/libexec/check-container"]
            initialDelaySeconds: 5
            periodSeconds: 10
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 1Gi
          volumeMounts:
            - name: data
              mountPath: /var/lib/pgsql/data
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes: ["ReadWriteOnce"]
        resources:
          requests:
            storage: 10Gi
```

*postgres.yaml: a headless Service and a StatefulSet. The serviceName field must match the Service name.*

- **clusterIP: None:** makes the Service headless, so DNS returns the pod IPs directly and creates per pod records.
- **serviceName:** links the StatefulSet to that Service. A wrong name here means no per pod DNS names.
- **volumeClaimTemplates:** one PVC per pod. No storageClassName is set, so the cluster default is used, which is `gp3-csi` on OpenShift clusters running on AWS.
- **readinessProbe:** `/usr/libexec/check-container` ships inside the Red Hat database images and checks that PostgreSQL accepts connections. With OrderedReady, the next pod waits for this.
- **terminationGracePeriodSeconds:** gives PostgreSQL 60 seconds to shut down cleanly before it is killed.

---

## 5. Watching It Come Up

Apply the manifest and look at what the controller created. The outputs below are from an OpenShift 4.19 cluster on AWS; your names, ages and volume IDs will differ.

```bash
oc apply -f postgres.yaml
oc get statefulset,pods,pvc -l app=postgres
```

*The PVC carries the pod's labels because volumeClaimTemplates copy the selector labels onto it.*

```plaintext
service/postgres created
statefulset.apps/postgres created

NAME                        READY   AGE
statefulset.apps/postgres   1/1     74s

NAME             READY   STATUS    RESTARTS   AGE
pod/postgres-0   1/1     Running   0          74s

NAME                                    STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
persistentvolumeclaim/data-postgres-0   Bound    pvc-8d2e41f7-0c3b-4a6e-b1f9-62c7a5e0d913   10Gi       RWO            gp3-csi        <unset>                 74s
```

Now check that the stable DNS name works from inside the pod. `pg_isready` is included in the image.

```bash
oc exec postgres-0 -- pg_isready -h postgres-0.postgres -p 5432
```

```plaintext
postgres-0.postgres:5432 - accepting connections
```

The app's connection string becomes `postgres-0.postgres.tracking.svc.cluster.local:5432`, or simply `postgres:5432` through the headless Service. Delete the pod and watch it come back with the same name and the same claim.

```bash
oc delete pod postgres-0
oc get pods -l app=postgres -w
```

```plaintext
pod "postgres-0" deleted
NAME         READY   STATUS              RESTARTS   AGE
postgres-0   0/1     ContainerCreating   0          2s
postgres-0   0/1     Running             0          9s
postgres-0   1/1     Running             0          21s
```

---

## 6. Scaling, Updates and Data Retention

For a clustered app such as a three node Kafka or Elasticsearch, you scale with the usual command. New pods get the next ordinals and new claims.

```bash
oc scale statefulset web --replicas=3
oc rollout status statefulset/web
```

```plaintext
statefulset.apps/web scaled
Waiting for 2 pods to be ready...
Waiting for 1 pods to be ready...
partitioned roll out complete: 3 new pods have been updated...
```

Updates use `updateStrategy: RollingUpdate` by default. The controller deletes one pod at a time, starting from the highest ordinal, recreates it with the new template and waits for it to be Ready before moving on.

![Rolling update of a StatefulSet in two rows. Top row: a black node, template changes with a new image tag, leads to a yellow node, update web-2, delete, recreate and wait for Ready, then to update web-1, where the same disk is reattached. Second row: update web-0, the lowest ordinal last, then a black node, rollout complete with all pods on the new revision.](../images/openshift-statefulsets/1796026542215-698981364.png)

*A StatefulSet rollout goes from the highest ordinal down, one pod at a time.*

#### Canary with a partition

A partition tells the controller to update only pods with an ordinal greater than or equal to the number you give. With three pods and `partition: 2`, only `web-2` gets the new version. Lower the partition to 0 when you are happy.

```bash
oc patch statefulset web -p '{"spec":{"updateStrategy":{"rollingUpdate":{"partition":2}}}}'
oc set image statefulset/web web=registry.access.redhat.com/ubi9/nginx-124:latest
oc get pods -l app=web -L controller-revision-hash
```

```plaintext
statefulset.apps/web patched
statefulset.apps/web image updated
NAME    READY   STATUS    RESTARTS   AGE   CONTROLLER-REVISION-HASH
web-0   1/1     Running   0          41m   web-7b6d9c58f4
web-1   1/1     Running   0          40m   web-7b6d9c58f4
web-2   1/1     Running   0          28s   web-5f8c7d6b9d
```

#### What happens to the data

By default, scaling down or deleting a StatefulSet **keeps** every PVC. Scale back up and `web-2` mounts its old `data-web-2` again. That is a safety feature, but old claims keep costing money. Since Kubernetes 1.32, which ships in OpenShift 4.19, you can choose the behaviour:

```yaml
spec:
  persistentVolumeClaimRetentionPolicy:
    whenDeleted: Retain
    whenScaled: Delete
```

*Keep the data if someone deletes the StatefulSet, but clean up claims of pods removed by a scale down.*

---

## 7. Aditya's Rollout, Replayed Properly

Aditya planned the migration for a Sunday at 6 AM, when parcel scans were at their lowest.

1. **Back up first:** run `pg_dump` from the old pod into a file and copy it out with `oc cp`.
2. **Create the secret and apply** `postgres.yaml`. `postgres-0` starts with an empty `data-postgres-0` claim.
3. **Restore:** load the dump into `postgres-0` with `psql` and compare row counts on the main tables.
4. **Switch the app:** change the connection host to `postgres` and roll out the API.
5. **Scale the old Deployment to 0** and keep its PVC for a week as a fallback.
6. **Test the next upgrade:** change the image and watch `oc rollout status statefulset/postgres`.

This time the controller deleted `postgres-0` first, the volume detached cleanly, and the new pod mounted the same claim. Total downtime was 41 seconds, and the drivers' apps retried without anyone noticing.

> 💡 **What changed**
> 
> The database image and the data were the same. What changed was the workload type. A StatefulSet never runs two copies of postgres-0 at once, so the ReadWriteOnce volume is always released before it is needed again. For real high availability with replicas and automatic failover, the next step is a database Operator, because a StatefulSet gives identity and storage, not replication.

---

## 8. Common Myths

**✅ Pros**

- Reality: a StatefulSet gives stable identity and storage; replication and failover are the application's or an Operator's job.
- Reality: OrderedReady is only the default; Parallel exists for apps that do not need ordering.
- Reality: PVCs are kept on scale down unless you set a retention policy.
- Reality: stateless apps are simpler and faster as Deployments.

**❌ Cons**

- Myth: scaling a PostgreSQL StatefulSet to 3 gives you a replicated cluster.
- Myth: StatefulSet pods must always start one by one.
- Myth: scaling down deletes the data of the removed pods.
- Myth: everything is safer as a StatefulSet, so use it for all apps.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting the headless Service | Per pod DNS names never resolve | Create a Service with clusterIP: None and match serviceName |
| Using an image that needs root | Permission denied on the data directory under restricted-v2 | Use images built for arbitrary UIDs, like the Red Hat ones |
| Editing storage size in volumeClaimTemplates | The API rejects it because that field is immutable | Expand each PVC, then recreate the StatefulSet with --cascade=orphan |
| Deleting the StatefulSet to stop pods | Pods terminate in no guaranteed order | Scale to 0 first, then delete |
| Pushing a broken image with OrderedReady | Rollout stalls on a pod that never becomes Ready | Fix the template, then delete the stuck pod so it is recreated |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Deployment vs StatefulSet? | Stable names, per pod PVCs, ordered rollout, no surge |
| Why does a StatefulSet need a headless Service? | clusterIP: None gives per pod DNS records for peers |
| What happens to PVCs on scale down? | Kept by default; persistentVolumeClaimRetentionPolicy can delete them |
| How do you canary a StatefulSet? | RollingUpdate with a partition, then lower it to 0 |
| Would you run production PostgreSQL as a plain StatefulSet? | Fine for one instance; use an Operator for replication and failover |

#### A weak answer and a strong one

> A StatefulSet is like a Deployment but for databases because it saves the data.

> A StatefulSet gives each pod a fixed ordinal name, its own PVC from volumeClaimTemplates and a DNS record through a headless Service. Updates go from the highest ordinal down and delete the old pod first, so a ReadWriteOnce volume is never needed by two pods. I moved a PostgreSQL Deployment to a StatefulSet after a Multi-Attach error stalled a rollout, and for replication I would add an Operator on top.

The strong answer explains the mechanism, ties it to a real failure and knows where a StatefulSet stops.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or a local OpenShift Local cluster if your laptop has 16 GB of RAM or more.

- **Deploy:** create the secret and apply `postgres.yaml` from section 4.
- **Write data:** `oc rsh postgres-0`, then `psql -c 'create table t(x int); insert into t values (42);'`.
- **Break it:** `oc delete pod postgres-0` and wait for it to come back.
- **Check:** run `psql -c 'select * from t;'` again. The row is still there because the same claim was mounted.
- **Clean up:** `oc delete statefulset,svc postgres` and then `oc delete pvc data-postgres-0`, because the claim stays behind.

---

## 12. Key Takeaways

- A StatefulSet runs pods with fixed ordinal names, their own PVCs and stable DNS names.
- A headless Service with clusterIP: None and a matching serviceName is required for per pod DNS.
- Updates go from the highest ordinal down, deleting each old pod before recreating it.
- Partitions let you canary an update on the highest ordinals first.
- PVCs survive scale down and deletion unless you set a retention policy.
- On OpenShift, use images that run as an arbitrary UID under restricted-v2.
- Next up is **DaemonSets**, which runs exactly one pod on every node for agents like log collectors and monitoring exporters.
