# oc scale

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-scale

Esha was a platform engineer at an event ticketing company in Mumbai. The `ticket-api` service ran on OpenShift 4.16 with 4 pods on a normal day. One Monday the company announced that tickets for a big stadium concert would go on sale at 12 noon, and marketing expected about 9 times the usual traffic in the first minute. At 11:50 AM Esha ran `oc scale deployment/ticket-api --replicas=16`, watched 12 new pods start, and went for chai.

By 11:52 the Deployment was back at 4 pods. A HorizontalPodAutoscaler had seen low CPU and scaled it down. At noon traffic hit, the autoscaler started adding pods again, and then it stopped at 10. The project's ResourceQuota had no room for more. For 12 minutes around 40,000 fans saw a spinning wheel or an error page. The next sale went perfectly, because by then Esha understood what `oc scale` really does and, more importantly, what can quietly undo it.

![Map of this topic. A black header node reads oc scale and points to six parts. What oc scale does, it sets spec.replicas. Flags that matter, replicas and current replicas. What can block pods, quota and node capacity. Who else sets replicas, the HPA and GitOps. Esha's noon ticket sale, 9x traffic in one minute. Interview questions, what they really ask.](../images/openshift-oc-scale/1796027347584-312858812.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc scale Does

> 💡 **In one line**
> 
> `oc scale` sets the desired number of replicas on a scalable resource such as a Deployment or StatefulSet, and the controllers then create or delete pods until the actual count matches that number.

Scaling changes only one field, `spec.replicas`. It does not touch the pod template, so it does not start a rollout and does not create a new revision. The ReplicaSet controller notices the new number and adds or removes pods, usually within seconds.

It works on anything that has a scale subresource: Deployments, StatefulSets, ReplicaSets, ReplicationControllers and the legacy DeploymentConfig. On OpenShift it also works on **MachineSets**, which is how you add or remove worker nodes by hand. DaemonSets cannot be scaled, because they run one pod per matching node by design.

> oc scale changes what you ask for. Whether you get it depends on autoscalers, quota and free capacity.

---

## 2. The Basic Commands

The outputs in this lesson are from an OpenShift 4.16 cluster; your names and ages will differ.

```bash
oc get deployment ticket-api -n events-prod
oc scale deployment/ticket-api --replicas=8 -n events-prod
oc get deployment ticket-api -n events-prod
```

*Check the current count, scale to 8, then check again.*

```plaintext
NAME         READY   UP-TO-DATE   AVAILABLE   AGE
ticket-api   4/4     4            4           41d
deployment.apps/ticket-api scaled
NAME         READY   UP-TO-DATE   AVAILABLE   AGE
ticket-api   6/8     8            6           41d
```

`READY 6/8` means 8 pods are wanted and 6 have passed their readiness probe so far. Give it a few seconds and it reaches 8/8.

#### Scale several things at once

```bash
oc scale deployment/ticket-api deployment/seat-map --replicas=6 -n events-prod
oc scale deployment -l tier=batch --replicas=0 -n events-prod
```

*Name several resources, or pick them with a label selector.*

```plaintext
deployment.apps/ticket-api scaled
deployment.apps/seat-map scaled
deployment.apps/report-builder scaled
deployment.apps/invoice-mailer scaled
```

Scaling to zero is a normal way to stop an app without deleting it. The Deployment, Service, Route and config all stay, and scaling back up brings it straight back.

---

## 3. Safer Scaling With --current-replicas

Two engineers scaling the same app during an incident can step on each other. `--current-replicas` is a precondition: the scale only happens if the count is what you expect.

```bash
oc scale deployment/ticket-api --current-replicas=4 --replicas=16 -n events-prod
```

*Only scale to 16 if it is still at 4 right now.*

```plaintext
error: Expected replicas to be 4, was 6
```

Here someone, or something, had already changed it to 6. The command refused to act, which is exactly what you want in a busy war room. Check who changed it before you try again.

| Flag | What it does | When to use it |
|---|---|---|
| --replicas | The desired count, required | Every scale |
| --current-replicas | Fail unless the count matches | Incidents and scripts |
| -l or --selector | Scale all matching resources | Groups like tier=batch |
| --all | Every resource of that type in the project | Scaling a whole test project to zero |
| -n | Project to work in | Always, to avoid the wrong project |

---

## 4. What Can Stop New Pods From Running

Raising `spec.replicas` is only a request. Two checks decide whether the pods actually run.

![What happens after oc scale, from top to bottom. A black node, oc scale with replicas 16, updates spec.replicas. The ReplicaSet controller asks for 12 more pods, in yellow. ResourceQuota admission refuses any pod that would go over quota. The scheduler leaves a pod Pending if no node fits it. The black final node: pods Running and ready, and the Service sends traffic.](../images/openshift-oc-scale/1796027348521-370134237.png)

*Every new pod must pass the project quota and find space on a node.*

#### ResourceQuota refuses the pod

If the project quota is used up, the pod is never created. You will not see it in `oc get pods` at all. The reason is in the events.

```bash
oc get events -n events-prod --field-selector reason=FailedCreate
oc describe quota compute-quota -n events-prod
```

```plaintext
LAST SEEN   TYPE      REASON         OBJECT                             MESSAGE
14s         Warning   FailedCreate   replicaset/ticket-api-6c8d9f7b5c   Error creating: pods "ticket-api-6c8d9f7b5c-r4k8n" is forbidden: exceeded quota: compute-quota, requested: requests.cpu=500m, used: requests.cpu=5, limited: requests.cpu=5
Name:            compute-quota
Namespace:       events-prod
Resource         Used  Hard
--------         ----  ----
limits.memory    10Gi  48Gi
pods             10    30
requests.cpu     5     5
requests.memory  5Gi   24Gi
```

#### The scheduler cannot place the pod

If the quota allows the pod but no worker node has enough free CPU or memory, the pod is created and stays `Pending`.

```plaintext
Warning  FailedScheduling  default-scheduler  0/6 nodes are available: 3 Insufficient cpu, 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }.
```

On OpenShift you add worker nodes by scaling a MachineSet, or let the cluster autoscaler do it through a MachineAutoscaler. A new node usually takes several minutes to boot and join, so do this well before the rush, not at noon.

```bash
oc get machinesets -n openshift-machine-api
oc scale machineset prod-7xk2m-worker-ap-south-1a --replicas=3 -n openshift-machine-api
```

```plaintext
NAME                           DESIRED   CURRENT   READY   AVAILABLE   AGE
prod-7xk2m-worker-ap-south-1a  2         2         2       2           210d
prod-7xk2m-worker-ap-south-1b  2         2         2       2           210d
prod-7xk2m-worker-ap-south-1c  2         2         2       2           210d
machineset.machine.openshift.io/prod-7xk2m-worker-ap-south-1a scaled
```

---

## 5. Who Else Sets the Replica Count

This is the part that caught Esha. `spec.replicas` is one field, and more than one actor may be writing to it.

- **HorizontalPodAutoscaler:** recalculates the count about every 15 seconds from metrics and writes it back. Any manual scale is overwritten on its next decision, within the bounds of `minReplicas` and `maxReplicas`.
- **GitOps:** Argo CD or OpenShift GitOps compares the live object with Git. If Git says `replicas: 4`, a sync puts it back to 4.
- **You:** with `oc scale`, `oc edit` or `oc patch`.

![Decision tree. A black node asks who owns the replica count. Three white branches: an HPA targets it, which leads to patch the HPA and raise minReplicas. Argo CD syncs it from Git, which leads to change replicas in Git, then let it sync. Nothing else manages it, which leads to oc scale is the right tool. The three answers are yellow.](../images/openshift-oc-scale/1796027349435-180625811.png)

*Change the replica count at the place that owns it.*

```bash
oc get hpa -n events-prod
oc patch hpa/ticket-api -n events-prod --type=merge -p '{"spec":{"minReplicas":16}}'
```

*With an HPA in charge, raise its floor instead of scaling the Deployment.*

```plaintext
NAME         REFERENCE               TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
ticket-api   Deployment/ticket-api   cpu: 12%/70%   4         24        4          41d
horizontalpodautoscaler.autoscaling/ticket-api patched
```

> 💡 **Leave replicas out of Git**
> 
> When an HPA manages a Deployment, remove `spec.replicas` from the manifest in Git. Otherwise every Argo CD sync and every HPA decision fight over the same field, and pods start and stop for no reason.

---

## 6. Scaling Down and StatefulSets

When a Deployment scales down, the ReplicaSet picks which pods to delete. It prefers pods that are still Pending or not ready, then pods with a lower `controller.kubernetes.io/pod-deletion-cost` annotation, then those that restarted more, and then newer pods. Ready, older pods tend to survive.

StatefulSets are stricter. Scaling up adds pods in order, `redis-3` then `redis-4`. Scaling down removes the highest number first. Their PersistentVolumeClaims are kept by default, so the data is still there if you scale up again.

```bash
oc scale statefulset/redis --replicas=3 -n events-prod
oc get pods -l app=redis -n events-prod
```

*Scale a five pod StatefulSet down to three. redis-4 goes first, then redis-3.*

```plaintext
statefulset.apps/redis scaled
NAME      READY   STATUS        RESTARTS   AGE
redis-0   1/1     Running       0          12d
redis-1   1/1     Running       0          12d
redis-2   1/1     Running       0          12d
redis-3   1/1     Running       0          3d
redis-4   1/1     Terminating   0          3d
```

> **Note**
> 
> A PodDisruptionBudget does not stop `oc scale`. PDBs only guard evictions, such as node drains. Scaling to zero deletes pods directly, whatever the PDB says.

---

## 7. Esha's Next Ticket Sale

Two weeks later another big sale was announced. Here is the HPA and quota Esha set up for the project.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: ticket-api
  namespace: events-prod
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: ticket-api
  minReplicas: 4
  maxReplicas: 24
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: compute-quota
  namespace: events-prod
spec:
  hard:
    requests.cpu: "12"
    requests.memory: 24Gi
    limits.memory: 48Gi
    pods: "30"
```

*HPA with room to grow, and a quota that can hold 24 pods at 500m CPU requests each.*

1. **A day before:** scale each worker MachineSet up by one node so capacity is ready.
2. **Check quota:** 24 pods at 500m CPU each need 12 cores of requests, so raise `requests.cpu` from 5 to 12.
3. **At 11:30 AM:** raise the HPA's `minReplicas` to 16 instead of scaling the Deployment.
4. **Confirm:** `oc rollout status` and `oc get deployment` show 16/16 ready.
5. **During the sale:** the HPA can still climb to 24 if CPU passes 70 percent.
6. **After the rush:** set `minReplicas` back to 4 and scale the extra nodes down.

```bash
#!/usr/bin/env bash
set -euo pipefail

NS=events-prod
APP=ticket-api
TARGET="${1:-16}"

current=$(oc get "deployment/$APP" -n "$NS" -o jsonpath='{.spec.replicas}')
echo "current replicas: $current, target: $TARGET"

oc describe quota compute-quota -n "$NS"

oc patch "hpa/$APP" -n "$NS" --type=merge -p "{\"spec\":{\"minReplicas\":$TARGET}}"
oc scale "deployment/$APP" -n "$NS" --current-replicas="$current" --replicas="$TARGET"
oc rollout status "deployment/$APP" -n "$NS" --timeout=5m

oc get "deployment/$APP" -n "$NS"
```

*pre-sale.sh: run as `./pre-sale.sh 16` half an hour before the sale.*

```plaintext
current replicas: 4, target: 16
Name:            compute-quota
Namespace:       events-prod
Resource         Used  Hard
--------         ----  ----
limits.memory    4Gi   48Gi
pods             4     30
requests.cpu     2     12
requests.memory  2Gi   24Gi
horizontalpodautoscaler.autoscaling/ticket-api patched
deployment.apps/ticket-api scaled
Waiting for deployment "ticket-api" rollout to finish: 4 of 16 updated replicas are available...
deployment "ticket-api" successfully rolled out
NAME         READY   UP-TO-DATE   AVAILABLE   AGE
ticket-api   16/16   16           16          55d
```

At noon traffic jumped to 9 times normal, the HPA moved from 16 to 21 pods within three minutes, and checkout errors stayed under 0.1 percent. The whole sale sold out in 26 minutes with no spinning wheels.

---

## 8. Myths and Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: an HPA overwrites a manual scale within seconds; change the HPA instead.
- Reality: scaling changes only replicas, so there is no new revision and no rollout.
- Reality: quota and node capacity can leave the count short of what you asked.
- Reality: PodDisruptionBudgets do not block scaling down.

**❌ Cons**

- Myth: oc scale always wins once you run it.
- Myth: scaling a Deployment restarts all of its pods.
- Myth: if oc scale says scaled, the pods are running.
- Myth: a PDB protects pods from oc scale --replicas=0.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scaling a Deployment that has an HPA | The HPA puts the old count back | Raise minReplicas on the HPA |
| Keeping replicas in Git with an HPA | Sync and HPA fight, pods churn | Remove spec.replicas from the manifest |
| Not checking quota before a big scale | Pods are silently refused | oc describe quota first |
| Adding nodes at the moment of the rush | Nodes join minutes too late | Scale MachineSets well ahead |
| Forgetting -n | You scale the same name in the wrong project | Always pass -n in production |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Does oc scale cause a rollout? | No, it changes spec.replicas only, not the template |
| You scaled up but the count dropped back. Why? | HPA or GitOps owns the field; patch the HPA or Git |
| Scaled to 20 but only 10 pods exist. Where do you look? | FailedCreate events, quota, Pending pods and scheduler events |
| How do you add worker nodes on OpenShift? | Scale a MachineSet or use MachineAutoscaler with the cluster autoscaler |
| Which pods go first when scaling down? | Pending or not ready first; StatefulSets remove the highest ordinal |

#### A weak answer and a strong one

> To handle more traffic I run oc scale and increase the replicas.

> oc scale only sets spec.replicas, so first I check who owns that field. If an HPA targets the Deployment I raise minReplicas, and if Argo CD manages it I change Git. Before a big scale I check the ResourceQuota and node capacity, and on OpenShift I scale a worker MachineSet ahead of time. For a ticket sale we raised the HPA floor to 16 half an hour early and had zero errors at peak.

The strong answer shows the candidate knows the hidden owners of the replica count and the two things that block pods.

---

## 10. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. About 15 minutes.

- **Create:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24:latest --replicas=2`.
- **Scale:** `oc scale deployment/web --replicas=4`, then watch `oc get deployment web` go from 2/4 to 4/4.
- **Use a precondition:** run `oc scale deployment/web --current-replicas=2 --replicas=5` and read the error.
- **Fight an HPA:** create a CPU based HPA for the Deployment with `minReplicas: 2`, scale to 6 by hand, and watch it drop back within a minute.
- **Clean up:** `oc delete hpa web` and `oc delete deployment web`.

---

## 11. Key Takeaways

- `oc scale` sets `spec.replicas`; it does not create a revision or a rollout.
- Use `--current-replicas` in incidents and scripts so you never overwrite someone else's change.
- If an HPA or GitOps owns the count, change it there, not with `oc scale`.
- ResourceQuota and node capacity decide whether new pods actually run; check both before a big scale.
- On OpenShift, scale a MachineSet to add worker nodes, and do it before the traffic arrives.
- Next up is **oc label**, which shows how to add, change and remove labels and use selectors to act on many objects at once.
