# Limit ranges

*OpenShift › Projects & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-limit-ranges

Samar was the only DevOps engineer at a logistics startup in Gurugram that tracked about 40,000 delivery riders across North India. Everything ran on a small OpenShift 4.15 cluster: six worker nodes with 16 GiB of RAM each. The production project already had a ResourceQuota, so Samar felt safe. No team could use more than 24 GiB in total.

On the last evening of the month, the finance team's monthly report job started. A developer had copied its manifest from a blog and given the container a memory request of 256 MiB and a limit of 12 GiB. The scheduler placed pods by their requests, so it happily put the report on the same node as the rider tracking API. As the report loaded three months of trips into memory, it climbed past 11 GiB. The node ran out of memory, the kernel started killing processes, and the kubelet evicted 17 pods. Rider locations stopped updating for 25 minutes during the evening dinner rush.

The quota had done its job: the project total was within budget. What nobody had limited was the size of a *single* container. That is exactly what a **LimitRange** is for.

![Map of this topic. A black header node, Limit ranges, points to six parts in a dashed box. In yellow: what a LimitRange is, rules for each pod, and the ratio rule, limit versus request. In white: quota versus LimitRange, total versus single item, pods, PVCs and images, meaning more than containers, and the admission flow, default then validate. In grey: interview questions and what they ask.](../images/openshift-limit-ranges/1796027018292-503525519.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a LimitRange Actually Is

> 💡 **In one line**
> 
> A LimitRange is a Kubernetes object in one project that sets the minimum and maximum CPU, memory and storage that each single container, pod or PersistentVolumeClaim may ask for, and can fill in default values when they are missing.

Where a ResourceQuota watches the whole project, a LimitRange looks at one item at a time. Every new container is checked against the rules: is its request at least the minimum, is its limit at most the maximum, and is the gap between request and limit reasonable? If any answer is no, the object is refused.

LimitRange is a core Kubernetes resource with `apiVersion: v1`. OpenShift supports every standard type and adds two of its own for images, which you will see in section 5. The short name is `limits`, so `oc get limits` works.

> A quota is the budget for the whole family. A LimitRange is the rule that no single person can take more than one plate at a time.

---

## 2. LimitRange and ResourceQuota Side by Side

Beginners mix these two up all the time. They work together, and most production projects have both.

|  | ResourceQuota | LimitRange |
|---|---|---|
| Looks at | The sum of everything in the project | Each container, pod or PVC on its own |
| Typical rule | At most 24 GiB of memory requests in total | No container above 2 GiB of memory |
| Can set defaults | No | Yes, default and defaultRequest |
| Object counts | Yes, pods, Services, PVCs and more | No |
| Failure message | exceeded quota | maximum memory usage per Container |
| Who usually creates it | Cluster admin | Cluster admin |

In Samar's incident the quota was fine at 18 GiB of 24 GiB. One container with a 12 GiB limit was the problem, and only a LimitRange could have stopped it.

---

## 3. How a LimitRange Works at Admission

The **LimitRanger** admission plugin in the API server runs on every pod and PVC create request. It does two jobs in order. First it *mutates* the object by filling in any missing request or limit from the LimitRange defaults. Then it *validates* the result against min, max and the ratio rule. Only after that does the quota plugin add the pod to the project total.

![Flow from top to bottom. A new pod arrives from a ReplicaSet or oc apply. LimitRanger defaults fill in missing requests and limits. LimitRanger then validates against min, max and ratio, highlighted in yellow. If the pod breaks a rule it gets 403 Forbidden with a maximum usage per Container message, shown in grey. If it passes, it goes to the quota check for the project total and is then saved, ready for the scheduler, shown in black.](../images/openshift-limit-ranges/1796027019348-81791606.png)

*Defaults first, then validation, then the quota. The order explains most LimitRange surprises.*

- **Only new objects:** a LimitRange added today does not touch pods that are already running. They are checked the next time they are recreated.
- **Defaults help the quota:** a quota on CPU refuses pods without CPU requests, and LimitRange defaults are the usual fix.
- **Deployments fail as events:** like quotas, a LimitRange refusal for a Deployment appears as a `FailedCreate` event on the ReplicaSet.

---

## 4. Writing a LimitRange for Containers

Here is the LimitRange Samar added to `tracking-prod` after the incident. Each block under `limits` applies to one `type`.

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: core-limits
  namespace: tracking-prod
spec:
  limits:
    - type: Container
      min:
        cpu: 50m
        memory: 64Mi
      max:
        cpu: "2"
        memory: 2Gi
      defaultRequest:
        cpu: 100m
        memory: 256Mi
      default:
        cpu: 500m
        memory: 512Mi
      maxLimitRequestRatio:
        cpu: "4"
        memory: "4"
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

*One object can hold rules for containers, whole pods and PVCs together.*

| Field | Meaning for a Container | Checked against |
|---|---|---|
| min | Smallest allowed value | The request |
| max | Largest allowed value | The limit |
| defaultRequest | Request filled in when missing | Applied before validation |
| default | Limit filled in when missing | Applied before validation |
| maxLimitRequestRatio | Largest allowed limit divided by request | Limit and request together |

```bash
oc apply -f core-limits.yaml
oc describe limitrange core-limits -n tracking-prod
```

On an OpenShift 4.15 cluster the output looks like this.

```plaintext
Name:                  core-limits
Namespace:             tracking-prod
Type                   Resource  Min   Max   Default Request  Default Limit  Max Limit/Request Ratio
----                   --------  ---   ---   ---------------  -------------  -----------------------
Container              cpu       50m   2     100m             500m           4
Container              memory    64Mi  2Gi   256Mi            512Mi          4
Pod                    cpu       -     4     -                -              -
Pod                    memory    -     4Gi   -                -              -
PersistentVolumeClaim  storage   1Gi   50Gi  -                -              -
```

> **Note**
> 
> Default values are a big topic on their own, and the next lesson covers exactly how they are filled in. This lesson focuses on the min, max and ratio rules that keep single items in shape.

---

## 5. Pods, PVCs and OpenShift Image Limits

#### Pod type

A `type: Pod` rule adds up all containers in the pod. Samar's rule says a whole pod can never go above 4 cores or 4 GiB, even if it has three containers that each stay under the container maximum. Pod rules support `min`, `max` and `maxLimitRequestRatio`, but not defaults.

#### PersistentVolumeClaim type

A `type: PersistentVolumeClaim` rule sets the smallest and largest volume one claim may ask for. With the rule above, a PVC asking for 2 TB is refused at once, long before anyone gets a storage bill.

#### OpenShift image types

OpenShift adds two types that apply to its internal image registry. They cap how big a single pushed image can be and how many tags and images one ImageStream may hold.

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: image-limits
  namespace: tracking-prod
spec:
  limits:
    - type: openshift.io/Image
      max:
        storage: 1Gi
    - type: openshift.io/ImageStream
      max:
        openshift.io/image-tags: 20
        openshift.io/images: 30
```

*Useful in build heavy projects where old tags pile up in the integrated registry.*

---

## 6. The Ratio Rule, Explained

The `maxLimitRequestRatio` field is the one that would have saved Samar's evening. The scheduler places pods using their **requests**. If a container requests 256 MiB but may grow to 12 GiB, the node has made a promise it cannot keep. A ratio of 4 means the limit can be at most four times the request, so the scheduler's view and reality stay close.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: monthly-report
  namespace: tracking-prod
spec:
  containers:
    - name: report
      image: quay.io/fleetline/monthly-report:2.3.1
      resources:
        requests:
          cpu: 250m
          memory: 256Mi
        limits:
          cpu: "1"
          memory: 12Gi
```

*The same resources the report job had on the night of the incident.*

```bash
oc apply -f monthly-report.yaml
```

```plaintext
Error from server (Forbidden): error when creating "monthly-report.yaml": pods "monthly-report" is forbidden: [maximum memory usage per Container is 2Gi, but limit is 12Gi, memory max limit to request ratio per Container is 4, but provided ratio is 48.000000]
```

![Two rows. Top row from left to right: the container asks for a request of 256Mi and a limit of 12Gi. The max check, in yellow, finds 12Gi above the 2Gi maximum. The ratio check, in yellow, computes 12Gi divided by 256Mi as 48. Second row: the rule says the ratio can be at most 4, so the pod is refused because both rules are broken, shown in black.](../images/openshift-limit-ranges/1796027020501-222719392.png)

*One manifest, two broken rules. The API server lists both in a single error.*

The CPU part passes: 1 core divided by 250m is exactly 4, which the rule allows. The memory part breaks both the maximum and the ratio, and the API server reports both together in square brackets.

---

## 7. Samar's Fix, Step by Step

1. **Look at real usage:** `oc adm top pods -n tracking-prod` over a busy week showed no normal service above 1.4 GiB.
2. **Pick limits from that data:** 2 GiB and 2 cores per container, 4 GiB per pod, ratio 4.
3. **Fix the outliers first:** the report job got `oc set resources` with a 1 GiB request and 2 GiB limit, and its query was changed to stream rows instead of loading everything.
4. **Apply the LimitRange:** `oc apply -f core-limits.yaml`, then roll each Deployment so every pod passes the new rules.
5. **Watch for refusals:** `oc get events -A --field-selector reason=FailedCreate` for a few days.
6. **Put it in the project template:** so every new project starts with the same rules.

At the end of the next month the report job ran with a 2 GiB limit and finished in eleven minutes. The tracking API never noticed it was running, and riders' locations kept updating right through dinner.

> 💡 **What changed**
> 
> The node is the same size. The difference is that no single container can now promise the scheduler 256 MiB and then quietly take 12 GiB.

---

## 8. Common Myths

**✅ Pros**

- Reality: a quota cannot stop one huge container; a LimitRange max can.
- Reality: a new LimitRange does not change running pods; they are checked when recreated.
- Reality: LimitRanges cover pods, PVCs and OpenShift images, not only containers.
- Reality: the ratio rule protects nodes from overcommit even when limits look small.

**❌ Cons**

- Myth: if the project has a quota, single containers are already safe.
- Myth: applying a LimitRange resizes every running pod straight away.
- Myth: LimitRanges only deal with container CPU and memory.
- Myth: limits alone are enough; requests do not matter.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Setting max below what a real service needs | Rollouts fail with maximum usage per Container | Size max from real usage plus headroom |
| Default limit above the max | The API server rejects the LimitRange | Keep default and defaultRequest between min and max |
| Two LimitRanges in one project | Which default applies is not predictable | Keep one LimitRange per project |
| Ignoring the ratio rule | Pods request little and use a lot, nodes run out of memory | Set maxLimitRequestRatio, often 2 to 4 |
| Checking oc apply output only | Deployment looks fine but no pods appear | Read FailedCreate events on the ReplicaSet |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a LimitRange? | Per container, pod or PVC min, max, defaults and ratio in one project |
| LimitRange vs ResourceQuota? | Single item rules versus project totals; they work together |
| What does maxLimitRequestRatio do? | Caps limit divided by request so scheduling stays honest |
| When is a LimitRange applied? | At admission, defaults first then validation, only on new objects |
| What is OpenShift specific here? | openshift.io/Image and openshift.io/ImageStream types for the registry |

#### A weak answer and a strong one

> A LimitRange limits the resources in a namespace, like a quota.

> A LimitRange sets rules for each single container, pod or PVC in a project: min, max, default values and a max limit to request ratio. The LimitRanger admission plugin fills in defaults and then validates every new object, so existing pods are untouched. A quota caps the project total, so you need both. I once saw a container request 256 MiB with a 12 GiB limit take down a node; a ratio of 4 and a 2 GiB max would have refused it.

The strong answer separates it from a quota, explains when it runs, names the ratio rule and ties it to a real failure.

---

## 11. Try This Today

- **Get a cluster:** OpenShift Local with a free Red Hat developer account, or kind or minikube, since LimitRange is core Kubernetes.
- **Create the rules:** `oc new-project limits-lab`, then apply a LimitRange with container max memory 512Mi and ratio 2.
- **Break them on purpose:** create a pod with request 128Mi and limit 1Gi, and read the error. It should list both the max and the ratio rule.
- **Fix and compare:** change it to request 256Mi and limit 512Mi, apply again, and run `oc describe limits` to match each number with the rule it passed.

---

## 12. Key Takeaways

- A LimitRange sets min, max, defaults and a limit to request ratio for each container, pod or PVC in a project.
- A ResourceQuota caps the project total; a LimitRange stops any single item from being too big or too small.
- The LimitRanger plugin fills in defaults first, then validates, and only for new objects.
- maxLimitRequestRatio keeps requests honest, so the scheduler does not overpack nodes.
- OpenShift adds image and ImageStream limit types for its internal registry.
- Next up is **Default limits**, which shows exactly how missing requests and limits get filled in and how that changes a pod's QoS class.
