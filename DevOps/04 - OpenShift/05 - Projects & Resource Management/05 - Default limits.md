# Default limits

*OpenShift › Projects & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-default-limits

Ahana was a platform engineer at an edtech company in Bengaluru that ran mock exams for about two lakh students. The company had thirty OpenShift projects on one 4.16 cluster. After a noisy month of capacity fights, the platform team rolled out ResourceQuotas on CPU and memory to every project on a Monday evening. Nothing broke that night, and everyone went home happy.

On Wednesday morning the normal release train started. By 11 AM, eighteen Deployments across nine teams were stuck with zero new pods. Every ReplicaSet showed the same event: `must specify limits.cpu for: web; limits.memory for: web; requests.cpu for: web; requests.memory for: web`. Most of those apps had been written years ago with no `resources` section at all. The results page for a national mock test was due at 4 PM, and the results API was one of the stuck Deployments.

Ahana did not have time to open eighteen pull requests across nine repositories. What the cluster needed was a sensible value for every container that did not bring its own. That is what **default limits** are for.

![Map of this topic. A black header node, Default limits, points to six parts in a dashed box. In yellow: what defaults are, values filled in for you, and defaults and QoS, Burstable or Guaranteed. In white: why they matter for quotas, HPA and evictions, every new project through the project template, and the four cases, what gets filled in. In grey: interview questions and what they ask.](../images/openshift-default-limits/1796027188872-344288113.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Default Limits Actually Are

> 💡 **In one line**
> 
> Default limits are the CPU and memory requests and limits that a LimitRange fills in automatically for any container that does not set its own, at the moment the pod is created.

They live in a LimitRange of `type: Container`, in two fields. `defaultRequest` is the request a container gets when it has none. `default` is the limit a container gets when it has none. The field is called `default`, not `defaultLimit`, which confuses almost everyone the first time.

OpenShift does not create any default limits for you. A fresh project made with `oc new-project` has no LimitRange, so containers without resources run with no requests and no limits until a cluster admin adds one.

> Defaults are the seatbelt for manifests that forgot their seatbelt. Good teams still write their own values.

---

## 2. Why Containers Without Values Cause Trouble

| Problem | What you see | How defaults help |
|---|---|---|
| Quota on CPU or memory | FailedCreate: must specify requests.cpu | Every container gets a request and limit |
| Node under memory pressure | BestEffort pods evicted first | Pods become Burstable instead |
| Horizontal Pod Autoscaler on CPU | HPA cannot compute utilisation: missing request for cpu | A CPU request exists to compare against |
| Scheduler packing | Pods placed as if they need nothing | Requests give the scheduler real numbers |
| Memory leaks | One container grows until the node suffers | A default limit caps it and the container is OOM killed alone |

---

## 3. The Four Cases: What Gets Filled In

What a container ends up with depends on what it already had. This is where most confusion comes from, so learn these four rows.

| Container has | Request becomes | Limit becomes |
|---|---|---|
| Nothing | defaultRequest from the LimitRange | default from the LimitRange |
| Only a limit | The same as its own limit | Its own limit |
| Only a request | Its own request | default from the LimitRange |
| Both | Its own request | Its own limit |

![A black node at the top, container spec, asks what is already set. It points to a dashed box with four cases: nothing set, which gets defaultRequest and default, in white. Only a request, where the limit comes from default, in yellow. Only a limit, where the request copies the limit, in yellow. Both set, kept as written, in white. The box leads to a black validation node, which checks min, max, ratio and that the request is at most the limit.](../images/openshift-default-limits/1796027189752-562864307.png)

*Defaults only fill gaps. Whatever ends up in the spec is then validated.*

The second row surprises people. If a container sets only a 1 core limit, its request becomes 1 core too, *not* the 100m defaultRequest. Kubernetes copies the limit into the empty request before the LimitRange even looks at it.

The third row has a trap. If a container asks for a 1Gi memory request and the default limit is 512Mi, the filled in limit ends up smaller than the request. That pod is invalid and refused.

```plaintext
The Pod "results-api" is invalid: spec.containers[0].resources.requests: Invalid value: "1Gi": must be less than or equal to memory limit of 512Mi
```

---

## 4. Setting Defaults With a LimitRange

Here is the LimitRange Ahana applied. It has no namespace in the file, so the same file can go into any project with `-n`.

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: default-limits
spec:
  limits:
    - type: Container
      defaultRequest:
        cpu: 100m
        memory: 256Mi
      default:
        cpu: 500m
        memory: 512Mi
      max:
        cpu: "2"
        memory: 2Gi
```

*Defaults must sit between any min and max in the same block, or the API server refuses the LimitRange.*

```bash
oc apply -n results-api -f default-limits.yaml
oc rollout restart deployment/results-api -n results-api
oc get pod -n results-api -l app=results-api -o jsonpath='{.items[0].spec.containers[0].resources}{"\n"}'
```

*Restarting the rollout makes the ReplicaSet try again, now with defaults filled in.*

On the cluster that morning the last command printed this.

```plaintext
{"limits":{"cpu":"500m","memory":"512Mi"},"requests":{"cpu":"100m","memory":"256Mi"}}
```

#### How to tell a value came from the LimitRange

The LimitRanger plugin leaves a note on every pod it changes. It is the quickest way to answer "did the developer set this, or did the cluster?"

```bash
oc get pod -n results-api -l app=results-api -o yaml | grep limit-ranger
```

```plaintext
    kubernetes.io/limit-ranger: 'LimitRanger plugin set: cpu, memory request for container
      results-api; cpu, memory limit for container results-api'
```

> **Note**
> 
> Defaults apply to init containers as well as normal containers. A heavy init container that unzips a 3 GB dataset may need its own values instead of the small default.

---

## 5. How Defaults Change the QoS Class

Kubernetes gives every pod a Quality of Service class from its requests and limits. When a node runs short of memory, the kubelet evicts **BestEffort** pods first, then **Burstable**, and **Guaranteed** last. Defaults quietly move pods between these classes.

![Three rows. First row: defaults filled in, request 100m and limit 500m, in yellow, leads to Burstable, request below limit, in white. Second row: only limits written, so requests copy limits, in yellow, leads to Guaranteed, last to be evicted, in black. Third row: no values and no LimitRange, nothing filled in, in grey, leads to BestEffort, first to be evicted, in grey.](../images/openshift-default-limits/1796027190500-414250926.png)

*The same app can land in any of the three classes depending on defaults and what the manifest set.*

```bash
oc get pods -n results-api -o custom-columns=NAME:.metadata.name,QOS:.status.qosClass
```

```plaintext
NAME                           QOS
results-api-6f8b9c7d54-4kq2m   Burstable
results-api-6f8b9c7d54-9tw7x   Burstable
results-api-6f8b9c7d54-zr5hn   Burstable
```

| QoS class | Rule | With Ahana's defaults |
|---|---|---|
| Guaranteed | Every container has CPU and memory requests equal to limits | Only if the manifest sets equal values |
| Burstable | At least one request or limit, but not Guaranteed | Any container that relied on defaults |
| BestEffort | No requests or limits on any container | Impossible while the LimitRange exists |

---

## 6. Defaults for Every New Project

Applying a LimitRange by hand to thirty projects works once. A new project created next month would start empty again. OpenShift solves this with the **project request template**: every project created through `oc new-project` or the web console is built from it.

```bash
oc adm create-bootstrap-project-template -o yaml > template.yaml
```

*This prints the built in template with the Project and admin RoleBinding objects.*

Ahana added one more item under `objects` in that file:

```yaml
- apiVersion: v1
  kind: LimitRange
  metadata:
    name: default-limits
    namespace: ${PROJECT_NAME}
  spec:
    limits:
      - type: Container
        defaultRequest:
          cpu: 100m
          memory: 256Mi
        default:
          cpu: 500m
          memory: 512Mi
```

```bash
oc create -f template.yaml -n openshift-config
oc patch project.config.openshift.io/cluster --type=merge -p '{"spec":{"projectRequestTemplate":{"name":"project-request"}}}'
```

*The template must live in openshift-config, and the cluster Project config points to it by name.*

The template only affects projects created after the change, and only through the project request flow. A namespace created directly with `oc create namespace` skips it. For the thirty existing projects Ahana used a short loop.

```bash
#!/usr/bin/env bash
set -euo pipefail
for ns in $(oc get namespaces -l tier=apps -o jsonpath='{.items[*].metadata.name}'); do
  oc apply -n "$ns" -f default-limits.yaml
done
```

---

## 7. Ahana's Fix, Step by Step

1. **Confirm the cause:** `oc get events -A --field-selector reason=FailedCreate` showed the same *must specify* message in nine projects.
2. **Pick defaults from data:** the median app used about 80m CPU and 200Mi memory, so 100m and 256Mi requests with 500m and 512Mi limits fit most of them.
3. **Apply to every app project:** the loop above, then `oc rollout restart` on the stuck Deployments.
4. **Check the heavy apps:** the Java based report service needed more, so its team got `oc set resources deployment/reports --requests=cpu=500m,memory=1Gi --limits=cpu=1,memory=2Gi`.
5. **Change the project template:** so the next project starts with defaults.
6. **Ask teams to own their numbers:** defaults are a floor, and each team sets real values in its manifests over the next sprint.

By 12:30 PM all eighteen Deployments had rolled out. The results page went live at 4 PM, served two lakh students without a single eviction, and the quota stayed in place to keep the projects from fighting over capacity again.

> 💡 **What changed**
> 
> No application code changed that day. The cluster simply stopped accepting containers with no numbers and started giving them sensible ones instead.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift creates no LimitRange in new projects unless the template adds one.
- Reality: with only a limit set, the request copies the limit, not defaultRequest.
- Reality: defaults are filled in at creation; running pods need a restart to pick them up.
- Reality: defaults are a safety net, and teams should still size their own apps.

**❌ Cons**

- Myth: every OpenShift project comes with default limits out of the box.
- Myth: defaultRequest always applies when the request is missing.
- Myth: adding a LimitRange updates the resources of running pods.
- Myth: with good defaults, nobody needs to set resources again.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Default limit too small for Java apps | Pods OOM killed on start, CrashLoopBackOff | Give heavy apps explicit values |
| Request set above the default limit | Pod invalid: request must be at most the limit | Set both, or keep requests under the default |
| Expecting defaults on running pods | Old pods still have no resources | Run oc rollout restart after adding defaults |
| Two LimitRanges with defaults in one project | Which default wins is not predictable | Keep one LimitRange per project |
| Changing the template and stopping there | Existing projects still have no defaults | Apply the LimitRange to old projects too |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you set default CPU and memory? | LimitRange type Container with defaultRequest and default |
| Only a limit is set. What is the request? | Equal to the limit, which can make the pod Guaranteed |
| Why add defaults when a quota exists? | Quota refuses pods without requests; defaults fill them in |
| How do you tell values came from defaults? | kubernetes.io/limit-ranger annotation on the pod |
| How do new projects get defaults? | Project request template in openshift-config |

#### A weak answer and a strong one

> You can set default limits in OpenShift so pods do not use too much CPU and memory.

> Defaults come from a LimitRange of type Container: defaultRequest fills a missing request and default fills a missing limit, at admission time, for new pods only. If a container sets only a limit, the request copies the limit instead. I use them so a CPU quota does not break old manifests, so pods are Burstable rather than BestEffort, and so the HPA has a request to work with. New projects get them from the project request template in openshift-config.

The strong answer names the exact fields, knows the only a limit case, explains why defaults matter in practice and covers how they reach new projects.

---

## 11. Try This Today

- **Get a cluster:** OpenShift Local with a free Red Hat developer account, or kind or minikube for the LimitRange part.
- **Add defaults:** create a project, apply the LimitRange above, and run `oc describe limits`.
- **Test all four cases:** create four pods from `registry.access.redhat.com/ubi9/ubi-minimal` running `sleep 3600`: one with nothing, one with only a limit, one with only a request, one with both.
- **Compare:** for each pod, check `.spec.containers[0].resources`, the limit-ranger annotation and `.status.qosClass`, and match them to the four cases table.

---

## 12. Key Takeaways

- Default limits live in a LimitRange of type Container: defaultRequest for requests and default for limits.
- They are filled in at admission time for new pods only, including init containers.
- With only a limit set, the request copies the limit; with only a request set, the limit comes from default.
- Defaults keep quotas, the HPA and the scheduler working, and turn BestEffort pods into Burstable ones.
- The project request template in openshift-config gives every new project the same defaults.
- Next up is **Resource requests**, which explains how the scheduler uses requests to place pods and how to choose the right numbers for your own apps.
