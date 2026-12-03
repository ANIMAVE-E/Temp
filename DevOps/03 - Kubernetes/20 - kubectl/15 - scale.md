# scale

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-scale

Vanya was the only DevOps engineer at an edtech company in Noida that publishes board exam results for coaching students. On results day the traffic pattern is brutal. At 11:59 AM about 2,000 students are on the site. At 12:05 PM there are 40,000, all refreshing the same page. Last year the `results-api` Deployment had three pods, all three hit 95% CPU, and page loads crawled to nine seconds.

Vanya's fix that day was to change `replicas: 3` to `replicas: 12` in Git and wait for the pipeline. The pipeline took 14 minutes, because it also ran the full test suite. When the new pods finally came, four of them sat in Pending because the nodes were full. Then, at 3 PM, Argo CD synced an older commit from another branch merge and quietly put the count back to three. Parents kept calling the helpline all afternoon. This lesson is everything Vanya learned about `kubectl scale` after that day.

![Map of this topic. A black header node, kubectl scale, points to six parts. What scale does, change the replica count. Pending pods, when nodes run out. Under the hood, controllers and scheduler. Who owns replicas, you, the HPA or Git. Everyday commands, labels, all and preconditions. And interview questions, what they really ask.](../images/kubernetes-scale/1796029528146-22578783.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl scale Actually Does

> 💡 **In one line**
> 
> `kubectl scale` sets a new desired number of replicas on a Deployment, ReplicaSet, StatefulSet or ReplicationController (or any custom resource that has a scale subresource), and the matching controller then adds or removes pods until reality matches.

Scaling here means **horizontal** scaling: more or fewer copies of the same pod. It does not give a pod more CPU or memory. That is vertical scaling, and it is done by changing resource requests and limits, not with this command.

The command is imperative. It changes the live object in the cluster right now and does not touch your YAML in Git. That makes it perfect for emergencies, testing and night time shutdowns of non production environments, and risky as the only way you manage capacity.

> kubectl scale changes how many pods you want. Whether you actually get them depends on nodes, quotas and who else is writing that number.

---

## 2. How Scaling Works Under the Hood

The command itself is tiny. It writes one number through the `/scale` subresource of the object. Everything else is done by controllers.

![Flow from top to bottom. A black node, kubectl scale with replicas 12, starts it. The API server updates spec.replicas. The ReplicaSet controller, highlighted in yellow, creates 9 new pods to go from 3 to 12. The scheduler finds nodes with free CPU for each pod. The kubelet on each node starts the containers.](../images/kubernetes-scale/1796029528988-280679925.png)

*kubectl only changes the desired number. Controllers, the scheduler and kubelets do the real work.*

- **Deployment:** the Deployment controller passes the new count to its current ReplicaSet. Scaling does not create a new revision, because the pod template has not changed.
- **StatefulSet:** pods are added in order, `web-3` after `web-2` is ready, and removed from the highest ordinal down. Their PersistentVolumeClaims are kept by default when scaling down.
- **Scale down:** the controller picks pods to delete, preferring ones that are not ready or are newer, and each pod gets its normal graceful termination period.

---

## 3. Your First scale Commands

The outputs below are from an Amazon EKS cluster running Kubernetes 1.34 with four worker nodes; your names and numbers will differ.

#### See where you are

```bash
kubectl -n results get deployment results-api
```

```plaintext
NAME          READY   UP-TO-DATE   AVAILABLE   AGE
results-api   3/3     3            3           41d
```

#### Scale up

```bash
kubectl -n results scale deployment/results-api --replicas=12
kubectl -n results get deployment results-api
```

*The first command only sets the number. The second shows how far the cluster has got.*

```plaintext
deployment.apps/results-api scaled
NAME          READY   UP-TO-DATE   AVAILABLE   AGE
results-api   8/12    12           8           41d
```

READY `8/12` means 12 pods are wanted and 8 are ready. The other four are either still starting or cannot be placed. The next section shows how to tell which.

#### Scale to zero

```bash
kubectl -n results scale deployment/results-api --replicas=0
```

*All pods are removed, but the Deployment, its Service and its history stay. Scaling back up brings the app back with the same template.*

---

## 4. Scaling Many Resources and Safe Preconditions

#### Scale by label or everything at once

```bash
kubectl -n staging scale deployment -l team=reports --replicas=0
kubectl -n staging scale deployment --all --replicas=1
```

*The first scales only Deployments labelled team=reports. The second scales every Deployment in the namespace.*

```plaintext
deployment.apps/report-builder scaled
deployment.apps/report-worker scaled
deployment.apps/report-ui scaled
```

Vanya now runs the first command from a scheduled job every night at 10 PM, and the matching scale up at 8 AM. With fewer nodes needed overnight, the staging bill dropped by about ₹38,000 a month.

#### Only scale if nobody else changed it

```bash
kubectl -n results scale deployment/results-api --current-replicas=3 --replicas=6
```

*`--current-replicas` is a precondition. The change happens only if the count is still 3.*

```plaintext
error: Expected replicas to be 3, was 12
```

This protects you during an incident when two engineers are scaling the same thing from two laptops. The second person gets an error instead of silently undoing the first person's change.

| Flag | What it does |
|---|---|
| `--replicas` | The new desired count, required |
| `-l` or `--selector` | Scale every matching resource of that type |
| `--all` | Scale every resource of that type in the namespace |
| `--current-replicas` | Only scale if the current count matches |
| `--resource-version` | Only scale if the object has not changed since that version |
| `--timeout` | How long to wait before giving up on the scale operation |

---

## 5. When New Pods Stay Pending

Scaling asks for pods. The scheduler still needs room for each pod's CPU and memory **requests**. When there is none, pods wait in Pending.

```bash
kubectl -n results get pods -l app=results-api --field-selector=status.phase=Pending
kubectl -n results describe pod results-api-6c9f7d8b5d-x2k4q | tail -4
```

```plaintext
NAME                           READY   STATUS    RESTARTS   AGE
results-api-6c9f7d8b5d-x2k4q   0/1     Pending   0          2m
results-api-6c9f7d8b5d-q8w7z   0/1     Pending   0          2m
results-api-6c9f7d8b5d-n5r2m   0/1     Pending   0          2m
results-api-6c9f7d8b5d-p9t6v   0/1     Pending   0          2m
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  2m    default-scheduler  0/4 nodes are available: 4 Insufficient cpu. preemption: 0/4 nodes are available: 4 No preemption victims found for incoming pod.
```

The fix is more node capacity. On EKS that usually means Cluster Autoscaler or Karpenter, which add nodes when they see unschedulable pods, typically within a few minutes. A ResourceQuota on the namespace can also block new pods, and then the error shows on the ReplicaSet's events instead of on the pods. Check it with `kubectl describe replicaset` and look for FailedCreate events that mention the quota by name.

---

## 6. Who Owns the Replica Count

This is the part that hurt Vanya most. Several things can write `spec.replicas`, and none of them knows about the others.

![Three writers in a row: kubectl scale, a manual one time change. The HorizontalPodAutoscaler, highlighted in yellow, which checks every 15 seconds. Git and Argo CD, with replicas in the manifest. All three point down to one black node, spec.replicas, where the last writer wins.](../images/kubernetes-scale/1796029529682-211554462.png)

*Pick one owner for the replica count, or they will fight.*

| Situation | What happens after kubectl scale | Better approach |
|---|---|---|
| An HPA targets the Deployment | The HPA sets its own count again within seconds | Change the HPA's minReplicas or maxReplicas |
| Argo CD with self heal on | Drift is reverted on the next sync | Change Git, or leave replicas out of the manifest |
| Pipeline runs kubectl apply with replicas in YAML | The next deploy resets the count | Remove replicas from YAML when an HPA owns it |
| No HPA and no GitOps | The new count stays until someone changes it | Fine for emergencies; record it in Git afterwards |

Capacity for results day now lives in an HPA that is committed to Git, while the Deployment manifest has no `replicas` field at all.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: results-api
  namespace: results
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: results-api
  minReplicas: 4
  maxReplicas: 24
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

*The HPA keeps average CPU near 70% of requests, between 4 and 24 pods.*

---

## 7. Vanya's Results Day, Replayed Properly

This year the results went live at 12 PM on a Tuesday. Here is the plan Vanya followed.

1. **One owner:** remove `replicas` from the Deployment YAML and commit the HPA above.
2. **Room for pods:** Karpenter allowed to add nodes up to a monthly budget, and CPU requests set on every container.
3. **Warm up early:** at 11:30 AM a commit raised the HPA's `minReplicas` from 4 to 12, so pods were ready before the rush.
4. **Watch:** `kubectl -n results get hpa results-api --watch` showed CPU near target as traffic hit 40,000 users.
5. **Emergency lever ready:** if the HPA ever got stuck, `kubectl scale` with `--current-replicas`, followed by a Git commit.
6. **Cool down:** at 6 PM `minReplicas` went back to 4 and the HPA scaled down on its own.

```plaintext
NAME          REFERENCE                TARGETS       MINPODS   MAXPODS   REPLICAS   AGE
results-api   Deployment/results-api   cpu: 64%/70%   12        24        17         9d
```

> 💡 **What changed**
> 
> The traffic was the same 40,000 students. But the replica count had one owner, nodes could grow, and pods were warm before noon. Pages loaded in under a second all afternoon, and nothing reverted the count behind Vanya's back.

---

## 8. Common Myths

**✅ Pros**

- Reality: scale only sets a desired count; pods still need node capacity and quota.
- Reality: an HPA or GitOps tool will overwrite a manual scale.
- Reality: scaling a Deployment does not create a new revision or restart existing pods.
- Reality: scale to zero keeps the Deployment, Service and history in place.

**❌ Cons**

- Myth: kubectl scale guarantees the new pods start immediately.
- Myth: a manual scale stays until you change it again, whatever else runs.
- Myth: scaling triggers a rolling update of every pod.
- Myth: scaling to zero deletes the application.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scaling by hand while an HPA is active | The HPA undoes it within seconds | Change the HPA's min or max |
| Keeping replicas in YAML next to an HPA | Every deploy resets the count | Drop replicas from the manifest |
| No CPU requests on containers | Scheduler overpacks nodes and the HPA cannot compute utilisation | Set requests on every container |
| Scaling without checking READY | You assume capacity that is stuck in Pending | Check `get deployment` and pod events |
| Using `--all` in the wrong namespace | Production goes to zero replicas | Always pass `-n` and check your context |

---

## 10. Interview Questions on This Topic

Scaling questions usually start simple and turn into an autoscaling discussion.

| Question | What a strong answer includes |
|---|---|
| What does kubectl scale do? | Sets spec.replicas through the scale subresource; controllers do the rest |
| Horizontal vs vertical scaling? | More pods versus more CPU and memory per pod |
| Scaled to 12 but only 8 run. Why? | Pending pods from insufficient CPU or memory, quotas, or node selectors |
| Manual scale keeps reverting. Why? | HPA or GitOps owns spec.replicas |
| How does a StatefulSet scale down? | Highest ordinal first, PVCs retained by default |

#### A weak answer and a strong one

> kubectl scale increases the number of pods so the app can handle more load.

> kubectl scale sets the desired replica count, and the ReplicaSet controller and scheduler create the pods, so I always check READY and pending pod events. If an HPA or Argo CD owns replicas, a manual scale gets reverted, so I change the HPA's min and max in Git instead. On results day we pre warmed by raising minReplicas half an hour early.

The strong answer shows the mechanism, knows what can undo a manual change, and ends with a real capacity decision.

---

## 11. Try This Today

About 20 minutes on a free kind or minikube cluster.

- **Create:** `kubectl create deployment web --image=nginx:1.27 --replicas=2`.
- **Scale:** `kubectl scale deployment/web --replicas=5` and watch `kubectl get pods -w`.
- **Precondition:** run `kubectl scale deployment/web --current-replicas=2 --replicas=3` and read the error.
- **Run out of room:** `kubectl set resources deployment/web --requests=cpu=2`, scale to 10, and read the FailedScheduling events.
- **Fight an HPA:** on minikube with metrics-server enabled, run `kubectl autoscale deployment web --min=2 --max=4`, then scale to 8 and watch the HPA pull it back.

---

## 12. Key Takeaways

- kubectl scale sets the desired replica count; controllers, the scheduler and kubelets create or remove the pods.
- READY versus desired, plus FailedScheduling events, tell you whether you really got the capacity.
- Use --current-replicas during incidents and -l or --all for bulk changes, always with -n.
- Give spec.replicas one owner: you, an HPA or Git; otherwise the last writer wins.
- Scaling non production to zero at night is one of the easiest cloud savings.
- Next up is **drain**, which shows how to safely move every pod off a node before maintenance or an upgrade.
