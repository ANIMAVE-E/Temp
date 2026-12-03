# Scaling

*Kubernetes › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-scaling

Aarav was a DevOps engineer at an edtech company in Noida that published entrance exam results for coaching students. The result API ran as a Deployment with 6 Pods, which was plenty on a normal day. On result day, about 1.8 lakh students opened the site within 15 minutes of the 10 AM release. Latency went from 200 milliseconds to 9 seconds, and the support team started forwarding angry messages from parents.

Aarav ran `kubectl scale` to 30 replicas. Only 18 Pods started; the other 12 sat in Pending because the nodes were full. Then at 10:40 AM, while the team was adding nodes, a routine CI job ran `kubectl apply` on the same manifest, which still said `replicas: 6`. The Deployment dropped back to 6 Pods in the middle of the peak. The site was slow for 70 minutes in total. That afternoon Aarav sat down to understand scaling properly, and this topic follows that work.

![Map of this topic. A black header node labelled Scaling points to six parts. kubectl scale, change replicas fast. Behind the scenes, from the Deployment to the scheduler. Git and HPA, who owns replicas. Scale down order, which Pods go first. Scaling at work, Aarav's result day. Interview questions, what they really ask.](../images/kubernetes-scaling/1796028638410-911630158.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Scaling Means for a Deployment

> 💡 **In one line**
> 
> Scaling a Deployment means changing its replica count, the number of identical Pods it keeps running, without changing the Pod template, so no new revision and no rolling update is created.

This is called **horizontal scaling**: more copies of the same Pod share the load behind a Service. **Vertical scaling** means giving each Pod more CPU or memory, and that does change the template, so it triggers a normal rollout. In this topic we focus on horizontal scaling, which is what people usually mean by scaling a Deployment.

Because the template does not change, scaling is quick. The current ReplicaSet simply creates or deletes Pods. There is no surge, no old and new version side by side, and nothing to roll back.

> Scaling changes how many. A rollout changes what. Keep those two apart and most confusion goes away.

---

## 2. Scaling by Hand with kubectl

The fastest way is `kubectl scale`. The outputs below are from a managed cluster running Kubernetes 1.33; your names and ages will differ.

```bash
kubectl -n exams scale deployment result-api --replicas=30
kubectl -n exams get deployment result-api
```

*scale sets spec.replicas through the Deployment's scale subresource.*

```plaintext
deployment.apps/result-api scaled
NAME         READY   UP-TO-DATE   AVAILABLE   AGE
result-api   18/30   30           18          47d
```

READY 18/30 means 30 Pods are wanted and 18 are ready. UP-TO-DATE counts Pods on the current template, which is all 30, because scaling never changes the template.

#### Scale only if nobody else changed it

```bash
kubectl -n exams scale deployment result-api --current-replicas=6 --replicas=30
```

*--current-replicas is a safety check. If the count is not 6 right now, nothing changes.*

```plaintext
error: Expected replicas to be 6, was 10
```

This protects you when an autoscaler or a teammate has already moved the count. Use it in any script that changes counts on a shared Deployment.

#### Scale to zero

`--replicas=0` stops every Pod but keeps the Deployment, its history and its Service. Teams use it to switch off staging environments at night and save cloud cost. Scaling back up recreates the Pods from the same template.

---

## 3. What Happens Behind the Scenes

Scaling is a chain of controllers, each doing one small job. Knowing the chain tells you where to look when Pods do not appear.

![Scale up flow in two rows. Top row, left to right: a black node kubectl scale, replicas 6 to 30. Then Deployment, updates the scale. Then a yellow node, current ReplicaSet sees 24 missing. Bottom row, left to right: 24 new Pods, created but not yet placed. Then a yellow node, the scheduler finds nodes with room. Then a black node, ready Pods join the Service.](../images/kubernetes-scaling/1796028639193-467058486.png)

*Every step is a controller noticing a gap between desired and actual state.*

If the scheduler cannot find room, Pods stay Pending. That is what happened to Aarav's 12 extra Pods. The events say exactly why.

```bash
kubectl -n exams get pods -l app=result-api --field-selector=status.phase=Pending
kubectl -n exams describe pod result-api-7c9d8f6b5-x2kqp | tail -3
```

```plaintext
NAME                         READY   STATUS    RESTARTS   AGE
result-api-7c9d8f6b5-x2kqp   0/1     Pending   0          4m
result-api-7c9d8f6b5-zt8rw   0/1     Pending   0          4m
Events:
  Type     Reason            Age   From               Message
  Warning  FailedScheduling  4m    default-scheduler  0/8 nodes are available: 8 Insufficient cpu. preemption: 0/8 nodes are available: 8 No preemption victims found for incoming pod.
```

> **Note**
> 
> Pod scaling and node scaling are separate. kubectl scale only asks for more Pods. If the nodes are full, a node autoscaler such as Cluster Autoscaler or Karpenter, or a person, has to add nodes, and that usually takes a few minutes.

---

## 4. Which Pods Go First When You Scale Down

When the count drops, the ReplicaSet does not pick Pods at random. It prefers to delete the Pods that hurt least, roughly in this order:

1. Pods that are not yet scheduled to any node.
2. Pods that are Pending before Pods that are Running.
3. Pods that are not ready before Pods that are ready.
4. Pods with a lower `controller.kubernetes.io/pod-deletion-cost` annotation value.
5. Pods that became ready more recently, and Pods with more restarts.
6. Newer Pods before older Pods.

The deletion cost annotation is a best effort hint. If one Pod is holding a long running export job, you can raise its cost so the ReplicaSet removes others first.

```bash
kubectl -n exams annotate pod result-api-7c9d8f6b5-m4tq9 controller.kubernetes.io/pod-deletion-cost=100 --overwrite
```

Pods removed by a scale down get a normal graceful shutdown: SIGTERM, then up to `terminationGracePeriodSeconds`, 30 seconds by default, to finish work. A PodDisruptionBudget does not stop a scale down, because it only guards evictions, such as during node drains.

---

## 5. Ways to Change the Replica Count

| Method | How | Best for | Watch out |
|---|---|---|---|
| kubectl scale | Imperative command | Incidents and quick tests | The next apply from Git can undo it |
| Edit replicas in Git | Change YAML, apply through CI or GitOps | Planned, steady capacity | Slower, needs a commit and review |
| HorizontalPodAutoscaler | Controller sets replicas from metrics | Traffic that moves during the day | Needs CPU requests and metrics server |
| Scale to zero | kubectl scale --replicas=0 | Staging at night, saving cost | Cold start when scaling back up |
| Vertical scaling | Change requests and limits in the template | One Pod needs more memory | Creates a revision and a rollout |

---

## 6. Git, apply and the HPA: Who Owns replicas?

Aarav's second problem was not technical. Two owners were writing the same field. The manual scale set 30, and the manifest in Git said 6. Whichever wrote last won. The same fight happens with an autoscaler: if the HPA sets 25 and CI applies a manifest with `replicas: 6`, the count drops until the HPA reacts again.

![Decision on who owns the replica count. A black question node, who should own replicas, branches three ways. Load is flat, so keep replicas in Git. Known event, so pre scale and then restore, shown in yellow. Load moves daily, so the HPA owns replicas, shown in yellow. That last branch leads to a white node: remove replicas from Git so apply cannot reset it.](../images/kubernetes-scaling/1796028640173-783083002.png)

*Pick one owner for the replica count and remove the others.*

If an HPA manages the Deployment, leave `spec.replicas` out of the manifest. The Kubernetes docs describe a one time migration so that removing the field from an already applied object does not reset it to 1, so read that before you change a live Deployment. Here is the HPA Aarav's team now runs.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: result-api
  namespace: exams
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: result-api
  minReplicas: 10
  maxReplicas: 40
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 65
```

*hpa.yaml: between 10 and 40 Pods, aiming for 65% average CPU use against the Pod CPU requests.*

```bash
kubectl apply -f hpa.yaml
kubectl -n exams get hpa result-api
```

*The same HPA can be created with kubectl autoscale deployment result-api --min=10 --max=40 --cpu=65%. Older kubectl versions used --cpu-percent=65.*

```plaintext
horizontalpodautoscaler.autoscaling/result-api created
NAME         REFERENCE               TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
result-api   Deployment/result-api   cpu: 41%/65%   10        40        12         2d
```

An HPA reacts in tens of seconds to a few minutes, and new nodes can take longer. For a spike that arrives in one minute, like a result release, reacting after it starts is too late. That is why known events still need pre scaling.

---

## 7. Aarav's Result Day, Replayed Properly

Two months later the next result was due at 10 AM on a Thursday. This time Aarav's team planned it.

1. **Check capacity the day before:** 30 result Pods at 500m CPU need 15 cores, so the node group is raised to 12 nodes at 8 AM.
2. **Pre scale at 9:15 AM:** the script below raises the HPA minimum to 30 for the three exam services, so the HPA itself scales up and will not scale back down during the peak.
3. **Confirm readiness:** `kubectl -n exams get deployment` shows 30/30 for result-api by 9:25 AM.
4. **Freeze CI applies:** the deploy pipeline is paused from 9 AM to 1 PM, so no manifest can reset the count.
5. **Watch the peak:** p95 latency stays under 350 milliseconds through 2.1 lakh visits.
6. **Scale back at 1 PM:** the HPA minimum goes back to 10, the HPA scales down on its own, and the node group returns to 8 nodes.

```bash
#!/usr/bin/env bash
set -euo pipefail

NS="exams"
FLOOR="${1:?usage: prescale.sh <min-replicas>}"

for app in result-api scorecard-api pdf-export; do
  echo "$app: raising the HPA minimum to $FLOOR"
  kubectl -n "$NS" patch hpa "$app" --type=merge -p "{\"spec\":{\"minReplicas\":$FLOOR}}"
done

for app in result-api scorecard-api pdf-export; do
  kubectl -n "$NS" wait deployment "$app" --for=jsonpath='{.status.availableReplicas}'="$FLOOR" --timeout=600s
done
```

*prescale.sh: raise the floor on three HPAs, then wait until each Deployment has that many available Pods.*

```plaintext
result-api: raising the HPA minimum to 30
horizontalpodautoscaler.autoscaling/result-api patched
scorecard-api: raising the HPA minimum to 30
horizontalpodautoscaler.autoscaling/scorecard-api patched
pdf-export: raising the HPA minimum to 30
horizontalpodautoscaler.autoscaling/pdf-export patched
deployment.apps/result-api condition met
deployment.apps/scorecard-api condition met
deployment.apps/pdf-export condition met
```

> 💡 **What changed**
> 
> The command was the same kubectl scale. What changed was everything around it: node capacity ready before the Pods, one clear owner of the replica count, no CI job fighting the manual change, and scaling done before the spike instead of during it.

---

## 8. Common Myths

**✅ Pros**

- Reality: scaling changes only the count, so it creates no revision and no rolling update.
- Reality: Pods need room on nodes; full nodes leave new Pods Pending.
- Reality: an HPA reacts after load rises, so sudden known spikes still need pre scaling.
- Reality: more replicas help only if the bottleneck is the app, not the database behind it.

**❌ Cons**

- Myth: kubectl scale triggers a rollout like changing the image.
- Myth: asking for 30 replicas guarantees 30 running Pods.
- Myth: once an HPA is set up, traffic spikes take care of themselves.
- Myth: more Pods always make a slow service faster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Manual scale while Git still says 6 | The next apply quietly resets the count | Update Git too, or pause CI during the event |
| Keeping replicas in the manifest with an HPA | Every deploy fights the autoscaler | Remove spec.replicas when an HPA owns it |
| No CPU requests on the Pods | The HPA cannot compute utilization | Set requests on every container |
| Scaling Pods but not nodes | New Pods stay Pending for minutes | Check node room or run a node autoscaler |
| Scaling during the spike | Pods start after users already left | Pre scale before known events |

---

## 10. Interview Questions on This Topic

Scaling questions often start simple and then move into autoscaling and capacity.

| Question | What a strong answer includes |
|---|---|
| How do you scale a Deployment? | kubectl scale or replicas in Git; no new revision is created |
| Why are new Pods Pending after a scale up? | Not enough node CPU or memory; FailedScheduling events; node autoscaling |
| Which Pods are removed on scale down? | Unscheduled, pending and not ready first, deletion cost, newer Pods |
| How do HPA and kubectl apply conflict? | Both write spec.replicas; remove it from the manifest when an HPA owns it |
| Horizontal vs vertical scaling? | More Pods vs bigger Pods; vertical changes the template and rolls out |

#### A weak answer and a strong one

> I use kubectl scale to increase the replicas when traffic goes up.

> kubectl scale changes spec.replicas, and the current ReplicaSet creates or deletes Pods, with no new revision. Pods can still go Pending if nodes are full, so I check FailedScheduling events and node capacity. For daily traffic an HPA owns replicas and I remove the field from Git. For known spikes like a result release, I pre scale nodes and Pods before the event.

The strong answer explains the mechanism, mentions node capacity and shows a clear rule for who owns the replica count. Interviewers look for exactly that last part.

---

## 11. Try This Today

Try scaling on a free local cluster in about 20 minutes.

- **Create a cluster:** run `kind create cluster` or `minikube start`.
- **Deploy:** `kubectl create deployment web --image=nginx:1.27 --replicas=2`, then `kubectl set resources deployment web --requests=cpu=200m`.
- **Scale up:** `kubectl scale deployment web --replicas=40` and find the Pending Pods and their FailedScheduling events.
- **Precondition:** run `kubectl scale deployment web --current-replicas=2 --replicas=5` and read the error, since the count is now 40.
- **Check history:** run `kubectl rollout history deployment/web` and notice that scaling added no revision, while set resources did.

---

## 12. Key Takeaways

- Scaling changes only spec.replicas, so it creates no revision and no rolling update.
- The current ReplicaSet creates or deletes Pods, and the scheduler must find room for new ones.
- Scale down prefers unscheduled, pending and not ready Pods, then honours pod deletion cost.
- Give the replica count one owner: Git, a person during an event, or an HPA, never two at once.
- Pre scale nodes and Pods before known spikes, because autoscalers react after the load arrives.
- Next up is **Deployment Strategy**, which compares RollingUpdate, Recreate, blue green and canary releases and when to use each.
