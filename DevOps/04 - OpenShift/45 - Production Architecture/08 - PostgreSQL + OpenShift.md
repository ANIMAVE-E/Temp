# PostgreSQL + OpenShift

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-postgresql-openshift

Yuvan was the only platform engineer at a logistics startup in Pune that moved about 18,000 shipments an hour for e commerce sellers. The company had just shifted everything to a Red Hat OpenShift cluster on AWS, and the orders database, a 40 GB PostgreSQL 16 instance, came along as a single Deployment with one persistent volume. To make the Docker Hub `postgres` image start at all, someone had granted the `anyuid` SCC to the service account and moved on.

Then came the monthly cluster upgrade. The node running the database pod was drained at 11:40 PM. The EBS volume lived in one availability zone, the only other node in that zone was being drained too, and the new pod sat in `Pending` with a volume node affinity conflict. Drivers in Nagpur and Indore could not mark deliveries, and 23 minutes passed before Yuvan cordoned the right nodes and coaxed the pod back. The next morning the CTO asked two questions: when was the last backup, and why did one node take the whole business down? Yuvan had no good answer to either.

![Map of this topic. A black header node, PostgreSQL plus OpenShift, points to six parts. Three ways to run it: image, operator, cloud. The operator way: replicas and PgBouncer. SCCs and UIDs: why some images fail. Backups and failover: pgBackRest and Patroni. A simple StatefulSet: the Red Hat image and one PVC. Interview questions: what they really ask.](../images/openshift-postgresql-openshift/1796022631177-910476108.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Running PostgreSQL on OpenShift Means

> 💡 **In one line**
> 
> Running PostgreSQL on OpenShift means the database lives in pods with persistent volumes, obeys the cluster's security constraints, and is usually managed by an operator that handles replicas, failover, backups and upgrades for you.

A web app pod is easy to replace. A database pod owns data on a disk, only one copy can safely write at a time, and every replacement has to find the same volume again.

OpenShift adds two things on top of plain Kubernetes that matter here. First, **Security Context Constraints (SCCs)** run pods as a random, high user ID by default, which some database images do not expect. Second, **OperatorHub** in the web console gives you certified database operators that install in a few clicks and are kept updated by the Operator Lifecycle Manager (OLM).

---

## 2. Three Ways to Run It

| Option | What you run | Good for | What you own |
|---|---|---|---|
| Red Hat image in a StatefulSet | registry.redhat.io/rhel9/postgresql-16 with one PVC | Dev, test, small internal tools | Backups, failover, upgrades, all by hand |
| Operator on the cluster | Crunchy Postgres for Kubernetes, EDB Postgres for Kubernetes or CloudNativePG | Production inside the cluster | Operator upgrades, storage, capacity |
| Managed database outside | Amazon RDS, Aurora, Azure Database for PostgreSQL Flexible Server, Cloud SQL | Teams that want zero database ops | Network path, credentials, cost |

Managed databases are a good answer, and many ROSA and ARO teams choose them. Yuvan's company wanted portability across clouds, so the plan became an operator for production and the plain Red Hat image for test environments.

---

## 3. Why the Docker Hub Image Breaks: SCCs and Random UIDs

Every OpenShift project gets a UID range when it is created. The default `restricted-v2` SCC forces pods to run with a UID from that range, so a container never runs as root or as a fixed user like 999. You can see the range on the namespace.

```bash
oc get namespace shipments -o jsonpath='{.metadata.annotations.openshift\.io/sa\.scc\.uid-range}{"\n"}'
```

*OpenShift stores the project's UID range as an annotation on the namespace.*

```plaintext
1000680000/10000
```

That means pods in `shipments` run as some UID between 1000680000 and 1000689999. If a manifest asks for `runAsUser: 999`, admission rejects it. On an OpenShift 4.17 cluster the event looks like this; your numbers will differ.

```plaintext
Error creating: pods "orders-db-7c9d8-" is forbidden: unable to validate against any security context constraint:
[provider "anyuid": Forbidden: not usable by user or serviceaccount,
provider restricted-v2: .containers[0].runAsUser: Invalid value: 999: must be in the ranges: [1000680000, 1000689999]]
```

If you remove `runAsUser`, the pod starts with the random UID, but `initdb` in the Docker Hub image may fail to take ownership of the data directory on the mounted volume and the pod goes into `CrashLoopBackOff`. The quick fix people reach for is granting `anyuid`. It works, but weakens security for every pod on that service account.

The better fix is an image built for arbitrary UIDs. The Red Hat PostgreSQL images and the images used by the main PostgreSQL operators are built that way: files are group owned by the root group with group write permission, and the container runs happily as any UID. You can confirm which SCC admitted a pod.

```bash
oc get pod orders-db-0 -o jsonpath='{.metadata.annotations.openshift\.io/scc}{"\n"}'
```

```plaintext
restricted-v2
```

> **Note**
> 
> If a database pod shows `anyuid` or `privileged` here, ask why. A database almost never needs root inside the container.

---

## 4. The Simple Way: A StatefulSet with the Red Hat Image

For test environments Yuvan wanted one pod, one volume, no operator. A **StatefulSet** is the right object, not a Deployment. It gives the pod a stable name, `orders-db-0`, and a volume claim that belongs to that name. During a rollout it stops the old pod before starting the new one, so two PostgreSQL processes never fight over the same data directory, which is a real risk with a Deployment's default rolling update.

#### Store the credentials in a Secret

```bash
oc create secret generic orders-db-creds \
  --from-literal=POSTGRESQL_USER=orders \
  --from-literal=POSTGRESQL_PASSWORD="$(openssl rand -base64 18)" \
  --from-literal=POSTGRESQL_DATABASE=orders \
  -n shipments-test
```

*The Red Hat image reads these exact variable names to create a user and database on first start.*

#### The StatefulSet and its headless Service

```yaml
apiVersion: v1
kind: Service
metadata:
  name: orders-db
  namespace: shipments-test
spec:
  clusterIP: None
  selector:
    app: orders-db
  ports:
    - name: postgres
      port: 5432
      targetPort: 5432
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: orders-db
  namespace: shipments-test
spec:
  serviceName: orders-db
  replicas: 1
  selector:
    matchLabels:
      app: orders-db
  template:
    metadata:
      labels:
        app: orders-db
    spec:
      containers:
        - name: postgresql
          image: registry.redhat.io/rhel9/postgresql-16:latest
          ports:
            - containerPort: 5432
          envFrom:
            - secretRef:
                name: orders-db-creds
          readinessProbe:
            exec:
              command: ["pg_isready", "-h", "127.0.0.1", "-p", "5432"]
            initialDelaySeconds: 10
            periodSeconds: 10
          livenessProbe:
            tcpSocket:
              port: 5432
            initialDelaySeconds: 30
            periodSeconds: 20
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
        storageClassName: gp3-csi
        resources:
          requests:
            storage: 10Gi
```

*No runAsUser, no extra SCC. The image runs as whatever UID OpenShift assigns.*

- **clusterIP: None:** makes a headless Service, so `orders-db-0.orders-db.shipments-test.svc` always resolves to this exact pod.
- **/var/lib/pgsql/data:** is the data path in the Red Hat image. Mount the volume anywhere else and your data lives in the container layer and vanishes on restart.

```bash
oc apply -f orders-db.yaml
oc get pods,pvc -n shipments-test
```

```plaintext
NAME              READY   STATUS    RESTARTS   AGE
pod/orders-db-0   1/1     Running   0          58s

NAME                                     STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   AGE
persistentvolumeclaim/data-orders-db-0   Bound    pvc-5b1e2c4a-8f3d-4a8e-9a51-2f6c0d7b9e13   10Gi       RWO            gp3-csi        58s
```

This is fine for testing, not production: one copy of the data, no automatic backup, and downtime whenever the pod loses its node.

---

## 5. The Production Way: An Operator

An **operator** is a controller that knows how to run one specific piece of software. You describe the database you want in a custom resource, and the operator creates the StatefulSets, Services, Secrets, replication, backup jobs and certificates, then keeps fixing drift. Yuvan installed **Crunchy Postgres for Kubernetes** from OperatorHub, a certified operator that uses Patroni for high availability and pgBackRest for backups.

![Architecture of an operator managed PostgreSQL cluster. Top left, a yellow PostgresCluster resource listing instances, backups and proxy points to the black Crunchy operator, which watches and reconciles. Top right, white orders-api pods that use the pguser Secret point to PgBouncer, which pools connections. Both the operator and PgBouncer point to the yellow primary pod, which handles reads and writes. Below it, the primary streams to two white replica pods and ships WAL and backups to a grey pgBackRest repository in S3.](../images/openshift-postgresql-openshift/1796022631931-699739904.png)

*You declare the cluster once. The operator builds and maintains every piece of it.*

```yaml
apiVersion: postgres-operator.crunchydata.com/v1beta1
kind: PostgresCluster
metadata:
  name: orders
  namespace: shipments
spec:
  postgresVersion: 16
  users:
    - name: orders
      databases:
        - orders
  instances:
    - name: instance1
      replicas: 3
      resources:
        requests:
          cpu: "1"
          memory: 2Gi
        limits:
          memory: 4Gi
      dataVolumeClaimSpec:
        accessModes:
          - ReadWriteOnce
        storageClassName: gp3-csi
        resources:
          requests:
            storage: 100Gi
      affinity:
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            - topologyKey: topology.kubernetes.io/zone
              labelSelector:
                matchLabels:
                  postgres-operator.crunchydata.com/cluster: orders
                  postgres-operator.crunchydata.com/instance-set: instance1
  backups:
    pgbackrest:
      configuration:
        - secret:
            name: orders-pgbackrest-s3
      global:
        repo1-path: /pgbackrest/shipments/orders/repo1
        repo1-retention-full: "14"
        repo1-retention-full-type: time
      repos:
        - name: repo1
          schedules:
            full: "0 20 * * 0"
            differential: "0 20 * * 1-6"
          s3:
            bucket: acme-logistics-pg-backups
            endpoint: s3.ap-south-1.amazonaws.com
            region: ap-south-1
  proxy:
    pgBouncer:
      replicas: 2
```

*One resource describes three replicas spread across zones, nightly backups to S3 and a connection pooler.*

- **podAntiAffinity on zone:** forces the three pods into different availability zones, so losing one zone cannot take out the database.
- **schedules:** are cron expressions, and on most clusters they run in UTC. `0 20 * * 0` is a full backup every Sunday at 1:30 AM IST, and differential backups run on the other nights.
- **pgBouncer replicas: 2:** puts a connection pooler in front, so 200 app pods do not open 200 heavy PostgreSQL connections each.

---

## 6. Connecting Apps: Services and Secrets

```bash
oc get svc -n shipments -l postgres-operator.crunchydata.com/cluster=orders
```

```plaintext
NAME               TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)    AGE
orders-ha          ClusterIP   172.30.84.19    <none>        5432/TCP   6m
orders-ha-config   ClusterIP   None            <none>        <none>     6m
orders-pgbouncer   ClusterIP   172.30.211.7    <none>        5432/TCP   6m
orders-pods        ClusterIP   None            <none>        <none>     6m
orders-primary     ClusterIP   None            <none>        5432/TCP   6m
orders-replicas    ClusterIP   172.30.150.42   <none>        5432/TCP   6m
```

The Secret `orders-pguser-orders` holds keys like `host`, `password`, `uri` and, with PgBouncer enabled, `pgbouncer-uri`. The app reads them directly.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
  namespace: shipments
spec:
  replicas: 4
  selector:
    matchLabels:
      app: orders-api
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      containers:
        - name: api
          image: quay.io/acme-logistics/orders-api:2.14.0
          ports:
            - containerPort: 8080
          env:
            - name: DATABASE_URL
              valueFrom:
                secretKeyRef:
                  name: orders-pguser-orders
                  key: pgbouncer-uri
```

*The app connects through PgBouncer using the URI the operator generated.*

Read only reports can use `orders-replicas` to keep heavy queries off the primary.

---

## 7. Failover and Backups in Practice

![Failover flow in two rows. First row: a node is drained and the primary pod stops. The Patroni leader lock expires and the replicas notice within seconds. The replica with the least lag is promoted, shown in yellow. Second row: the orders-primary Service follows the new primary, shown in yellow, and PgBouncer reconnects so apps keep working, shown in black.](../images/openshift-postgresql-openshift/1796022632745-68708931.png)

*Failover is a few seconds of retries for the app, not a 23 minute outage.*

A backup you have never restored is only a hope. pgBackRest keeps full and differential backups plus the continuous WAL stream, which allows **point in time recovery (PITR)**. If someone runs a bad `DELETE` at 2:15 PM, you can restore to 2:14 PM.

#### Take a manual backup before risky changes

```bash
oc patch postgrescluster orders -n shipments --type merge \
  -p '{"spec":{"backups":{"pgbackrest":{"manual":{"repoName":"repo1","options":["--type=full"]}}}}}'
oc annotate postgrescluster orders -n shipments \
  postgres-operator.crunchydata.com/pgbackrest-backup="$(date +%Y%m%d-%H%M)" --overwrite
```

*The patch defines what a manual backup looks like. Changing the annotation value is what starts one.*

```bash
oc get jobs -n shipments -l postgres-operator.crunchydata.com/pgbackrest-backup=manual
```

```plaintext
NAME                      STATUS     COMPLETIONS   DURATION   AGE
orders-backup-8kq2       Complete   1/1           3m41s      4m
```

For a restore, you set `spec.backups.pgbackrest.restore` with options such as `--type=time` and a `--target` timestamp, then change the `pgbackrest-restore` annotation. For practice, clone into a new PostgresCluster in a separate namespace so production is never touched.

> 💡 **What really changed**
> 
> Yuvan did not get faster at fixing broken pods at midnight. The design changed so that losing one pod, one node or even one zone is routine. Replicas cover hardware failure, PITR covers human mistakes, and the operator does both the same way every time.

---

## 8. Yuvan's Migration, Step by Step

Moving 40 GB of live orders data needed a plan. This is the order Yuvan followed.

1. **Install the operator:** Crunchy Postgres for Kubernetes from OperatorHub, with Manual update approval so upgrades never surprise anyone.
2. **Prepare S3:** a dedicated bucket in ap-south-1 and credentials limited to it.
3. **Apply the PostgresCluster** and wait for all instance pods to be *Running*.
4. **Load the data:** `pg_dump -Fc` from the old pod and `pg_restore` into the new primary, about 35 minutes for 40 GB.
5. **Switch the app** to the `pgbouncer-uri` key and roll the Deployment.
6. **Prove recovery:** clone from backup into a scratch namespace and compare row counts.
7. **Drill a failover:** drain the primary's node and watch the error rate.
8. **Clean up:** remove the old database and the anyuid grant.

During the drill the orders API logged about 6 seconds of connection retries, then carried on. A month later the real upgrade drained every node one by one and nobody outside the platform team noticed. When the CTO asked about backups again, Yuvan pointed at last Sunday's restore test log.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: with an operator, replicas across zones and tested backups, many teams run production PostgreSQL on OpenShift reliably.
- Reality: the Red Hat image and operators like Crunchy Postgres for Kubernetes run under restricted-v2 with no extra SCC.
- Reality: a StatefulSet gives stable identity, but replication, failover and backups still need an operator or your own tooling.
- Reality: a managed cloud database is a valid choice, and many OpenShift teams mix both.

**❌ Cons**

- Myth: databases should never run on Kubernetes or OpenShift.
- Myth: PostgreSQL needs the anyuid SCC to start on OpenShift.
- Myth: a StatefulSet alone makes PostgreSQL highly available.
- Myth: if you use OpenShift, every database must live inside the cluster.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running PostgreSQL as a Deployment | Rolling updates can start a second pod on the same volume or block on attach | Use a StatefulSet or, better, an operator |
| Granting anyuid to make an image start | Every pod on that service account can run as root | Use an image built for arbitrary UIDs |
| Backups stored on the same cluster storage | Losing the storage loses the database and the backups | Send backups to object storage such as S3 |
| Never testing a restore | The first restore attempt happens during a real outage | Restore into a scratch namespace every week |
| Apps opening direct connections | Hundreds of pods exhaust max_connections | Put PgBouncer in front of the primary |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why does the Docker Hub postgres image fail on OpenShift? | restricted-v2 SCC, random UID from the project range, file ownership on the volume, fix with an image built for arbitrary UIDs |
| StatefulSet or Deployment for a database? | Stable pod names, per pod PVCs, ordered stop before start; a Deployment can cause attach conflicts |
| How do you make PostgreSQL highly available on OpenShift? | Operator with Patroni, replicas spread across zones with anti affinity, PgBouncer, PodDisruptionBudgets |
| How do backups work with an operator? | pgBackRest full and differential backups plus WAL to object storage, retention, point in time recovery |
| When would you choose RDS instead? | Team size, compliance, need for zero database operations, cost and portability trade offs |

#### A weak answer and a strong one

> I would run PostgreSQL as a pod with a persistent volume and give it anyuid so it starts. For backups I would take a snapshot sometimes.

> For production I would use a certified operator like Crunchy Postgres for Kubernetes from OperatorHub. It runs under restricted-v2 because its images support arbitrary UIDs. I would set three instances with zone anti affinity, PgBouncer in front, and pgBackRest shipping full backups and WAL to S3 for point in time recovery. A node drain drill in my last role cost the app about six seconds of retries.

---

## 11. Try This Today

Practise the simple path in about 30 minutes on the free Developer Sandbox for Red Hat OpenShift.

- **Create the Secret and StatefulSet:** from section 4 in your sandbox project. Remove `storageClassName` so the default class is used, and ask for 1Gi instead of 10Gi to stay inside the sandbox quota.
- **Check security:** run `oc get pod orders-db-0 -o jsonpath='{.metadata.annotations.openshift\.io/scc}'` and confirm it says `restricted-v2`.
- **Connect:** run `oc rsh orders-db-0`, then `psql -d orders -c 'create table t(id int); insert into t values (1);'`.
- **Prove persistence:** delete the pod with `oc delete pod orders-db-0`, wait for it to come back, and check the row is still there.

---

## 12. Key Takeaways

- OpenShift runs pods with a random UID under restricted-v2, so use PostgreSQL images built for arbitrary UIDs instead of granting anyuid.
- A StatefulSet with the Red Hat image is fine for test; production needs replication, failover and backups, which an operator provides.
- Spread instances across zones with anti affinity and put PgBouncer in front so apps survive failover with only brief retries.
- Ship backups and WAL to object storage, and test restores regularly in a separate namespace.
- A managed cloud database is a valid alternative; choose based on team skills, compliance and cost.
- Next up is **Redis + OpenShift**, which shows how to run a fast in memory cache on the cluster without losing it every time a pod restarts.
