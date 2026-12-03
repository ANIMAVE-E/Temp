# Scale-down behavior

*OpenShift › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-scale-down-behavior

Yuvan is an SRE at a sports streaming company in Chennai. On match nights the playback API on OpenShift runs at 60 pods, serving video manifests to about 1.8 million viewers. When the match ended at 11:40 PM, viewers dropped to 200,000 within ten minutes, and the HPA did what it was built to do. At 11:46 PM it cut the API from 60 pods to 9 in a single step.

Two things went wrong. Pods were killed while requests were still in flight, and the router kept sending traffic to some of them for a few seconds, so about 6,000 requests failed with 502 and 503 errors. Then at 11:52 PM the post match show started, 400,000 viewers came back, and 9 pods could not cope. Four minutes of buffering followed. The next morning finance asked a second question: why had 14 almost empty worker nodes run until 8 AM, at about ₹35 an hour each? Across a 70 match season that waste alone was close to ₹2.7 lakh.

Scaling down looks like the easy direction. Yuvan learned that it needs as much care as scaling up.

![Map of this topic. A black header node named Scale-down behavior points to six parts. Why down is slow, the stabilization window. Tuning scaleDown, window and policies. Which pods go first, ReplicaSet rules. Graceful shutdown, preStop and SIGTERM. Nodes scale down too, and what blocks them. And Yuvan's match night, 60 pods back to 9.](../images/openshift-scale-down-behavior/1796033021083-868998999.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Scale-Down Behavior Means

> 💡 **In one line**
> 
> Scale-down behavior is how an HPA decides when and how fast to remove pods after load falls, together with how those pods, and later their nodes, are shut down without dropping user requests.

It has three layers. The HPA decides the new count using its `scaleDown` rules. The ReplicaSet chooses which pods to delete and Kubernetes terminates them. Later, the cluster autoscaler notices that nodes are underused and removes machines. Each layer has its own settings, and a problem in any one of them hurts users or the bill.

> Scaling up protects users. Scaling down protects money. Done badly, it hurts both.

---

## 2. Why Scaling Down Is Slow on Purpose

Traffic rarely falls in a straight line. It dips, comes back and dips again. If the HPA removed pods on every dip, it would keep adding and removing them, which is called flapping. The scale down stabilization window prevents this.

![Scale down flow in two rows. Top row: load falls when the match is over, recommendations arrive every 15 seconds, and the stabilization window, highlighted in yellow, keeps the highest one. Bottom row: scaleDown policies, also yellow, limit each step, the ReplicaSet picks pods, and the pods terminate gracefully.](../images/openshift-scale-down-behavior/1796033021867-356687530.png)

*The window decides when to shrink. The policies decide how fast.*

Every 15 seconds the HPA calculates a recommendation and stores it. When scaling down, it acts on the **highest** recommendation from the last `stabilizationWindowSeconds`, which is 300 seconds by default. So the count drops only after load has stayed low for the whole window. Then the default policy, 100% per 15 seconds, allows the whole drop at once. That is why Yuvan saw nothing for 5 minutes and then a cliff.

| Setting | Default | Yuvan's value | Why |
|---|---|---|---|
| stabilizationWindowSeconds | 300 | 600 | Covers the gap before the post match show |
| Percent policy | 100 per 15s | 10 per 60s | Shrink in small slices |
| Pods policy | None | 3 per 60s | Keep moving when the count is small |
| selectPolicy | Max | Max | Use whichever policy removes more |
| minReplicas | 1 | 9 | Night time floor for 200,000 viewers |

---

## 3. Tuning scaleDown in the HPA

```bash
oc patch hpa playback-api -n stream --type merge -p '{"spec":{"behavior":{"scaleDown":{"stabilizationWindowSeconds":600,"selectPolicy":"Max","policies":[{"type":"Percent","value":10,"periodSeconds":60},{"type":"Pods","value":3,"periodSeconds":60}]}}}}'
```

*A merge patch replaces the scaleDown block; scaleUp is untouched.*

```plaintext
horizontalpodautoscaler.autoscaling/playback-api patched
```

With these rules, 60 pods become 54, 48, 43, 38 and so on, one step a minute. Percent results are rounded down, and at small counts the Pods policy removes 3 when 10% would remove only 1. The trip from 60 to 9 now takes about 14 minutes after a 10 minute quiet period, instead of one step after 5 minutes.

During the window, `oc describe hpa` tells you exactly why nothing is happening. This is from Yuvan's OpenShift 4.18 cluster at 11:47 PM on the next match night; your numbers will differ.

```bash
oc describe hpa playback-api -n stream | sed -n '/Conditions/,$p'
```

```plaintext
Conditions:
  Type            Status  Reason               Message
  ----            ------  ------               -------
  AbleToScale     True    ScaleDownStabilized  recent recommendations were higher than current one, applying the highest recent recommendation
  ScalingActive   True    ValidMetricFound     the HPA was able to successfully calculate a replica count from cpu resource utilization (percentage of request)
  ScalingLimited  False   DesiredWithinRange   the desired count is within the acceptable range
Events:           <none>
```

`ScaleDownStabilized` means the window is holding the count up. Once it starts shrinking, `ScalingLimited True ScaleDownLimit` appears, which means the policy is limiting each step. Both are signs of a healthy, careful HPA.

---

## 4. Which Pods Go First, and How They Leave

The HPA only lowers `replicas`. The ReplicaSet decides which pods to delete, in this order:

- **Pending first:** pods that are not scheduled yet are removed before running ones.
- **Deletion cost:** pods with a lower `controller.kubernetes.io/pod-deletion-cost` annotation value go first. Use it for a pod holding warm caches.
- **Crowded nodes:** pods on nodes with more replicas of the same set go before pods on nodes with fewer.
- **Newer before older:** a pod created more recently is removed before an older one.

Deleting a pod starts two things at the same time. The endpoints are updated so the Service and the OpenShift router, which is HAProxy, stop sending new traffic. Meanwhile the kubelet runs the `preStop` hook and then sends SIGTERM. Because these run in parallel, a pod with no preStop delay can exit while the router still lists it. That was Yuvan's 6,000 errors.

![Termination of one pod. A black node says the pod is deleted and marked Terminating. It branches two ways at once. One branch: endpoints are updated and the router stops sending traffic. Other branch: the preStop hook, highlighted in yellow, sleeps for 10 seconds, then SIGTERM is sent and the app finishes open requests, and finally the container exits, or gets SIGKILL after the grace period.](../images/openshift-scale-down-behavior/1796033022732-696866657.png)

*The preStop sleep gives the router time to stop sending traffic before the app shuts down.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: playback-api
  namespace: stream
spec:
  selector:
    matchLabels:
      app: playback-api
  template:
    metadata:
      labels:
        app: playback-api
    spec:
      terminationGracePeriodSeconds: 45
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/stream/playback-api:2.14.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
          lifecycle:
            preStop:
              exec:
                command: ["sh", "-c", "sleep 10"]
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
```

*No replicas field, because the HPA owns the count. The grace period covers the 10 second sleep plus shutdown time.*

> **Note**
> 
> terminationGracePeriodSeconds starts counting when preStop starts, not after it. With a 10 second sleep and a 30 second default grace period, the app gets only about 20 seconds to finish after SIGTERM. Yuvan raised it to 45.

---

## 5. When Nodes Scale Down Too

Fewer pods only save money when nodes go away. The cluster autoscaler removes a node when its requested CPU and memory stay below `utilizationThreshold` for `unneededTime` and all its pods can move elsewhere. On OpenShift you set this in the single `ClusterAutoscaler` resource named `default`.

```yaml
apiVersion: autoscaling.openshift.io/v1
kind: ClusterAutoscaler
metadata:
  name: default
spec:
  podPriorityThreshold: -10
  resourceLimits:
    maxNodesTotal: 60
  scaleDown:
    enabled: true
    delayAfterAdd: 10m
    delayAfterDelete: 5m
    delayAfterFailure: 30s
    unneededTime: 5m
    utilizationThreshold: "0.5"
```

*utilizationThreshold is a string between 0 and 1; 0.5 is the default when it is left out.*

| Field | What it controls |
|---|---|
| enabled | Whether the cluster autoscaler removes nodes at all |
| delayAfterAdd | Wait after adding a node before any scale down is considered |
| delayAfterDelete | Wait after removing a node before removing another |
| unneededTime | How long a node must be underused before removal |
| utilizationThreshold | Requested resources below this share make a node a candidate |

A node stays if moving its pods would break a rule. The usual blockers are a PodDisruptionBudget that allows zero disruptions, pods annotated `cluster-autoscaler.kubernetes.io/safe-to-evict: "false"`, pods not managed by any controller, and MachineAutoscaler minimums. Yuvan found two of them in one minute.

```bash
oc get pdb -n stream
oc get pods -A -o json | jq -r '.items[] | select(.metadata.annotations["cluster-autoscaler.kubernetes.io/safe-to-evict"] == "false") | .metadata.namespace + "/" + .metadata.name'
```

```plaintext
NAME           MIN AVAILABLE   MAX UNAVAILABLE   ALLOWED DISRUPTIONS   AGE
playback-api   N/A             0                 0                     96d
stream/session-cache-5f7d8b9c6-2xkqp
stream/session-cache-5f7d8b9c6-9wlm4
stream/session-cache-5f7d8b9c6-h7rtn
stream/session-cache-5f7d8b9c6-q2vzd
stream/session-cache-5f7d8b9c6-x8n5c
```

The PDB had been copied from a database template with `maxUnavailable: 0`, so no node running a playback pod could be drained. Nine such nodes, plus five holding session cache pods marked not safe to evict, made fourteen.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: playback-api
  namespace: stream
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: playback-api
```

*One pod at a time may be evicted. Drains work, and the API never loses more than one pod to them.*

---

## 6. Yuvan's Match Night, Replayed

1. **Slow the HPA:** a 600 second window and 10% or 3 pods per minute for scaleDown.
2. **Raise the floor:** minReplicas 9 matches the real night time audience.
3. **Drain gently:** a 10 second preStop sleep and a 45 second grace period.
4. **Unblock nodes:** the PDB moved to `maxUnavailable: 1`.
5. **Fix the cache:** sessions moved to managed Redis, so the safe-to-evict annotation went away.
6. **Tune the cluster autoscaler:** unneededTime 5 minutes and a 0.5 threshold.

> 💡 **The payoff**
> 
> On the next match night the 600 second window was still holding all 60 pods when the post match show began, so the returning 400,000 viewers saw no buffering. After the show the API shrank one slice a minute. Failed requests during scale down fell from about 6,000 to 3. By 1:10 AM the extra worker nodes were gone, and the night shift no longer cost the company ₹3,900 in idle machines.

---

## 7. Common Myths

**✅ Pros**

- Reality: a PodDisruptionBudget limits evictions such as node drains, not HPA driven scale down.
- Reality: removing pods alone saves little; the money is saved when nodes are removed.
- Reality: the default scale down waits 5 minutes, then can drop to minReplicas in one step.
- Reality: Kubernetes sends SIGTERM, but your app must stop taking work and finish requests itself.

**❌ Cons**

- Myth: a PDB stops the HPA from removing too many pods at once.
- Myth: once the HPA scales down, the cloud bill drops straight away.
- Myth: the default scale down is already gradual.
- Myth: Kubernetes drains requests from a pod automatically before killing it.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No preStop delay | Requests hit pods that already exited, giving 502 errors | Add a short preStop sleep and handle SIGTERM |
| A PDB with maxUnavailable 0 | Nodes can never be drained, so idle machines stay | Allow at least one disruption |
| replicas set in a Deployment the HPA manages | Every apply resets the count and fights the HPA | Leave replicas out and let the HPA own it |
| Grace period shorter than preStop plus shutdown | Pods get SIGKILL in the middle of requests | Size terminationGracePeriodSeconds for both |
| A very long scale down window everywhere | Dev and test clusters stay oversized all night | Use long windows only where traffic bounces |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why is scale down slower than scale up? | 300 second window using the highest recommendation to prevent flapping |
| How do you make scale down gradual? | scaleDown policies such as Percent per minute, plus a sensible minReplicas |
| How do you avoid errors when pods are removed? | preStop sleep, SIGTERM handling, enough grace period, readiness |
| Does a PDB protect against HPA scale down? | No, it limits evictions such as drains by the cluster autoscaler |
| Why are idle nodes not removed? | PDBs with zero disruptions, safe-to-evict false, bare pods, minimums, threshold |

#### A weak answer and a strong one

> The HPA removes pods when CPU goes down, and the cluster removes nodes later.

> Scale down has three layers. The HPA waits for its stabilization window, 300 seconds by default, and then its scaleDown policies set the pace. Pods leave through a preStop sleep and SIGTERM so the router stops sending traffic first. Then the cluster autoscaler removes underused nodes unless a PDB or a safe-to-evict annotation blocks it. On our match nights we used a 600 second window, 10% per minute, and fixed a PDB that was keeping 14 idle nodes alive.

The strong answer covers all three layers and connects each setting to a real outcome.

---

## 10. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. It takes about 30 minutes.

- **Deploy and scale up:** deploy `registry.access.redhat.com/ubi9/httpd-24` as `web` with `--requests=cpu=50m`, add an HPA of 1 to 8 pods at 50% CPU, and load it with a curl loop pod until it reaches 6 or more.
- **Stop the load:** run `oc delete pod load` and watch `oc get hpa web -w`. Time how long it takes to start shrinking and note the size of the first step.
- **Read the reason:** during the wait, find `ScaleDownStabilized` in `oc describe hpa web`.
- **Change the rules:** patch scaleDown to a 120 second window and Pods 1 per 30 seconds, repeat, and compare.
- **Bonus:** run `oc get pdb -A` and look for any with 0 allowed disruptions in your own namespaces.

---

## 11. Key Takeaways

- The HPA scales down only after the highest recommendation of the last 300 seconds drops, then by default all at once.
- scaleDown policies and a realistic minReplicas turn that cliff into a slope.
- A preStop sleep, SIGTERM handling and a long enough grace period stop errors during removal.
- Money is saved only when the cluster autoscaler removes nodes, and PDBs or safe-to-evict annotations can block it.
- PDBs limit evictions, not HPA scale down.
- Next up is **Scheduler**, which explains how OpenShift decides which node each new pod lands on, and why that matters for both scaling directions.
