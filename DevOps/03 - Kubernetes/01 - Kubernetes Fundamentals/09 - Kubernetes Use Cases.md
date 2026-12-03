# Kubernetes Use Cases

*Kubernetes › Kubernetes Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubernetes-use-cases

Saanvi was the lead platform engineer at an insurance technology company in Gurugram. The company ran 42 applications on 70 virtual machines, and the cloud bill was about ₹18 lakh a month. When Saanvi pulled the monitoring data, average CPU use across those machines was just 12%. Most servers sat idle, waiting for traffic that came twice a day.

The CTO read the numbers and gave a one line instruction: "Move all 42 apps to Kubernetes this quarter." The list included a quote API that spiked every time a TV ad ran, a nightly renewals job, a photo model for damage claims that needed GPUs, a 2 TB Oracle database and a Windows desktop tool used by the claims team. Saanvi knew from a friend's company that a rushed "everything on Kubernetes" plan had ended with a database Pod losing a day of data. The real question was not whether Kubernetes was good. It was which of these 42 workloads Kubernetes was good *for*.

![Map of this topic. A black header node reads Kubernetes Use Cases and points to six parts. Web apps and APIs, they autoscale, in yellow. GPUs, data and edge, which need extra care, in yellow. Batch jobs, Jobs and CronJobs. Choosing well, Saanvi's 42 apps. CI and previews, a namespace per PR. And interview questions, what they really ask, in grey.](../images/kubernetes-kubernetes-use-cases/1796028493291-584015434.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Kubernetes Use Case Really Is

> 💡 **In one line**
> 
> A Kubernetes use case is a kind of workload whose needs, such as running many copies, scaling with traffic, running on a schedule or sharing a pool of machines, match what Kubernetes objects already provide, so the cluster does the hard work instead of your scripts.

Kubernetes is a general platform, but it is not equally good at everything. It shines when a workload can be described with its built in objects: Deployments, Jobs, CronJobs, StatefulSets, Services and namespaces. The further a workload is from those shapes, the more effort you spend bending it to fit.

Below are the use cases you will meet most often, with the real YAML for each, and a way to decide where a workload belongs.

---

## 2. Web Apps, APIs and Microservices

This is the classic use case and the reason most teams adopt Kubernetes. A stateless service, one where any copy can answer any request, maps perfectly to a Deployment. Add a HorizontalPodAutoscaler and the number of copies follows the traffic.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: quote-api
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: quote-api
  minReplicas: 3
  maxReplicas: 20
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

*hpa.yaml: keep between 3 and 20 copies of quote-api, aiming for 70% average CPU against each Pod's CPU request.*

During a TV ad break, Saanvi checked the autoscaler. This output is from an EKS cluster with metrics-server installed; your numbers will differ.

```bash
kubectl get hpa quote-api
```

```plaintext
NAME        REFERENCE              TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
quote-api   Deployment/quote-api   cpu: 84%/70%   3         20        6          3d
```

The HPA uses a simple formula: desired replicas = ceil(current replicas × current usage ÷ target). Here that is ceil(6 × 84 ÷ 70) = ceil(7.2) = 8, so two more Pods are on the way.

![Autoscaling loop in two rows. First row: metrics-server reads Pod CPU. The HPA controller, in yellow, compares 84% with the 70% target. The Deployment changes replicas from 6 to 8. Second row: the scheduler places the new Pods. If there is no room left, in yellow, Pods wait as Pending. The node autoscaler, in black, adds a node.](../images/kubernetes-kubernetes-use-cases/1796028494279-952297996.png)

*Pod autoscaling and node autoscaling work together. The HPA adds Pods, and a node autoscaler adds machines when Pods cannot fit.*

The node autoscaler is usually Cluster Autoscaler, or Karpenter on EKS. This loop is why spiky, customer facing APIs are the strongest Kubernetes use case: you pay for extra capacity only while the spike lasts.

---

## 3. Batch Jobs and Scheduled Work

Not every program runs forever. Reports, data imports, invoice generation and nightly renewals start, do their work and stop. Kubernetes has two objects for this: a **Job** runs Pods until they finish successfully, and a **CronJob** creates Jobs on a schedule.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: policy-renewals
spec:
  schedule: "30 1 * * *"
  timeZone: "Asia/Kolkata"
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 3
  jobTemplate:
    spec:
      backoffLimit: 2
      activeDeadlineSeconds: 3600
      template:
        spec:
          restartPolicy: Never
          containers:
            - name: renewals
              image: ghcr.io/surakshit/renewals:3.1.0
              args: ["--date", "yesterday"]
              resources:
                requests:
                  cpu: "1"
                  memory: 2Gi
```

*cron.yaml: run the renewals job at 1:30 AM India time, never two at once, retry twice, and give up after one hour.*

- **timeZone:** without it, the schedule follows the controller's time zone, usually UTC. Forgetting this is a classic way to run a job five and a half hours late.
- **concurrencyPolicy: Forbid:** if yesterday's run is still going, today's run is skipped instead of overlapping.
- **backoffLimit and activeDeadlineSeconds:** limit retries and total run time, so a stuck job cannot hold resources all night.

```bash
kubectl get cronjob policy-renewals
kubectl get jobs
```

```plaintext
NAME              SCHEDULE     TIMEZONE       SUSPEND   ACTIVE   LAST SCHEDULE   AGE
policy-renewals   30 1 * * *   Asia/Kolkata   False     0        7h              12d

NAME                       STATUS     COMPLETIONS   DURATION   AGE
policy-renewals-29933040   Complete   1/1           14m        7h
```

*The Job name ends with the scheduled time in minutes since the Unix epoch. The STATUS column appears in recent kubectl versions.*

The real win is sharing. The renewals job used to own a large VM that sat idle 23 hours a day. On Kubernetes it borrows CPU from the same nodes the daytime APIs use, then gives it back.

---

## 4. CI Runners and Preview Environments

Engineering teams also use Kubernetes for their own tooling. Two patterns are very common.

- **CI runners as Pods:** GitHub's Actions Runner Controller and the GitLab Runner Kubernetes executor start a fresh Pod for each pipeline job and remove it afterwards. No more long lived build servers filling up with old files.
- **Preview environments:** every pull request gets its own namespace with a copy of the app, so testers and product managers can click through a change before it merges.

```bash
kubectl create namespace pr-1423
kubectl apply -f quota.yaml
kubectl -n pr-1423 apply -f k8s/
kubectl -n pr-1423 get pods
```

*Create a namespace for pull request 1423, cap its resources, deploy the app into it and check the Pods.*

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: preview-limits
  namespace: pr-1423
spec:
  hard:
    requests.cpu: "2"
    requests.memory: 4Gi
    pods: "10"
```

*quota.yaml: one preview environment can never request more than 2 CPUs, 4 GiB of memory or 10 Pods.*

```plaintext
namespace/pr-1423 created
resourcequota/preview-limits created
deployment.apps/quote-api created
service/quote-api created

NAME                         READY   STATUS    RESTARTS   AGE
quote-api-5b8d6f7c9d-r4kzn   1/1     Running   0          22s
```

When the pull request merges, one command removes everything inside: `kubectl delete namespace pr-1423`. A ResourceQuota is important here, because without it one forgotten preview can quietly eat a whole node.

---

## 5. GPUs, Stateful Data and Edge Sites

These use cases are real and growing, but each one needs more care than a stateless API.

#### Machine learning on GPUs

With the NVIDIA device plugin or the NVIDIA GPU Operator installed, a GPU becomes a resource you can request like CPU. Teams often run a separate GPU node group with a taint, so only GPU work lands there.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: claim-photo-train
spec:
  backoffLimit: 1
  template:
    spec:
      restartPolicy: Never
      tolerations:
        - key: nvidia.com/gpu
          operator: Exists
          effect: NoSchedule
      containers:
        - name: train
          image: nvcr.io/nvidia/pytorch:24.10-py3
          command: ["python", "train.py", "--epochs", "20"]
          resources:
            limits:
              nvidia.com/gpu: 1
```

*gpu.yaml: a training Job that asks for one GPU and tolerates the taint on GPU nodes.*

Expensive GPU nodes can scale to zero when no training runs. Tools such as Kubeflow and KServe build training pipelines and model serving on top of these same objects.

#### Databases and queues

StatefulSets give Pods stable names and their own persistent volumes, and operators such as CloudNativePG for PostgreSQL and Strimzi for Kafka automate backups, failover and upgrades. It works well when the team understands storage and has tested restores. Many teams still choose a managed service such as Amazon RDS for important databases, and that is a perfectly sound decision.

#### Edge and on premises sites

Lightweight distributions like K3s run on small machines in factories, retail stores and branch offices, so the same manifests can deploy to a data centre and to 300 store servers. Banks and government projects with data residency rules also run Kubernetes on premises, often with Red Hat OpenShift.

---

## 6. Choosing the Right Workloads

| Workload | Fit | Kubernetes objects | Watch out for |
|---|---|---|---|
| Stateless APIs and web apps | Strong | Deployment, Service, HPA | Missing readiness probes and requests |
| Batch and scheduled jobs | Strong | Job, CronJob | Time zones, retries, overlapping runs |
| CI runners, preview environments | Strong | Pods, namespaces, ResourceQuota | Forgotten namespaces wasting money |
| ML training and inference | Good | Job, Deployment, GPU resources | GPU cost when nodes sit idle |
| Databases and message queues | Possible with skill | StatefulSet, operators, PVCs | Backups, failover, storage speed |
| GUI desktop apps, licensed appliances | Poor | None that fit well | Keep them on VMs |

![Decision flow from top to bottom. A black node says a workload to place. A yellow question asks whether it is a stateless service where any copy can serve. If yes, it is a strong fit for a Deployment and HPA. If no, a yellow question asks whether it runs and then finishes, such as reports, imports or training. If yes, it is a good fit for a Job or CronJob. If no, a yellow question asks whether it holds important data, such as databases and queues. If yes, in grey, prefer a managed service first, and an operator only if the skills exist in house. If no, in grey, check special needs such as a GUI, licences or kernel needs.](../images/kubernetes-kubernetes-use-cases/1796028495290-152765423.png)

*Three questions sort most workloads in a few minutes.*

> 💡 **The sharing argument**
> 
> Most of the money Kubernetes saves comes from bin packing: many small workloads share a pool of nodes instead of each owning a mostly idle VM. A daytime API and a nightly batch job can use the same CPU at different hours.

---

## 7. Saanvi's Migration, Replayed Properly

Instead of moving all 42 apps at once, Saanvi ran the decision flow on each one and shared a simple spreadsheet with the CTO.

1. **Sort the list:** 29 stateless services, 6 batch jobs, 1 GPU training workload and 6 others.
2. **Start with stateless:** the quote API went first, with an HPA from 3 to 20 replicas and Karpenter for nodes.
3. **Move the batch work:** the 6 nightly jobs became CronJobs with `timeZone: Asia/Kolkata` and deadlines.
4. **Add a GPU pool:** the claim photo model trains as a Job on a GPU node group that scales to zero.
5. **Leave the rest alone:** Oracle moved to Amazon RDS for Oracle, and the Windows claims tool and four vendor appliances stayed on VMs.
6. **Measure:** compare monthly cost and incident count after each wave.

After four months, 36 workloads ran on 18 EKS nodes plus a GPU group that was usually empty. Average node CPU rose from 12% to 55%. The monthly bill dropped from ₹18 lakh to about ₹10.5 lakh, and during the next TV campaign the quote API scaled to 14 Pods and back without anyone touching it. The CTO got the savings, and nobody lost a day of data.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes is excellent for stateless services and batch work, and a judgement call for the rest.
- Reality: savings come from sharing nodes and right sizing requests, not from Kubernetes itself.
- Reality: stateful workloads can run well with operators, but only with tested backups and skilled people.
- Reality: small teams with a few services often do better on simpler managed platforms.

**❌ Cons**

- Myth: every application should run on Kubernetes.
- Myth: moving to Kubernetes automatically cuts the cloud bill.
- Myth: databases can never run on Kubernetes.
- Myth: Kubernetes is worth it even for a single small website.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Lifting every VM app as it is | Stateful or GUI apps break or need ugly workarounds | Sort workloads first and move stateless ones first |
| No CPU requests on autoscaled Pods | The HPA cannot compute utilisation and never scales | Set requests on every container |
| CronJob without timeZone | Jobs run at UTC times, hours off from what users expect | Set timeZone or convert the schedule carefully |
| Database in a plain Deployment | Data disappears when the Pod is rescheduled | Use a StatefulSet with an operator or a managed database |
| Preview namespaces never deleted | Dozens of idle environments raise the bill | Delete the namespace when the PR closes and add quotas |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are common Kubernetes use cases? | Stateless services, batch and CronJobs, CI runners, preview environments, ML on GPUs, edge |
| When would you not use Kubernetes? | Single small app, GUI or licensed software, team without skills, simpler managed options |
| How does Kubernetes save cost? | Bin packing, autoscaling Pods and nodes, scale to zero, right sized requests |
| Would you run a database on Kubernetes? | StatefulSets and operators are possible; weigh skills, backups and managed services |
| How does the HPA decide replicas? | Metrics from metrics-server, target utilisation against requests, the ceil formula |

#### A weak answer and a strong one

> Kubernetes is used to run containers, so any application can be moved to it to make it scalable.

> Kubernetes fits workloads that match its objects. Stateless APIs use Deployments with an HPA, batch work uses Jobs and CronJobs, and CI runners and preview environments use short lived Pods and namespaces. GPU training works with the device plugin. Databases are possible with operators, but I would pick a managed service unless the team has tested restores. In one migration we sorted 42 apps this way, moved 36, and cut the bill by about 40%.

The strong answer names the right objects for each use case, admits where Kubernetes is a poor fit and backs it up with a real result.

---

## 11. Try This Today

Try three use cases on a free local cluster in about 30 minutes.

- **Create a cluster:** install kind and run `kind create cluster --name lab`.
- **Batch:** run `kubectl create cronjob hello --image=busybox:1.37 --schedule="*/1 * * * *" -- date`, wait two minutes, then check `kubectl get jobs` and read a log with `kubectl logs job/JOB_NAME`.
- **Preview environment:** run `kubectl create namespace pr-1`, deploy nginx into it with `kubectl -n pr-1 create deployment web --image=nginx:1.27`, then delete the whole namespace.
- **Autoscaling:** install metrics-server from its official manifest and add the `--kubelet-insecure-tls` argument for kind. Create `kubectl create deployment web --image=nginx:1.27`, give it a CPU request with `kubectl set resources deployment web --requests=cpu=100m`, then save the hpa.yaml from this lesson with the target changed to `web` and `minReplicas: 1`, apply it and watch `kubectl get hpa`.
- **Clean up:** `kind delete cluster --name lab`.

---

## 12. Key Takeaways

- Kubernetes fits best when a workload maps to its objects: Deployments, Jobs, CronJobs, StatefulSets and namespaces.
- Stateless APIs with an HPA and node autoscaling are the strongest use case.
- Batch jobs, CI runners and preview environments share nodes and save real money.
- GPUs, databases and edge sites work well but need extra skill and care.
- Sort workloads before migrating, and leave poor fits on VMs or managed services.
- Next up is **Control Plane**, which opens up the brain of the cluster: the API server, etcd, the scheduler and the controllers that made every use case here possible.
