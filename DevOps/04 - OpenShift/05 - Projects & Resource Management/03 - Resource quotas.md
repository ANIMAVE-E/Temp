# Resource quotas

*OpenShift › Projects & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-resource-quotas

Rishi was a platform engineer at a health insurance company in Pune. The company ran one shared OpenShift 4.16 cluster for eleven development teams: twelve worker nodes with 8 vCPU and 32 GiB of RAM each, so 96 vCPU in total. Every team had its own project, and nobody had ever set a ceiling on any of them. It had worked fine for a year, so nobody thought about it.

Then one Thursday the claims analytics team started a load test in the `claims-batch` project. Someone scaled a Deployment to 60 replicas, each requesting 1 CPU and 2 GiB of memory. Within ten minutes the scheduler had handed 60 cores to one test. The payments team was in the middle of a release, and their new pods sat in *Pending* with `Insufficient cpu`. The release slipped by three hours, the cluster autoscaler added four extra worker nodes, and the cloud bill for that month went up by about ₹1.8 lakh.

The post mortem had one action item with Rishi's name on it: make sure no single project can ever eat the whole cluster again. The tool for that job is the **ResourceQuota**.

![Map of this topic. A black header node, Resource quotas, points to six parts in a dashed box. In yellow: what a quota is, a project ceiling, and scopes, BestEffort and more. In white: enforcement through admission checks, team budgets with ClusterResourceQuota, and what you can limit, meaning CPU, storage and objects. In grey: interview questions and what they ask.](../images/openshift-resource-quotas/1796026877150-864812863.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Resource Quota Actually Is

> 💡 **In one line**
> 
> A ResourceQuota is a Kubernetes object placed in one project that sets hard upper limits on the total CPU, memory, storage and number of objects that everything in that project can use together.

A quota does not look at one pod. It looks at the **sum** of everything in the project. If the quota says `requests.cpu: "8"`, the CPU requests of all running pods in that project added together can never go above 8 cores. The ninth core is refused, no matter which pod asks for it.

ResourceQuota is a core Kubernetes resource (`apiVersion: v1`), so everything in this lesson works the same on plain Kubernetes. OpenShift adds one extra object on top, the **ClusterResourceQuota**, which shares one budget across several projects. You will meet it in section 7.

> A quota is a budget for a project. The scheduler spends from the cluster; the quota decides how much each project is allowed to spend.

---

## 2. Why a Shared Cluster Needs Quotas

Without quotas, a cluster is first come, first served. Whoever deploys first gets the capacity. That is fine for one team and dangerous for eleven.

| What happens without a quota | Real effect | Quota that prevents it |
|---|---|---|
| A team scales a Deployment to 60 replicas by mistake | Other teams' pods stay Pending | requests.cpu and requests.memory |
| A test creates hundreds of PVCs and never deletes them | Storage bill grows every month | persistentvolumeclaims and requests.storage |
| Someone creates Services of type LoadBalancer | Each one creates a paid cloud load balancer | services.loadbalancers: "0" |
| A broken CronJob leaves thousands of finished pods | etcd and the API server slow down | pods and count/jobs.batch |
| A team stores huge Secrets and ConfigMaps | etcd grows past its comfortable size | secrets and configmaps |

Quotas also make capacity planning honest. When every project has a ceiling, the platform team can add up the ceilings and compare them with the cluster size. Rishi's cluster had 96 vCPU and no ceilings, so nobody could say how much each team was really promised.

---

## 3. How Quota Enforcement Works

Quotas are enforced by an **admission plugin** inside the API server. Every time something tries to create or update an object in a project, the plugin adds the new request to what is already used and compares the total with the hard limit. If it fits, the object is saved. If it does not, the API server returns `403 Forbidden` and nothing is created.

![Flow from top to bottom. A user runs oc apply and a Deployment asks for 3 replicas. The ReplicaSet controller creates 3 pod objects. Each pod passes through ResourceQuota admission, highlighted in yellow, which compares used plus requested against the hard limit. If it fits, the pod is saved and quota usage goes up, shown in black. If it is over the limit, the API server returns 403 Forbidden and a FailedCreate event is recorded, shown in grey.](../images/openshift-resource-quotas/1796026878473-510126144.png)

*The quota check happens before the pod exists. A refused pod is never scheduled at all.*

Three details matter in real incidents.

- **It checks at creation time:** lowering a quota below current usage does not kill running pods. It only blocks new ones until usage drops.
- **Deployments fail quietly:** when you run `oc apply` on a Deployment, the Deployment itself is accepted. It is the ReplicaSet that fails to create pods, so the error shows up as an event, not in your terminal.
- **A quota on CPU or memory needs values on every pod:** if the quota limits `requests.cpu`, every new container must state a CPU request, or a LimitRange must fill one in. Otherwise the pod is refused.

---

## 4. Writing Your First ResourceQuota

Here is the compute quota Rishi wrote for `claims-batch`. It caps requests at 8 cores and 16 GiB, limits at twice that, and the project at 40 pods.

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: compute-quota
  namespace: claims-batch
spec:
  hard:
    requests.cpu: "8"
    requests.memory: 16Gi
    limits.cpu: "16"
    limits.memory: 32Gi
    pods: "40"
```

*Numbers are quoted so YAML keeps them as strings. 8 means 8 cores; 500m would mean half a core.*

```bash
oc apply -f compute-quota.yaml
oc describe quota compute-quota -n claims-batch
```

*Creating a quota needs cluster admin rights. A normal project admin can read quotas but not change them.*

On an OpenShift 4.16 cluster, a few minutes after the load test pods were scaled back, the output looks like this; your numbers will differ.

```plaintext
Name:            compute-quota
Namespace:       claims-batch
Resource         Used   Hard
--------         ----   ----
limits.cpu       6      16
limits.memory    12Gi   32Gi
pods             12     40
requests.cpu     3500m  8
requests.memory  7Gi    16Gi
```

You can also create a quick quota straight from the command line, which is handy in a lab.

```bash
oc create quota compute-quota --hard=requests.cpu=8,requests.memory=16Gi,pods=40 -n claims-batch
oc get quota -n claims-batch
```

#### What a refusal looks like

When the team scaled the test Deployment up again, the extra pods were refused. The message never reached their terminal, so they found it in the events.

```bash
oc get events -n claims-batch --field-selector reason=FailedCreate
```

```plaintext
LAST SEEN   TYPE      REASON         OBJECT                           MESSAGE
14s         Warning   FailedCreate   replicaset/load-test-6c9d7f8b5   Error creating: pods "load-test-6c9d7f8b5-x7k2p" is forbidden: exceeded quota: compute-quota, requested: requests.cpu=1, used: requests.cpu=8, limited: requests.cpu=8
```

Read the last part slowly: *requested* is what the new pod wanted, *used* is what the project already holds, and *limited* is the hard ceiling. Those three numbers tell you exactly why the pod was refused.

---

## 5. What You Can Limit

Compute is only one part. A second quota for the same project can cover storage and object counts.

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: objects-quota
  namespace: claims-batch
spec:
  hard:
    persistentvolumeclaims: "10"
    requests.storage: 200Gi
    gp3-csi.storageclass.storage.k8s.io/requests.storage: 150Gi
    services.loadbalancers: "0"
    services.nodeports: "0"
    secrets: "50"
    configmaps: "50"
    count/deployments.apps: "20"
    count/buildconfigs.build.openshift.io: "10"
    count/imagestreams.image.openshift.io: "15"
```

*The count/ syntax works for any resource, including OpenShift ones like BuildConfigs and ImageStreams.*

| Quota key | What it limits | Typical use |
|---|---|---|
| requests.cpu, requests.memory | Sum of requests of all non terminal pods | Fair share of guaranteed capacity |
| limits.cpu, limits.memory | Sum of limits of all non terminal pods | Stops heavy overcommit |
| pods | Number of non terminal pods | Protects the API server and nodes |
| requests.storage | Total storage asked for by all PVCs | Controls storage cost |
| <class>.storageclass.storage.k8s.io/requests.storage | Storage from one StorageClass only | Keep fast, expensive disks small |
| requests.ephemeral-storage | Local scratch disk on nodes | Stops pods filling node disks |
| services.loadbalancers, services.nodeports | Special Service types | No surprise cloud load balancers |
| count/<resource>.<group> | Any namespaced object | Deployments, Jobs, BuildConfigs, Routes |

#### Quota scopes

A quota can also apply to only some pods by adding `scopes`. The common ones are `BestEffort` (pods with no requests or limits), `NotBestEffort`, `Terminating` (pods that have `activeDeadlineSeconds` set) and `NotTerminating`. A `scopeSelector` can also match a `PriorityClass`.

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: besteffort-pods
  namespace: claims-batch
spec:
  hard:
    pods: "5"
  scopes:
    - BestEffort
```

*At most 5 pods with no requests or limits at all. A BestEffort scope can only limit the pod count.*

---

## 6. Quotas Across Many Projects: ClusterResourceQuota

The claims team actually owned three projects: `claims-dev`, `claims-test` and `claims-batch`. A separate quota on each would let them use 24 cores in dev even on a quiet week, while batch was starved. What Rishi wanted was one budget for the whole team. OpenShift solves this with **ClusterResourceQuota**, a cluster scoped object that selects projects by label or annotation and adds up their usage.

```yaml
apiVersion: quota.openshift.io/v1
kind: ClusterResourceQuota
metadata:
  name: team-claims
spec:
  selector:
    labels:
      matchLabels:
        team: claims
  quota:
    hard:
      requests.cpu: "24"
      requests.memory: 48Gi
      pods: "120"
```

```bash
oc label namespace claims-dev claims-test claims-batch team=claims
oc apply -f team-claims.yaml
oc describe clusterresourcequota team-claims
```

```plaintext
Name:        team-claims
Created:     2 minutes ago
Labels:      <none>
Annotations: <none>
Namespace Selector: ["claims-batch" "claims-dev" "claims-test"]
Label Selector: team=claims
AnnotationSelector: map[]
Resource         Used   Hard
--------         ----   ----
pods             41     120
requests.cpu     21     24
requests.memory  39Gi   48Gi
```

![A black node at the top, ClusterResourceQuota team-claims with 24 CPU, points to a yellow label selector node, team=claims. The selector matches three white project nodes: claims-dev with 6 CPU used, claims-test with 8 CPU used and claims-batch with 7 CPU used. All three feed a yellow shared usage node showing 21 of 24 CPU.](../images/openshift-resource-quotas/1796026880007-511674149.png)

*One budget, three projects. Usage is added up across every project the selector matches.*

Developers inside those projects usually cannot read the cluster scoped object itself, so OpenShift gives them a read only, namespaced view instead: `oc describe appliedclusterresourcequota -n claims-dev`. There is also a short form for the create command: `oc create clusterquota for-user --project-annotation-selector openshift.io/requester=asha --hard pods=10`, a classic pattern that caps every project one person requests.

> **Note**
> 
> Labels on a project are part of the selector. Anyone who can change a namespace's labels can move it in or out of a ClusterResourceQuota, so only cluster admins should be able to label namespaces.

---

## 7. Rishi's Fix, Step by Step

Rishi rolled quotas out over one week without breaking a single running app.

1. **Measure first:** `oc adm top pods -n claims-batch` and the monitoring dashboards showed what each project really used on a normal day.
2. **Add LimitRanges:** so pods without requests get sensible defaults and are not refused once the quota exists.
3. **Label projects by team:** `team=claims`, `team=payments` and so on.
4. **Create one ClusterResourceQuota per team:** sized from real usage plus 30% headroom.
5. **Add an object quota per project:** `services.loadbalancers: "0"`, a PVC count and a storage total.
6. **Alert before the wall:** a monitoring rule fires when any quota passes 85% so teams ask for more before they hit 100%.

Two weeks later the analytics team ran the same 60 replica load test. Twenty four pods started, the rest were refused with a clear *exceeded quota* event, and the payments release that afternoon went out on time. The extra autoscaled nodes were never needed again, and the bill dropped back by the same ₹1.8 lakh.

> 💡 **What changed**
> 
> The cluster did not get bigger. Every team simply got a known budget, and the API server enforced it before the scheduler ever saw the pods.

---

## 8. Common Myths

**✅ Pros**

- Reality: a quota limits the total for the project; a LimitRange limits each pod or container.
- Reality: lowering a quota never evicts running pods; it only blocks new ones.
- Reality: quotas count requests and limits you declare, not what the app actually uses right now.
- Reality: ClusterResourceQuota is an OpenShift object; plain Kubernetes only has per namespace quotas.

**❌ Cons**

- Myth: a quota stops one big pod from using too much CPU.
- Myth: shrinking a quota frees capacity straight away.
- Myth: quotas measure real CPU usage from metrics.
- Myth: every Kubernetes cluster can share one quota across namespaces.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding a CPU quota with no LimitRange | Pods without requests are refused with must specify requests.cpu | Add a LimitRange with default requests first |
| Looking for the error in oc apply output | Deployment is accepted, pods never appear | Check oc get events for FailedCreate |
| Setting the quota from a guess | Teams hit the wall on day one | Size it from real usage plus headroom |
| Forgetting storage and LoadBalancer quotas | Costs grow outside compute | Add requests.storage and services.loadbalancers |
| Letting project admins edit namespace labels | Projects escape a ClusterResourceQuota | Keep labelling rights with cluster admins |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a ResourceQuota? | Per project ceiling on summed requests, limits, storage and object counts |
| Quota vs LimitRange? | Quota is the project total; LimitRange is per container or pod and sets defaults |
| Where is a quota enforced? | Admission plugin in the API server, at create and update time |
| Pods are missing after a scale up. Why? | Exceeded quota; check FailedCreate events on the ReplicaSet |
| How do you share one budget across projects? | ClusterResourceQuota with a label or annotation selector |

#### A weak answer and a strong one

> A resource quota limits how much CPU and memory a pod can use in OpenShift.

> A ResourceQuota caps the total that one project can request: CPU, memory, storage and object counts like pods or LoadBalancer Services. The API server's admission plugin checks used plus requested against the hard limit and returns 403 if it does not fit, so a Deployment scale up shows up as FailedCreate events. Per container sizes come from a LimitRange. In OpenShift I use ClusterResourceQuota to give a team one budget across their dev, test and batch projects.

The strong answer gets the scope right (project total, not one pod), explains where enforcement happens, knows how the failure looks in practice and mentions the OpenShift specific object.

---

## 11. Try This Today

ResourceQuota is core Kubernetes, so you can practise for free on your laptop in about 20 minutes.

- **Get a cluster:** install OpenShift Local with a free Red Hat developer account, or use kind or minikube if your laptop has less than 16 GB of RAM.
- **Create a project and quota:** `oc new-project quota-lab` then `oc create quota lab --hard=requests.cpu=1,pods=3`.
- **Hit the wall:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=5` and add requests with `oc set resources deployment/web --requests=cpu=200m`.
- **Read the evidence:** run `oc describe quota lab` and `oc get events --field-selector reason=FailedCreate`, and explain to yourself why only 3 pods are running.

---

## 12. Key Takeaways

- A ResourceQuota sets hard ceilings on the total CPU, memory, storage and object counts of one project.
- The API server enforces it at admission time, so refused pods never reach the scheduler.
- A quota on CPU or memory means every new container must declare requests and limits, or get them from a LimitRange.
- Refusals from Deployments show up as FailedCreate events, not in your oc apply output.
- ClusterResourceQuota is the OpenShift way to give one team a single budget across many projects.
- Next up is **Limit ranges**, which sets minimum, maximum and default sizes for every single container and pod in a project.
