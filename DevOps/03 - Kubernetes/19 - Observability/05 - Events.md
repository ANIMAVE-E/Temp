# Events

*Kubernetes › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-events

Saanvi was a platform engineer at a logistics company in Chennai that tracked about 1.2 lakh parcels a day for online sellers. At 6 PM on a Thursday the team shipped version 3.4 of `shipment-tracker`. Twenty five minutes later, the rollout was still stuck. The three new Pods sat in *ContainerCreating*, the old Pods kept serving, and about 40,000 status updates were piling up in the queue because the new version was supposed to drain them faster.

`kubectl logs` returned nothing useful because the container had never started. The Deployment just said it was progressing. Saanvi's manager asked a simple question in the incident channel: what is Kubernetes actually waiting for? The answer had been sitting in the cluster the whole time, written down by the kubelet every few minutes, in objects called **Events**. This lesson shows how to read them and how Saanvi used them to unblock the release.

![Map of this topic. A black header node, Events, points to a dashed box with six parts in two rows. What an Event is, a short note on an object. Anatomy and sources, who writes them. Reading events, describe, kubectl events and filters. Reasons to know, what each one means. Lifetime and export, one hour and then gone. Interview questions, what they really ask.](../images/kubernetes-events/1796029537866-931141418.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Event Is

> 💡 **In one line**
> 
> A Kubernetes Event is a short, time stamped API object that a component such as the scheduler, the kubelet or a controller writes to say what it did or what went wrong with another object, like a Pod, Node or Deployment.

Logs come from your application. Events come from Kubernetes itself. When the scheduler cannot place a Pod, when the kubelet pulls an image, when a probe fails or when a Deployment scales a ReplicaSet, the component involved records an Event. Each Event points at the object it is about, has a type of `Normal` or `Warning`, a one word `reason` and a human readable `message`.

Events are the first place to look whenever an object is not doing what you expect and the app's own logs are empty. That covers Pods stuck in *Pending* or *ContainerCreating*, image pull errors and failed volume mounts, which happen before your code runs at all.

> If the container never started, there are no logs. There are still Events.

---

## 2. Anatomy of an Event and Who Writes It

Events are normal namespaced objects stored through the API server. This is one of the Events from Saanvi's stuck rollout, fetched with `kubectl get event NAME -n logistics -o yaml` and trimmed a little.

```yaml
apiVersion: v1
kind: Event
metadata:
  name: shipment-tracker-6d8f7c9b5-q7wzn.187a3c2e9f1b4d10
  namespace: logistics
  creationTimestamp: "2026-11-20T12:31:40Z"
type: Warning
reason: FailedMount
message: 'MountVolume.SetUp failed for volume "tracker-config" : configmap "tracker-config-v2" not found'
involvedObject:
  apiVersion: v1
  kind: Pod
  name: shipment-tracker-6d8f7c9b5-q7wzn
  namespace: logistics
  uid: 3f9c1a52-7b0e-4d6a-9e21-5c8b7d4f2a10
source:
  component: kubelet
  host: ip-10-20-3-114.ap-south-1.compute.internal
reportingComponent: kubelet
reportingInstance: ip-10-20-3-114.ap-south-1.compute.internal
firstTimestamp: "2026-11-20T12:31:40Z"
lastTimestamp: "2026-11-20T12:44:51Z"
count: 7
```

*One Warning event written by the kubelet about a Pod.*

- **type:** `Normal` for routine steps, `Warning` for anything that went wrong or needs attention.
- **reason:** a short machine friendly word such as `FailedMount`, good for filtering and alerting.
- **involvedObject:** the object the event is about. The newer `events.k8s.io/v1` API calls this field `regarding`.
- **source and reportingComponent:** who wrote it, and on which node.
- **count, firstTimestamp, lastTimestamp:** repeats of the same event are merged into one object with a counter instead of creating thousands of copies.

Newer components such as the scheduler write through the `events.k8s.io/v1` API. Those events carry an `eventTime` and a `series` block for repeats, so their `lastTimestamp` can be empty when you read them through the core API. Keep that in mind when sorting.

![How events flow in two rows. First row, the writers: the scheduler, which writes FailedScheduling; the kubelet, which writes Pulled and FailedMount; and controllers, which write ScalingReplicaSet. All three send events to the second row. The API server, highlighted in yellow, stores Event objects, which go to etcd where they are kept about one hour, and finally you read them with kubectl events, shown as the black node.](../images/kubernetes-events/1796029538682-980580126.png)

*Many components write events, the API server stores them for a short time, and you read them with kubectl.*

---

## 3. Reading Events: Three Ways

#### kubectl describe

The quickest view for one object. The Events section at the bottom lists only events about that object. Outputs below are from Saanvi's EKS cluster; your names and times will differ.

```bash
kubectl describe pod shipment-tracker-6d8f7c9b5-q7wzn -n logistics
```

```plaintext
Events:
  Type     Reason       Age                  From               Message
  ----     ------       ----                 ----               -------
  Normal   Scheduled    14m                  default-scheduler  Successfully assigned logistics/shipment-tracker-6d8f7c9b5-q7wzn to ip-10-20-3-114.ap-south-1.compute.internal
  Warning  FailedMount  57s (x7 over 14m)    kubelet            MountVolume.SetUp failed for volume "tracker-config" : configmap "tracker-config-v2" not found
```

Notice `x7 over 14m`. That is the count field at work: the same failure, seven times, merged into one line.

#### kubectl events

Available as `kubectl events` since Kubernetes 1.26. It sorts by time for you and has friendly filters.

```bash
kubectl events -n logistics --types=Warning
kubectl events -n logistics --for deployment/shipment-tracker
kubectl events -A --types=Warning --watch
```

*Only warnings in a namespace, events about one object, and a live stream of warnings across the cluster.*

```plaintext
LAST SEEN           TYPE      REASON              OBJECT                                 MESSAGE
14m                 Normal    ScalingReplicaSet   Deployment/shipment-tracker            Scaled up replica set shipment-tracker-6d8f7c9b5 from 0 to 2
57s (x7 over 14m)   Warning   FailedMount         Pod/shipment-tracker-6d8f7c9b5-q7wzn   MountVolume.SetUp failed for volume "tracker-config" : configmap "tracker-config-v2" not found
```

#### kubectl get events with selectors

The older command, still very useful for scripts because it supports field selectors and custom columns.

```bash
kubectl get events -n logistics --sort-by=.metadata.creationTimestamp
kubectl get events -n logistics --field-selector type=Warning,reason=FailedMount
kubectl get events -n logistics --field-selector involvedObject.kind=Pod,involvedObject.name=shipment-tracker-6d8f7c9b5-q7wzn
```

> **Note**
> 
> Without a sort flag, `kubectl get events` is not in time order, which confuses many beginners. Sort by `.metadata.creationTimestamp`, which is always set, or simply use `kubectl events`. Node events live in the `default` namespace, so add `-A` when you are chasing a node problem.

---

## 4. Reasons You Will See Again and Again

| Reason | Written by | What it means | First thing to check |
|---|---|---|---|
| FailedScheduling | Scheduler | No node fits the Pod | Requests, taints, node affinity, PVC zone |
| FailedMount | kubelet | A volume could not be mounted | ConfigMap, Secret or PVC exists in this namespace |
| Failed / ErrImagePull | kubelet | Image pull failed | Image name, tag, registry credentials |
| BackOff | kubelet | Container keeps crashing, restarts are delayed | kubectl logs --previous |
| Unhealthy | kubelet | Liveness or readiness probe failed | Probe path, port and timing |
| Evicted | kubelet | Pod removed under node pressure | Node memory or disk, Pod usage |
| ScalingReplicaSet | Deployment controller | A rollout step happened | Normal, useful for timelines |

![Decision tree. A black node, Warning event on a Pod, branches three ways. FailedScheduling, highlighted in yellow, means no node fits, so check requests, taints and affinity. FailedMount means a volume is not ready, so check the ConfigMap, Secret or PVC. BackOff or Unhealthy means the app or its probe fails, so check logs with the previous flag and the probes.](../images/kubernetes-events/1796029539864-372496520.png)

*The reason field tells you where to look next.*

A typical scheduling message looks like this. Read it as a count of nodes and the reason each group was rejected.

```plaintext
0/5 nodes are available: 2 Insufficient memory, 3 node(s) had untolerated taint {dedicated: batch}. preemption: 0/5 nodes are available: 2 No preemption victims found for incoming pod, 3 Preemption is not helpful for scheduling.
```

---

## 5. How Long Events Last, and Keeping Them Longer

Events are deliberately short lived. The API server deletes them after the time set by its `--event-ttl` flag, which defaults to one hour. On managed clusters you usually cannot change it. Events are also best effort: under heavy load some can be dropped or rate limited, and very large clusters sometimes keep them in a separate etcd so they do not slow down the main data store.

> 💡 **Why this matters on call**
> 
> If you are paged at 3 AM for something that started at 1:30 AM, the events that explain it may already be gone. Events are a live diagnostic tool, not an audit trail. For history, ship them somewhere that keeps data.

A common way to keep them is the OpenTelemetry Collector's `k8sobjects` receiver, from the contrib distribution, which watches events and sends them to your log backend like any other log line.

```yaml
receivers:
  k8sobjects:
    auth_type: serviceAccount
    objects:
      - name: events
        mode: watch
        group: events.k8s.io
exporters:
  otlphttp:
    endpoint: https://otel-gateway.example.com
service:
  pipelines:
    logs:
      receivers: [k8sobjects]
      exporters: [otlphttp]
```

*The collector needs a ServiceAccount with RBAC to list and watch events. Each event becomes a log record you can search later.*

For a quick daily check without any extra tooling, a short script that counts distinct Warning events by reason works well.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: warn-summary.sh NAMESPACE}"

kubectl get events -n "${ns}" --field-selector type=Warning \
  -o custom-columns='REASON:.reason,KIND:.involvedObject.kind' --no-headers \
  | sort | uniq -c | sort -rn
```

*warn-summary.sh counts Warning events by reason and object kind in one namespace.*

```plaintext
      3 FailedMount   Pod
      2 Unhealthy     Pod
```

---

## 6. Saanvi's Rollout, Solved Properly

1. **Ask the cluster:** `kubectl events -n logistics --types=Warning` showed three FailedMount warnings, one per new Pod.
2. **Read the message:** the kubelet could not find ConfigMap `tracker-config-v2` in the `logistics` namespace.
3. **Confirm:** `kubectl get configmap -n logistics` listed only `tracker-config`. The new ConfigMap had been added to the staging Kustomize overlay but not to production.
4. **Fix through Git:** the ConfigMap was added to the production overlay and synced. Within a minute the kubelet mounted it and the Pods started.
5. **Watch the rollout finish:** `kubectl rollout status deploy/shipment-tracker -n logistics` reported success, and the queue of 40,000 updates drained in about 12 minutes.
6. **Keep the evidence:** the team added the OpenTelemetry Collector events pipeline, so next time the history would still exist after an hour.

The whole diagnosis took four minutes once Saanvi looked at events instead of logs. The team also added one line to their release checklist: if Pods are not Running, read Warning events first.

---

## 7. Common Myths

**✅ Pros**

- Reality: events expire after about an hour by default, so they are not a history.
- Reality: events come from Kubernetes components, while logs come from your container.
- Reality: Normal events are useful too, for building a timeline of a rollout.
- Reality: events are best effort and can be merged, delayed or occasionally dropped.

**❌ Cons**

- Myth: events are stored forever, so you can investigate last week's incident with them.
- Myth: events and container logs are the same thing in different places.
- Myth: only Warning events matter and Normal ones are noise.
- Myth: every single occurrence is guaranteed to be recorded as its own event.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Checking logs for a Pending Pod | No container ran, so there are no logs to read | Read events with describe or kubectl events |
| Using kubectl get events without sorting | The order looks random and the latest event is missed | Sort by .metadata.creationTimestamp or use kubectl events |
| Looking only in the app namespace | Node events in default are missed | Use -A for node level problems |
| Investigating hours later | The events have already expired | Export events to a log backend |
| Alerting on every Warning | Probe blips flood the on call channel | Alert on specific reasons that repeat |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Kubernetes Event? | API object written by components, type, reason, message, involved object |
| Pod stuck in Pending. Where do you look? | Events for FailedScheduling, then requests, taints, affinity |
| How long are events kept? | About one hour by default via --event-ttl, best effort |
| How do you keep events longer? | Export them, for example with the OpenTelemetry Collector, to a log store |
| Events versus logs? | Events come from Kubernetes components; logs come from the container |

#### A weak answer and a strong one

> Events show what is happening in the cluster. I check them with kubectl get events.

> Events are short lived API objects that the scheduler, kubelet and controllers write about other objects, each with a type, a reason and a message. When a Pod is not running I check kubectl events for Warnings first, because FailedScheduling, FailedMount or ErrImagePull explain problems that happen before any logs exist. They expire after about an hour, so we export them with the OpenTelemetry Collector. Last month a FailedMount event showed a ConfigMap missing from our production overlay within minutes.

The strong answer covers who writes events, how to read them, their main limit, and a real case.

---

## 10. Try This Today

On a free local cluster with kind or minikube, this takes about 15 minutes.

- **Missing ConfigMap:** create a Pod that mounts a ConfigMap named `does-not-exist`, then run `kubectl events --for pod/NAME` and read the FailedMount warning.
- **Impossible request:** run a Pod that requests `cpu: 64` and read the FailedScheduling message. Count how many nodes it lists.
- **Bad image:** `kubectl run bad --image=nginx:no-such-tag` and watch Failed, ErrImagePull and BackOff appear.
- **Watch live:** keep `kubectl events -A --types=Warning --watch` open in a second terminal while you do the above.
- **Clean up:** delete the three Pods and run the warning count script on the namespace.

---

## 11. Key Takeaways

- Events are API objects that Kubernetes components write about other objects, with a type, reason and message.
- They explain problems that happen before your app runs, when there are no logs yet.
- Use `kubectl describe` for one object and `kubectl events` for a sorted, filtered view.
- The reason field points you to the next check: scheduling, volumes, images or probes.
- Events expire after about an hour by default, so export them if you need history.
- Next up is **Debugging Pods**, which puts logs, exec, top and events together into one step by step method for any broken Pod.
