# Use Cases

*Kubernetes › DaemonSet & Jobs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-use-cases

Vanya joined a food delivery startup in Hyderabad as its second DevOps engineer. The company handled about 3.5 lakh orders a day on a 12 node Amazon EKS cluster, and almost everything on it was a Deployment. The log agent was a Deployment with 3 replicas. The nightly expired cart cleanup was a Deployment whose container ran the script, then slept for 24 hours. Database migrations ran in an init container of the orders API, which had 6 replicas.

Then came a Friday dinner rush. Checkout failures jumped to 4% for 40 minutes, and the team opened the log dashboard. Logs from 9 of the 12 nodes were simply missing, because 3 replicas can only sit on 3 nodes. The bug took 2 hours to find instead of 10 minutes. The same week, node upgrades restarted the cleanup Deployment four times in one afternoon, and each restart purged carts during peak hours. And on the next release, two init containers ran the same migration at once, one failed on a lock, and the API sat in CrashLoopBackOff for 20 minutes.

None of these were code bugs. Each workload was simply in the wrong kind of Kubernetes object. This lesson is about matching the job to the object.

![Map of this topic. A black header node says Use Cases and points to six parts. The decision path, three questions and four answers. DaemonSet jobs, agents on every node. Job and CronJob jobs, migrations, backups and reports. Combined patterns, a full log pipeline. Vanya's cluster cleanup, where 9 of 12 nodes were silent. And interview questions, what they really ask.](../images/kubernetes-use-cases/1796028988730-730702572.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Choosing the Right Workload Object

> 💡 **In one line**
> 
> Use a DaemonSet for something that must run on every node, a Job for work that runs once until it succeeds, a CronJob for that same work on a schedule, and keep Deployments and StatefulSets for things that serve forever.

Every workload object in Kubernetes is a controller with a different promise. A Deployment promises that N copies are always running somewhere. A DaemonSet promises one copy on each matching node. A Job promises that a task will finish successfully a set number of times. A CronJob promises a new Job at each scheduled time. When your workload's real need matches the promise, Kubernetes does the hard work for you. When it does not, you end up fighting the controller, like Vanya's team did.

---

## 2. The Decision Path

![Decision path from top to bottom. A new workload, in black, first meets the question: is it needed on every node, such as logs, metrics or networking? If yes, use a DaemonSet, one Pod per node, in yellow. If no, ask: does it stop when the work is done? If no, use a Deployment or StatefulSet, which keeps serving forever, in grey. If yes, ask: does it repeat on a clock? If yes, use a CronJob, a new Job per schedule. If no, use a Job, which runs once to success. Both are yellow.](../images/kubernetes-use-cases/1796028989688-823850142.png)

*Ask about nodes first, then about finishing, then about the clock.*

| Object | Promise | Ends on its own? | Typical examples |
|---|---|---|---|
| Deployment | N replicas always running | No | APIs, web frontends, queue consumers |
| StatefulSet | N replicas with stable identity and storage | No | Postgres, Kafka, Redis with persistence |
| DaemonSet | One Pod on every matching node | No | Fluent Bit, node exporter, CNI and CSI node plugins |
| Job | Pods run until the task succeeds | Yes | Migrations, backfills, one time imports |
| CronJob | A new Job at each scheduled time | Each run does | Backups, reports, cleanups, certificate checks |

---

## 3. DaemonSet Use Cases: Agents on Every Node

A DaemonSet fits anything that cares about the node itself: its log files, its metrics, its network or its disks. Many cluster parts already run this way. `kube-proxy`, the AWS VPC CNI pod `aws-node` on EKS, Calico and Cilium agents, and CSI node plugins are all DaemonSets.

| Use case | Common tool | Why it must be on every node |
|---|---|---|
| Log collection | Fluent Bit, Vector, Promtail | Each node writes its own container logs under /var/log |
| Node metrics | Prometheus node exporter | CPU, memory and disk are per node facts |
| Pod networking | Calico, Cilium, aws-node | Every node must route Pod traffic |
| Storage attach | CSI node plugins such as the EBS CSI node | Volumes are mounted on the node running the Pod |
| Security agents | Falco and similar runtime scanners | They watch system calls on each host |

Here is the log agent Vanya used to replace the 3 replica Deployment. It mounts the node's `/var/log` read only, and the output settings live in a ConfigMap called `fluent-bit-config`.

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: fluent-bit
  namespace: logging
spec:
  selector:
    matchLabels:
      app: fluent-bit
  updateStrategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 1
  template:
    metadata:
      labels:
        app: fluent-bit
    spec:
      serviceAccountName: fluent-bit
      tolerations:
        - operator: Exists
      containers:
        - name: fluent-bit
          image: fluent/fluent-bit:3.2
          resources:
            requests:
              cpu: 50m
              memory: 64Mi
            limits:
              memory: 128Mi
          volumeMounts:
            - name: varlog
              mountPath: /var/log
              readOnly: true
            - name: config
              mountPath: /fluent-bit/etc/
      volumes:
        - name: varlog
          hostPath:
            path: /var/log
        - name: config
          configMap:
            name: fluent-bit-config

```

*daemonset-fluent-bit.yaml*

- **tolerations with operator Exists:** lets the agent run even on tainted nodes, such as GPU nodes or control plane nodes, so no node is ever silent.
- **hostPath /var/log:** reads the container log files the kubelet writes on that node.
- **maxUnavailable: 1:** upgrades the agent one node at a time.
- **small requests:** the agent runs on all nodes, so 50m CPU and 64Mi memory per node adds up to only 600m and 768Mi across 12 nodes.

```bash
kubectl apply -f daemonset-fluent-bit.yaml
kubectl get daemonset fluent-bit -n logging
```

```plaintext
daemonset.apps/fluent-bit created
NAME         DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR   AGE
fluent-bit   12        12        12      12           12          <none>          3m
```

That output is from Vanya's 12 node cluster; yours will show your node count. DESIRED always tracks the node count, so when the autoscaler adds a thirteenth node at dinner time, a thirteenth agent appears with no change from anyone.

---

## 4. Job Use Cases: Work That Must Finish

A Job fits work with a clear end: run, succeed, stop. If a Pod fails, the Job retries it up to `backoffLimit`, and you get a clear Complete or Failed result that a pipeline can wait on.

- **Database migrations:** run once per release, before the new app version goes live.
- **Data backfills:** fill a new column for 2 crore old rows, once.
- **Batch processing:** resize a folder of images or score a file of records.
- **Restore and audit tasks:** pull an old backup or archive for a one time check.
- **ML training runs:** train a model to completion, then exit.

Vanya moved the migration out of the init container and into a Job, so it runs exactly once, not once per replica.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: orders-migrate-v142
  namespace: shop
spec:
  backoffLimit: 1
  activeDeadlineSeconds: 900
  ttlSecondsAfterFinished: 86400
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: migrate
          image: registry.example.com/shop/orders-api:1.42.0
          command: ["npx", "prisma", "migrate", "deploy"]
          envFrom:
            - secretRef:
                name: orders-db

```

*job-orders-migrate.yaml*

The release script then waits for the Job before rolling out the new image:

```bash
#!/usr/bin/env bash
set -euo pipefail

VERSION="1.42.0"
NS="shop"

kubectl apply -f job-orders-migrate.yaml
kubectl wait --for=condition=complete job/orders-migrate-v142 -n "$NS" --timeout=900s
kubectl set image deployment/orders-api api="registry.example.com/shop/orders-api:${VERSION}" -n "$NS"
kubectl rollout status deployment/orders-api -n "$NS" --timeout=300s

```

*release.sh*

```plaintext
job.batch/orders-migrate-v142 created
job.batch/orders-migrate-v142 condition met
deployment.apps/orders-api image updated
Waiting for deployment "orders-api" rollout to finish: 2 of 6 updated replicas are available...
deployment "orders-api" successfully rolled out
```

If the migration fails, `kubectl wait` times out, `set -e` stops the script, and the old app version keeps serving. That single property removed the 20 minute crash loop for good.

---

## 5. CronJob Use Cases: Work on a Clock

A CronJob fits any task that a crontab used to run: same work, fixed times.

| Use case | Schedule example | Key setting |
|---|---|---|
| Database backup to S3 | `0 2 * * *` | concurrencyPolicy: Forbid |
| Daily sales report | `30 6 * * *` | timeZone: Asia/Kolkata |
| Expired data cleanup | `0 3 * * *` | startingDeadlineSeconds |
| Cache warm up | `*/30 * * * *` | concurrencyPolicy: Replace |
| Certificate expiry check | `0 9 * * 1` | Alert on failed Jobs |

The cart cleanup became a CronJob at 3 AM IST, the quietest hour for a food delivery app. A node upgrade can no longer trigger it, because restarts happen to Pods, not to the schedule.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: expired-cart-cleanup
  namespace: shop
spec:
  schedule: "0 3 * * *"
  timeZone: "Asia/Kolkata"
  concurrencyPolicy: Forbid
  startingDeadlineSeconds: 900
  jobTemplate:
    spec:
      backoffLimit: 2
      activeDeadlineSeconds: 1800
      template:
        spec:
          restartPolicy: OnFailure
          containers:
            - name: cleanup
              image: registry.example.com/shop/cart-tools:3.1.0
              args: ["purge-expired", "--older-than", "72h"]

```

*cronjob-expired-cart-cleanup.yaml*

> **Note**
> 
> For a quick test you can create a similar CronJob imperatively with `kubectl create cronjob` using `--image` and `--schedule`. Keep the YAML version in Git for real use, because the imperative command cannot set timeZone or concurrencyPolicy.

---

## 6. Combining Them: A Complete Log Pipeline

Real platforms rarely use one object alone. Vanya's finished log pipeline uses three of them, each for the part it is good at.

![Log pipeline in two rows. Top row, left to right: the Fluent Bit DaemonSet, in yellow, with one Pod per node, ships logs to OpenSearch, which holds 7 days of logs. A nightly CronJob archives old indices. That leads to the second row: Amazon S3, in grey, the long term archive. A one off Job restores one day from S3. The final outcome, in black: every log is kept, for search or in the archive.](../images/kubernetes-use-cases/1796028990660-666370125.png)

*A DaemonSet collects, a CronJob archives, and a Job restores when someone asks.*

- **Collect:** the DaemonSet runs forever, one agent per node.
- **Retain:** the CronJob runs at 2 AM IST, snapshots indices older than 7 days to S3 and deletes them from OpenSearch to save disk.
- **Restore:** when the compliance team asks for 14 September, a Job created from a template restores that one snapshot.

The three parts fail differently, so Vanya alerts on them differently: a DaemonSet with fewer READY than DESIRED Pods, a CronJob whose last successful run is older than 26 hours, and any Job with a Failed condition.

---

## 7. When These Objects Are the Wrong Choice

| Situation | Tempting choice | Better choice |
|---|---|---|
| Queue consumer that runs all day | Job that never exits | Deployment, scaled by queue length with KEDA |
| Task every 10 seconds | CronJob, whose smallest step is one minute | Deployment with a loop inside the app |
| Agent on GPU nodes only | Deployment with node affinity | DaemonSet with a nodeSelector |
| Multi step workflow with dependencies | Many CronJobs timed apart | Argo Workflows or a CI pipeline |
| Sleep then run in a loop | Deployment with sleep 86400 | CronJob |

---

## 8. Vanya's Cluster, Fixed Properly

1. **List every workload and ask the three questions:** every node, does it end, does it repeat.
2. **Move node agents to DaemonSets:** the Fluent Bit Deployment became a DaemonSet with tolerations for all nodes.
3. **Move one time work to Jobs:** migrations left the init container and became a Job the release script waits for.
4. **Move scheduled work to CronJobs:** the sleeping cleanup Deployment became a 3 AM IST CronJob with Forbid.
5. **Add one alert per object type:** DaemonSet readiness, CronJob last success time, Job failures.
6. **Write the rules down:** a one page guide in the platform repo so new services start in the right object.

Six weeks later another checkout spike hit during the IPL final. This time all 12 nodes had logs, and the team found a bad payment gateway timeout in 9 minutes. Carts were cleaned once, at 3 AM, and the next three releases migrated the database without a single crash loop.

> 💡 **What changed**
> 
> No new tools were added. The same Fluent Bit, the same cleanup script and the same migration command simply moved into the object whose promise matched what each workload really needed.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a Deployment spreads replicas wherever the scheduler likes; only a DaemonSet guarantees one per node.
- Reality: a migration in an init container runs once per replica, so it races.
- Reality: a CronJob schedule survives Pod restarts and node drains.
- Reality: a Job gives a clear Complete or Failed result a pipeline can wait on.

**❌ Cons**

- Myth: a Deployment with as many replicas as nodes is the same as a DaemonSet.
- Myth: init containers are the right place for database migrations.
- Myth: a loop with sleep inside a Deployment is as good as a CronJob.
- Myth: a bare Pod is fine for one off tasks.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Log agent as a Deployment | Nodes without an agent lose their logs | Use a DaemonSet with tolerations |
| DaemonSet without tolerations | Tainted nodes run no agent | Add tolerations for every taint you use |
| Migration in an init container | Replicas race and crash loop | Run a Job and wait for it before rollout |
| Long running worker as a Job | The Job never completes and blocks pipelines | Use a Deployment |
| Big requests on a DaemonSet | Cost multiplies by the node count | Keep agent requests small and measured |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| When would you use a DaemonSet over a Deployment? | Per node concerns such as logs, metrics, CNI; one Pod per node and new nodes covered automatically |
| How do you run database migrations on Kubernetes? | A Job before the rollout, waited on with kubectl wait or a Helm hook, not an init container per replica |
| Give three CronJob use cases. | Backups, reports, cleanups, with timeZone and Forbid where needed |
| What would you not run as a CronJob? | Anything more frequent than a minute, or long running consumers |
| Describe a pipeline using several workload types. | DaemonSet collects, CronJob archives, Job restores |

#### A weak answer and a strong one

> DaemonSets run on all nodes, Jobs run once and CronJobs run on a schedule.

> I pick by asking three things: must it run on every node, does it end, and does it repeat. Log agents like Fluent Bit are DaemonSets with tolerations, so a new node is covered automatically. Migrations are a Job the release waits on, because an init container runs once per replica and races. Backups and cleanups are CronJobs with timeZone and Forbid. At my last team we fixed missing logs from 9 of 12 nodes by moving the agent from a 3 replica Deployment to a DaemonSet.

---

## 11. Try This Today

On a free kind or minikube cluster, build a small version of Vanya's setup in about 30 minutes.

- **Make more nodes:** with kind, create a cluster with one control plane and two workers using a small kind config file.
- **Run a DaemonSet:** apply a busybox DaemonSet that prints its node name with `echo $NODE_NAME` from the Downward API, then check `kubectl get pods -o wide` shows one Pod per node.
- **Run a Job:** create a Job that runs `sleep 20; echo migrated`, then use `kubectl wait --for=condition=complete` on it.
- **Run a CronJob:** schedule `*/2 * * * *` with timeZone Asia/Kolkata and watch Jobs appear.
- **Compare:** scale a Deployment to 3 replicas on the same cluster and note which nodes it lands on.

---

## 12. Key Takeaways

- Ask in order: every node, does it end, does it repeat.
- DaemonSets run node agents such as log shippers, node exporter and CNI plugins, and follow the node count automatically.
- Jobs run work that must finish once, such as migrations, and give pipelines a clear result to wait on.
- CronJobs replace crontabs and sleep loops for backups, reports and cleanups.
- Real platforms combine them, and each part needs its own kind of alert.
- Next up is **Completion Policy**, which explains how a Job decides it has succeeded or failed when it needs more than one Pod to finish.
