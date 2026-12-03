# What are Operators

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-what-are-operators

Siddhant looked after the platform at a logistics company in Chennai that tracked about 60,000 shipments a day. The orders database was PostgreSQL, running on OpenShift as a StatefulSet that Siddhant had built by hand. It came with a 40 page runbook: how to fail over to the replica, how to take backups, how to upgrade from one major version to the next. Only two people in the company had ever followed it end to end.

At 3:20 AM one Sunday, the worker node running the primary database pod lost power. The pod could not move, because its disk was still attached to the dead node. Siddhant woke up to 14 missed calls, opened the runbook, promoted the replica by hand, fixed the connection Service and rebuilt a new replica. It took 52 minutes. About 9,000 shipment status updates piled up in the queue, and delivery partners saw stale tracking pages until breakfast.

The next week a colleague asked a simple question: why is a person following a 40 page document at 3 AM when software could do it in seconds? That question is what Operators answer.

![Map of this topic. A black header node, What are Operators, points to six parts. What it is, a runbook as code. How it works, watch, compare, act. Cluster operators, since OpenShift runs on them. Installing with OLM, the Subscription flow. Siddhant's 3 AM, fixed properly. And interview questions, what they really ask.](../images/openshift-what-are-operators/1796024206231-441816991.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Operator Is

> 💡 **In one line**
> 
> An Operator is a program running inside the cluster that manages one application the way an expert engineer would, using a custom resource to learn what you want and a controller that keeps making it true: installing, configuring, backing up, failing over and upgrading.

The name comes from the people who used to do this work by hand, the human operators of a system. CoreOS introduced the idea in 2016, and it has since become the standard way to run complex software on Kubernetes and OpenShift.

An Operator has two pieces. A **Custom Resource Definition** (CRD) adds a new kind of object to the API, such as `PostgresCluster` or `Kafka`. A **controller** watches those objects and does whatever is needed to make the real world match them. You describe the result. The Operator carries the runbook.

---

## 2. Why Operators Exist

Kubernetes is very good at stateless apps out of the box. If a web pod dies, a Deployment starts another one and nothing is lost. A database is different. Which replica becomes primary? Where do backups go? What has to happen, in which order, during a major version upgrade? Plain Kubernetes objects do not know any of that.

| Task | Without an Operator | With a database Operator |
|---|---|---|
| First install | Hand written StatefulSet, Services, config | One PostgresCluster resource |
| Primary node fails | Engineer promotes a replica by hand | Automatic failover to a healthy replica |
| Backups | Cron jobs and scripts someone must maintain | Scheduled backups declared in the resource |
| Minor upgrade | Careful pod by pod restart | Rolling update, replicas first |
| Scaling replicas | Edit StatefulSet, set up replication | Change replicas: 2 to replicas: 3 |

The knowledge in Siddhant's runbook does not disappear. It moves into code that the vendor or community has tested on thousands of clusters.

---

## 3. How an Operator Works

Every Operator runs the same basic loop. It watches its custom resources, compares what you asked for with what actually exists, and acts on the difference. This is called **reconciliation**.

![How an Operator works, top to bottom. You apply a PostgresCluster named orders-db with 2 replicas. The API server stores the custom resource. The Operator controller, in yellow, watches and compares desired and actual state. It then does two things: it creates and fixes pods, services and backups, and it writes status back on the resource, shown in black.](../images/openshift-what-are-operators/1796024207448-694344890.png)

*You change the resource. The Operator changes the world to match, and reports back.*

- **Custom resource:** your request, for example *a PostgreSQL 16 cluster with 2 instances and daily backups*.
- **Controller:** a normal pod, usually a Deployment, that holds the operational logic.
- **Owned objects:** the StatefulSets, Services, Secrets and Jobs the Operator creates. Edit the custom resource, not these.
- **Status:** the Operator writes conditions back onto the resource, so `oc get` and `oc describe` show health.

The next topic, the Operator pattern, opens up this loop in detail. For now the key idea is simple: Operators turn operations into a desired state that is checked again and again, not a set of steps run once.

---

## 4. OpenShift Itself Runs on Operators

OpenShift is the biggest example of the idea. Almost every platform component, from the API server to the ingress routers to the web console, is installed and managed by a **cluster operator**. The Cluster Version Operator sits on top and upgrades all of them in the right order. The output below is from an OpenShift 4.17 cluster; versions and ages will differ.

```bash
oc get clusteroperators authentication console etcd ingress kube-apiserver network
```

```plaintext
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication   4.17.9    True        False         False      3d
console          4.17.9    True        False         False      12d
etcd             4.17.9    True        False         False      41d
ingress          4.17.9    True        False         False      12d
kube-apiserver   4.17.9    True        False         False      41d
network          4.17.9    True        False         False      41d
```

Read the three columns that matter: *AVAILABLE* should be True, *PROGRESSING* is True only during a change, and *DEGRADED* should be False. When something on the platform breaks, `oc get co` is often the first command an OpenShift engineer runs, and `oc describe co ingress` shows why.

> **Note**
> 
> Cluster operators are part of the platform and are managed by the Cluster Version Operator. Add on operators, like a database or Kafka, are installed separately through OperatorHub and OLM. Same idea, different lifecycle.

---

## 5. Installing an Operator With OLM

Add on Operators are installed and upgraded by the **Operator Lifecycle Manager** (OLM). In the web console this appears as OperatorHub. OLM reads catalogs, resolves dependencies, installs the Operator and handles its upgrades. Red Hat ships four catalogs by default.

```bash
oc get catalogsource -n openshift-marketplace
oc get packagemanifests -n openshift-marketplace | grep -i crunchy
```

```plaintext
NAME                  DISPLAY               TYPE   PUBLISHER   AGE
certified-operators   Certified Operators   grpc   Red Hat     41d
community-operators   Community Operators   grpc   Red Hat     41d
redhat-marketplace    Red Hat Marketplace   grpc   Red Hat     41d
redhat-operators      Red Hat Operators     grpc   Red Hat     41d
crunchy-postgres-operator                          Certified Operators   41d
```

- **redhat-operators:** built and supported by Red Hat, such as OpenShift GitOps and OpenShift Pipelines.
- **certified-operators:** from partner vendors, tested and certified on OpenShift, such as Crunchy Postgres.
- **redhat-marketplace:** certified Operators sold through Red Hat Marketplace.
- **community-operators:** community maintained, with no Red Hat support.

To install, you create a **Subscription**. It names the package, the catalog and an update channel. Siddhant chose manual approval so the database Operator would never upgrade itself without a person agreeing.

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: crunchy-postgres-operator
  namespace: openshift-operators
spec:
  channel: v5
  name: crunchy-postgres-operator
  source: certified-operators
  sourceNamespace: openshift-marketplace
  installPlanApproval: Manual
```

*openshift-operators already has a global OperatorGroup, so the Operator can watch every namespace without extra setup.*

![OLM install flow in two rows. First row: the CatalogSource certified-operators offers the package. The Subscription, in yellow, picks channel v5 with Manual approval. An InstallPlan is created and approved by you. Second row: the ClusterServiceVersion reaches phase Succeeded, and the Operator is running with its CRDs added, shown in black.](../images/openshift-what-are-operators/1796024208767-270049157.png)

*A Subscription asks, an InstallPlan proposes, and the CSV is the installed Operator.*

```bash
oc apply -f crunchy-subscription.yaml
oc get installplan -n openshift-operators
oc patch installplan install-7k2xq -n openshift-operators --type merge -p '{"spec":{"approved":true}}'
oc get csv -n openshift-operators
```

*Check the pending InstallPlan, approve it, then confirm the ClusterServiceVersion succeeded. The plan name and versions on your cluster will differ.*

```plaintext
subscription.operators.coreos.com/crunchy-postgres-operator created
NAME            CSV                       APPROVAL   APPROVED
install-7k2xq   postgresoperator.v5.8.2   Manual     false
installplan.operators.coreos.com/install-7k2xq patched
NAME                      DISPLAY                           VERSION   REPLACES                  PHASE
postgresoperator.v5.8.2   Crunchy Postgres for Kubernetes   5.8.2     postgresoperator.v5.8.1   Succeeded
```

The **ClusterServiceVersion** (CSV) describes one version of the Operator: its Deployment, permissions and the CRDs it owns. *Succeeded* means it is installed and running. OpenShift 4.18 and later also include OLM v1, with a simpler `ClusterExtension` API, but the Subscription flow above is what most clusters and documentation still use.

---

## 6. Using the Operator

With the Operator running, the whole database is one resource. This is close to what Siddhant deployed for the orders database.

```yaml
apiVersion: postgres-operator.crunchydata.com/v1beta1
kind: PostgresCluster
metadata:
  name: orders-db
  namespace: shipping
spec:
  postgresVersion: 16
  instances:
    - name: instance1
      replicas: 2
      dataVolumeClaimSpec:
        accessModes:
          - ReadWriteOnce
        resources:
          requests:
            storage: 50Gi
  backups:
    pgbackrest:
      repos:
        - name: repo1
          volume:
            volumeClaimSpec:
              accessModes:
                - ReadWriteOnce
              resources:
                requests:
                  storage: 100Gi
```

*Two PostgreSQL 16 instances with 50 GiB each, and a pgBackRest repository on its own 100 GiB volume.*

```bash
oc apply -f orders-db.yaml
oc get pods -n shipping
```

```plaintext
NAME                          READY   STATUS      RESTARTS   AGE
orders-db-backup-p6xk-7tq2m   0/1     Completed   0          3m
orders-db-instance1-8x7v-0    4/4     Running     0          5m
orders-db-instance1-zt4c-0    4/4     Running     0          5m
orders-db-repo-host-0         2/2     Running     0          5m
```

One file produced two database pods, a backup repository host and a completed initial backup job. The Operator also created Services for the primary and replicas, and a Secret named `orders-db-pguser-orders-db` with connection details for the app. To add a third replica later, Siddhant only changes `replicas: 2` to `replicas: 3`.

---

## 7. Operators Compared With Helm Charts

|  | Helm chart | Operator |
|---|---|---|
| What it is | Templated YAML installed by a client | A controller running inside the cluster |
| When it acts | Only when you run helm install or upgrade | All the time, on every change it watches |
| Day two tasks | Not handled; you script them | Failover, backups, upgrades built in |
| Drift | Manual edits stay until the next upgrade | Owned objects are put back to the declared state |
| Best for | Stateless apps and simple installs | Stateful, complex software with real operations |

Many projects ship both. Some Operators are even built from Helm charts with the Operator SDK. The Operator Framework describes five capability levels to show how much an Operator does: **Basic Install**, **Seamless Upgrades**, **Full Lifecycle** (backup and recovery), **Deep Insights** (metrics and alerts) and **Auto Pilot** (automatic tuning and healing). OperatorHub shows the level on each Operator's page.

---

## 8. Siddhant's 3 AM, Replayed Properly

Two months after the move, the same kind of failure happened again on a Thursday night.

1. **2:47 AM:** a worker node stops responding, taking the primary pod `orders-db-instance1-8x7v-0` with it.
2. **Seconds later:** Patroni, the high availability layer the Operator sets up, notices the primary is gone and promotes the replica.
3. **Under a minute:** the primary Service points at the new primary, and the shipping app reconnects.
4. **Next:** the Operator starts a replacement replica on a healthy node and resumes replication.
5. **Morning:** Siddhant reads the alert, runs `oc describe postgrescluster orders-db -n shipping` and sees healthy conditions.
6. **Follow up:** the node is investigated in working hours, with no customer impact to explain.

> 💡 **What changed**
> 
> The knowledge in the 40 page runbook did not vanish. It moved into an Operator that applies it in seconds, every time, without being woken up. Siddhant's job shifted from following steps to choosing the Operator, setting the desired state and watching the status.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Operators manage databases, but also Kafka, monitoring, certificates, GitOps and the OpenShift platform itself.
- Reality: you still need to understand the app to choose settings and read its status.
- Reality: with Manual approval, an Operator never upgrades until you approve the InstallPlan.
- Reality: an Operator is just a pod with permissions, so its quality and support matter.

**❌ Cons**

- Myth: Operators are only for databases.
- Myth: with an Operator, nobody needs to know PostgreSQL any more.
- Myth: Operators always upgrade themselves without asking.
- Myth: every Operator in OperatorHub is equally safe for production.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Automatic approval for a production database Operator | A new version rolls out on its own schedule | Use Manual approval and test upgrades first |
| Editing a StatefulSet the Operator owns | The Operator reverts the change | Change the custom resource instead |
| Deleting the CRD to remove an Operator | Every custom resource of that kind is deleted too | Delete custom resources deliberately, then the Subscription and CSV |
| Two OperatorGroups in one namespace | OLM refuses to install the Operator | Keep exactly one OperatorGroup per namespace |
| Picking a community Operator for critical data | No vendor support when it fails | Prefer Red Hat or certified Operators |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an Operator? | CRD plus controller, encodes operational knowledge, reconciles desired state |
| Operator vs Helm chart? | Helm installs once; an Operator keeps acting and handles day two tasks |
| What do Subscription, InstallPlan and CSV do? | Ask for a package and channel, propose an install, describe the installed version |
| What are cluster operators? | Platform components managed by the CVO; check AVAILABLE, PROGRESSING, DEGRADED |
| How do you control Operator upgrades? | Channels, Manual installPlanApproval, test in a lower environment first |

#### A weak answer and a strong one

> An Operator is a tool that installs applications on OpenShift automatically.

> An Operator is a controller plus a CRD that encodes how to run one application. You declare a resource like PostgresCluster, and the controller keeps reconciling: creating pods, taking backups, failing over and upgrading. OpenShift itself is managed by cluster operators, and add ons come through OLM with a Subscription and InstallPlan. We set Manual approval on our database Operator, and it promoted a replica in under a minute when a node died.

The strong answer explains the mechanism, separates platform and add on Operators, mentions upgrade control and gives a real result.

---

## 11. Try This Today

Use OpenShift Local, which is free with a Red Hat developer account and needs a laptop with at least 16 GB of RAM.

- **Step 1:** run `crc setup` and `crc start`, then log in with the kubeadmin details it prints.
- **Step 2:** run `oc get clusteroperators` and count how many Operators run the platform.
- **Step 3:** run `oc get packagemanifests -n openshift-marketplace | wc -l` to see how many packages the catalogs offer.
- **Step 4:** install Crunchy Postgres for Kubernetes from OperatorHub, then create a PostgresCluster with `replicas: 2` and 1Gi volumes.
- **Step 5:** delete the primary pod with `oc delete pod` and watch `oc get pods -w` as the Operator recovers.

---

## 12. Key Takeaways

- An Operator is a CRD plus a controller that runs one application the way an expert would.
- It reconciles all the time, so failover, backups and upgrades happen without a person following a runbook.
- OpenShift itself is run by cluster operators; check them with `oc get co`.
- Add on Operators come from catalogs through OLM: Subscription, InstallPlan, then a CSV.
- Use Manual approval and trusted catalogs for Operators that manage critical data.
- Next up is **Operator pattern**, which opens up the reconcile loop and shows how an Operator is built.
