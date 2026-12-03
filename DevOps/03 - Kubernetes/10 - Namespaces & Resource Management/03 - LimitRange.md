# LimitRange

*Kubernetes › Namespaces & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-limitrange

Vanya was a platform engineer at a logistics SaaS company in Pune. Six product teams shared one EKS cluster of nine worker nodes, each with 4 vCPU and 16 GiB of memory, and every team had its own namespace. Most developers wrote Deployments without any `resources` section at all. For months nobody noticed, because the cluster had spare room.

Then one Tuesday the analytics team shipped a report generator with no requests and no limits. It loaded a month of shipment data into memory and climbed past 13 GiB on a single node. The node ran out of memory, and 11 pods on it were OOMKilled or evicted, including two replicas of the order tracking API. Customers saw failed tracking pages for 18 minutes. Vanya added a ResourceQuota to every namespace that evening. The next morning 23 deployments failed with `must specify limits.cpu`, because a compute quota forces every pod to declare requests and limits. Now the developers were angry too. What Vanya actually needed was a small object that fills in sensible values and blocks absurd ones, one container at a time.

![Map of this topic. At the top is LimitRange. Below it are six parts: per container rules inside one namespace. LimitRange versus quota, each item versus the total. Default values that fill missing requests. Min, max and ratio rules that reject oversized pods. Pod and PVC rules for totals and storage size. And interview questions, what they really ask.](../images/kubernetes-limitrange/1796028719085-212364172.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a LimitRange Actually Is

> 💡 **In one line**
> 
> A LimitRange is a namespaced Kubernetes object that sets default requests and limits, plus minimum and maximum values, for each container, pod or PersistentVolumeClaim created in that namespace.

A LimitRange does not cap the namespace as a whole. It shapes every *single* object as it is created. It can do two jobs. First, it can **fill in** CPU and memory requests and limits that a developer forgot to write. Second, it can **reject** a container whose values fall outside an allowed range, for example a container asking for 3 CPU when the namespace allows at most 2.

Behind the object sits the `LimitRanger` admission plugin. It is enabled by default on the API server, including on managed services like Amazon EKS, Azure Kubernetes Service and Google Kubernetes Engine. You do not install anything. You only create LimitRange objects.

> ResourceQuota is the monthly budget of a team. LimitRange is the rule for each single purchase.

---

## 2. LimitRange Versus ResourceQuota

These two objects are often confused, and in real clusters they almost always appear together.

|  | LimitRange | ResourceQuota |
|---|---|---|
| What it looks at | Each container, pod or PVC on its own | The sum of everything in the namespace |
| Can it add values? | Yes, it fills default requests and limits | No, it only counts and rejects |
| Typical rule | No container above 2 CPU or 2Gi memory | Whole namespace at most 16 CPU and 32Gi |
| Error you see | maximum cpu usage per Container is 2 | exceeded quota: team-quota |
| Order in admission | Runs first | Runs after LimitRange |
| Effect on running pods | None, only new objects | None, only new objects |

The order matters. Because LimitRange runs first and fills in missing values, a pod that forgot its requests still passes a compute quota. That is exactly the gap Vanya fell into: a quota without a LimitRange beside it.

---

## 3. Where LimitRange Runs in the API Server

Every pod, whether you create it with `kubectl apply` or a ReplicaSet creates it for a Deployment, goes through the same admission chain before it is stored.

![Admission flow in two rows. First row: kubectl apply or a ReplicaSet sends a pod. The API server checks authentication and RBAC. LimitRanger mutates the pod, filling missing values, highlighted in yellow. Second row: LimitRanger validates min, max and ratio, highlighted in yellow. ResourceQuota checks the namespace total. The pod is saved to etcd and the scheduler picks it up, the final outcome in black. A dashed arrow labelled out of range goes from LimitRanger validation to a grey box: 403 Forbidden, the pod is never created.](../images/kubernetes-limitrange/1796028719836-700921494.png)

*LimitRanger acts twice: once to fill gaps, once to enforce the range. A pod that fails never reaches the scheduler.*

The mutating step happens before any validation, so the values you see on a running pod may not be the values in your YAML file. LimitRanger even leaves a note on the pod in an annotation called `kubernetes.io/limit-ranger`, which you will see in section 5.

> **Note**
> 
> If a Deployment's pods are rejected, `kubectl apply` on the Deployment still prints *configured*. The rejection happens later, when the ReplicaSet tries to create pods, so the error lives in the ReplicaSet events, not in your terminal.

---

## 4. Writing Your First LimitRange

Here is the LimitRange Vanya rolled out to each team namespace. It covers both jobs: defaults and bounds.

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: container-defaults
  namespace: team-payments
spec:
  limits:
    - type: Container
      defaultRequest:
        cpu: 250m
        memory: 256Mi
      default:
        cpu: 500m
        memory: 512Mi
      min:
        cpu: 50m
        memory: 64Mi
      max:
        cpu: "2"
        memory: 2Gi
      maxLimitRequestRatio:
        cpu: "4"
```

*limitrange.yaml: one rule of type Container with all five fields.*

- **defaultRequest:** the request given to a container that did not set one.
- **default:** the *limit* given to a container that did not set one. The name is confusing, so read it as default limit.
- **min:** the smallest request allowed. Anything lower is rejected.
- **max:** the largest limit allowed. Anything higher is rejected.
- **maxLimitRequestRatio:** how many times larger the limit may be than the request.

The API server checks that the numbers make sense together: min must not be above defaultRequest, defaultRequest must not be above default, and default must not be above max. Apply it and read it back.

```bash
kubectl apply -f limitrange.yaml
kubectl describe limitrange container-defaults -n team-payments
```

```plaintext
limitrange/container-defaults created
Name:       container-defaults
Namespace:  team-payments
Type        Resource  Min   Max  Default Request  Default Limit  Max Limit/Request Ratio
----        --------  ---   ---  ---------------  -------------  -----------------------
Container   cpu       50m   2    250m             500m           4
Container   memory    64Mi  2Gi  256Mi            512Mi          -
```

This is the output shape you get from kubectl against any recent cluster. The table is the fastest way to answer a developer who asks why their pod got 500m of CPU.

---

## 5. How Default Values Get Filled In

Defaults are applied per container and per resource, and there are three cases to remember.

![Decision diagram. At the top in black: a container in the Pod spec with some values missing. It branches into three white boxes: nothing set, the container gets defaultRequest and default. Only limit set, the request copies the limit. Only request set, the limit comes from default. All three arrows lead to a yellow box: then validation, min, max and ratio are checked.](../images/kubernetes-limitrange/1796028720554-553756479.png)

*Filling comes first, checking comes second, for every container in the pod.*

| What the container sets | Request it ends up with | Limit it ends up with |
|---|---|---|
| Nothing | defaultRequest (250m, 256Mi) | default (500m, 512Mi) |
| Only a limit of 1 CPU | 1 CPU, copied from its own limit | 1 CPU |
| Only a request of 300m | 300m | default (500m) |
| Only a request of 800m | 800m | default 500m, so the pod is rejected |

The last row catches people often. A request can never be higher than a limit, so a container asking for 800m with no limit gets the default limit of 500m and fails validation. The fix is to set an explicit limit in the manifest.

You can see exactly what LimitRanger did on any pod:

```bash
kubectl run web --image=nginx:1.27 -n team-payments
kubectl get pod web -n team-payments -o jsonpath='{.spec.containers[0].resources}{"\n"}{.metadata.annotations.kubernetes\.io/limit-ranger}{"\n"}'
```

```plaintext
pod/web created
{"limits":{"cpu":"500m","memory":"512Mi"},"requests":{"cpu":"250m","memory":"256Mi"}}
LimitRanger plugin set: cpu, memory request for container web; cpu, memory limit for container web
```

> **Note**
> 
> A LimitRange with only `max` and no `default` still sets defaults. The API server copies max into default, and default into defaultRequest. Every container that forgot its resources then reserves the maximum, which can make a namespace look full very fast. Always set default and defaultRequest on purpose.

---

## 6. Min, Max, Ratio, and Rules for Pods and Storage

#### When a value is out of range

Bounds are checked after defaults are filled. A pod that breaks a rule is refused with a clear message.

```bash
kubectl apply -f big-pod.yaml -n team-payments
```

```plaintext
Error from server (Forbidden): error when creating "big-pod.yaml": pods "big-pod" is forbidden: maximum cpu usage per Container is 2, but limit is 3
```

The ratio rule protects nodes from heavy overcommitment. With `maxLimitRequestRatio` of 4 for CPU, a container with a request of 100m may have a limit of at most 400m. A limit of 1 CPU gives a ratio of 10 and is refused with *cpu max limit to request ratio per Container is 4, but provided ratio is 10.000000*.

#### Rules for the whole pod

A rule of `type: Pod` looks at the sum of all containers in the pod. It supports min, max and maxLimitRequestRatio, but not defaults.

#### Rules for storage requests

A rule of `type: PersistentVolumeClaim` bounds how much storage a single claim can ask for, so nobody accidentally requests a 2 TiB disk.

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: pod-and-storage
  namespace: team-payments
spec:
  limits:
    - type: Pod
      max:
        cpu: "4"
        memory: 4Gi
    - type: PersistentVolumeClaim
      min:
        storage: 1Gi
      max:
        storage: 50Gi
```

*A second LimitRange with no defaults, so it never competes with container-defaults.*

You can keep several LimitRanges in a namespace, and all their bounds apply. But if two of them set defaults for the same resource, the Kubernetes documentation warns that which default wins is not deterministic. Keep defaults in exactly one object.

---

## 7. Vanya's Rollout, Done Properly

Vanya rolled the LimitRange out to all six namespaces in one afternoon without breaking a single deployment.

1. **Measure first:** `kubectl top pods -A` and two weeks of metrics showed most API containers used 100m to 300m CPU and 150 to 400 MiB memory.
2. **Pick defaults from data:** defaultRequest of 250m and 256Mi, default limit of 500m and 512Mi.
3. **Set a ceiling:** max of 2 CPU and 2Gi per container, which would have stopped the 13 GiB report pod at admission.
4. **Find conflicts before applying:** list every container whose request was above 500m with no limit, and add explicit limits to those manifests first.
5. **Apply per namespace:** one LimitRange for defaults and bounds, plus the existing ResourceQuota.
6. **Roll pods:** `kubectl rollout restart deployment -n team-analytics`, since existing pods keep their old values until they are recreated.
7. **Watch the ReplicaSets:** check for FailedCreate events in the next hour.

```bash
kubectl get events -n team-analytics --field-selector reason=FailedCreate
```

```plaintext
LAST SEEN   TYPE      REASON         OBJECT                           MESSAGE
42s         Warning   FailedCreate   replicaset/report-gen-6c9f8b7d4   Error creating: pods "report-gen-6c9f8b7d4-" is forbidden: maximum memory usage per Container is 2Gi, but limit is 3Gi
```

Only the report generator failed, and that was the point. The analytics team moved it to a dedicated namespace with a larger ceiling and its own node pool. The failed deployments from the quota stopped too, because every container now had requests and limits filled in.

> 💡 **What changed**
> 
> Developers still write no resources section if they forget, and nothing breaks. The platform fills in safe values, blocks the one container that could take down a node, and leaves a clear error in the events when it does.

---

## 8. Common Myths

**✅ Pros**

- Reality: LimitRange only checks objects when they are created; running pods keep their values.
- Reality: LimitRange shapes each container and ResourceQuota caps the total, so you need both.
- Reality: the field called default is the default limit; defaultRequest is the request.
- Reality: LimitRanger is on by default, so you only create the object.

**❌ Cons**

- Myth: adding a LimitRange instantly resizes every running pod.
- Myth: a ResourceQuota makes LimitRange unnecessary.
- Myth: the default field sets the default request.
- Myth: you must install an add on or a webhook to use LimitRange.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Setting only max | Max is copied into default and defaultRequest, so every pod reserves the maximum | Always set default and defaultRequest explicitly |
| Request above the default limit with no limit | Request ends up above limit and the pod is rejected | Set an explicit limit in that manifest |
| Checking only kubectl apply output | Deployment says configured while no pods get created | Read ReplicaSet events for FailedCreate |
| Two LimitRanges with defaults | Which default applies is not deterministic | Keep all defaults in one object |
| Defaults that break the ratio | Every defaulted pod is rejected | Keep default divided by defaultRequest within maxLimitRequestRatio |
| Expecting old pods to change | Running pods keep old values | Run a rollout restart after adding the rule |

---

## 10. Interview Questions on This Topic

LimitRange usually comes up right after ResourceQuota, often as "how would you stop one team from crashing a shared cluster?"

| Question | What a strong answer includes |
|---|---|
| What is a LimitRange? | Namespaced object, per container, pod or PVC, defaults plus min, max and ratio |
| LimitRange vs ResourceQuota? | Per object vs namespace total, LimitRange runs first and can fill values |
| What does the default field do? | Sets the default limit; defaultRequest sets the request |
| Does it change running pods? | No, admission time only; recreate pods to apply it |
| A Deployment applies but no pods appear. Why? | Admission rejection; check ReplicaSet FailedCreate events |
| Only a limit is set. What is the request? | The request copies the limit, not defaultRequest |

#### A weak answer and a strong one

> LimitRange is used to limit resources in Kubernetes so that pods do not use too much.

> A LimitRange is a namespaced object enforced by the LimitRanger admission plugin. It fills default requests and limits for containers that skip them and rejects any container, pod or PVC outside min, max or the limit to request ratio. It works per object, while ResourceQuota caps the namespace total, and it runs first so defaulted pods pass a compute quota. When we added one, the only failure was a 3Gi report pod against a 2Gi max, which we found in the ReplicaSet events.

The strong answer names the admission plugin, separates it from ResourceQuota, explains the ordering and ends with a real debugging step.

---

## 11. Try This Today

Use a free local cluster with kind or minikube. It takes about 15 minutes.

- **Create a cluster:** `kind create cluster --name lr-lab`, then `kubectl create namespace lab`.
- **Apply the rule:** save the container-defaults YAML from section 4 with namespace set to lab and apply it.
- **Test defaults:** `kubectl run web --image=nginx:1.27 -n lab`, then read its resources and the limit-ranger annotation as in section 5.
- **Test the max:** create a pod with a 3 CPU limit and read the Forbidden error.
- **Test the trap:** create a Deployment with a 800m CPU request and no limit, run `kubectl get events -n lab`, and find the FailedCreate event.
- **Clean up:** `kind delete cluster --name lr-lab`.

---

## 12. Key Takeaways

- A LimitRange shapes each container, pod or PVC in a namespace; ResourceQuota caps the namespace total.
- defaultRequest sets the default request, and default sets the default limit.
- min, max and maxLimitRequestRatio reject objects outside the range with a 403 Forbidden.
- It works only at admission time, so existing pods need a restart to pick up new rules.
- Rejected Deployment pods show up as FailedCreate events on the ReplicaSet, not in kubectl apply output.
- Next up is **Resource Requests**, which explains what a request really reserves on a node and how the scheduler uses it.
