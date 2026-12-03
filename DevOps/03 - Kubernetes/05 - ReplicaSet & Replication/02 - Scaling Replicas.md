# Scaling Replicas

*Kubernetes › ReplicaSet & Replication*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-scaling-replicas

Esha was the only platform engineer on call at a ticket booking startup in Pune on the evening of a big cricket final sale. Tickets were going live at 7 PM. The `booking-api` service ran 4 Pods on a 3 node Kubernetes cluster, and each Pod comfortably handled about 300 requests per second. The marketing team expected close to 3,000 requests per second in the first ten minutes. Esha did the maths at 6:40 PM and decided 12 Pods would be safe.

An old runbook said to scale the ReplicaSet, so Esha ran `kubectl scale rs` against it. The terminal printed *scaled*. Ten seconds later `kubectl get pods` still showed 4 Pods. Esha then scaled the Deployment to 12, and this time 7 Pods became Ready while 5 sat in *Pending* because the nodes had no CPU left. For 11 minutes the service returned 503 errors and roughly 40,000 checkout attempts failed. Nothing in Kubernetes was broken. Esha simply did not yet know how scaling really works.

![Map of this topic. A black header node, Scaling Replicas, points to six parts. The replicas field, one number that is the desired count. Three ways to scale, scale, patch and apply. What happens inside, the controllers, the scheduler and the kubelet. Scale down order, which Pods go first. The ownership trap, the Deployment always wins. And interview questions, what they really ask.](../images/kubernetes-scaling-replicas/1796028660479-792726072.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Scaling Replicas Means

> 💡 **In one line**
> 
> Scaling replicas means changing the `spec.replicas` number on a Deployment, ReplicaSet or StatefulSet so that its controller creates or deletes Pods until the running count matches the new number.

A replica is one identical copy of your Pod. When you scale, you never start or stop Pods yourself. You only change one number, the **desired count**, and a controller does the rest. If the desired count is higher than what is running, the controller creates new Pods from the Pod template. If it is lower, the controller picks Pods to delete.

This is called **horizontal scaling**: more copies of the same thing, each with the same CPU and memory. The other kind, **vertical scaling**, gives each Pod more CPU or memory. Horizontal scaling is the normal answer for stateless web services like `booking-api`, because traffic spreads across the copies through a Service.

> You do not run more Pods in Kubernetes. You ask for more, and the controller makes it true.

---

## 2. Three Ways to Change the Count

There are three common ways to change the replica count by hand, plus the automatic way you will meet later in this course. They all end up changing the same field.

| Method | Example | Does it survive the next deploy? | Best for |
|---|---|---|---|
| kubectl scale | kubectl scale deployment booking-api --replicas=12 | No, the next kubectl apply resets it | Quick changes during an incident |
| kubectl patch | kubectl patch deployment booking-api -p '{"spec":{"replicas":12}}' | No, same as scale | Scripts that change one field |
| Edit YAML and apply | replicas: 12 in Git, then kubectl apply -f | Yes, Git is the source of truth | Planned, permanent changes |
| HorizontalPodAutoscaler | minReplicas 4, maxReplicas 20, CPU target | Yes, if the manifest leaves replicas out | Traffic that rises and falls |

The first two are *imperative*: you tell the cluster to do something right now. The third is *declarative*: you change the file that describes what you want. During an incident, imperative is faster. After the incident, the number must go into Git, or the next pipeline run will quietly put it back.

```bash
kubectl scale deployment booking-api --replicas=12
kubectl scale deployment booking-api --current-replicas=4 --replicas=12
kubectl scale deployment booking-api --replicas=0
```

*The first line is the everyday form. The second scales only if the count is still 4, which protects you from racing a teammate. The third stops every Pod but keeps the Deployment.*

```plaintext
deployment.apps/booking-api scaled
```

If the current count is not 4 when you use `--current-replicas`, kubectl refuses and prints an error instead of scaling. Scaling to 0 is common for test environments at night, because the Deployment and its history stay in place.

---

## 3. What Happens Inside When You Scale

The `kubectl scale` command talks to the **scale subresource** of the object, the same small API that the HorizontalPodAutoscaler uses. The API server saves the new number, and from there it is a chain of controllers, each watching for changes.

![Scale up flow in two rows. First row: kubectl scale changes replicas from 4 to 12. The API server saves the new spec.replicas to etcd. The Deployment controller, highlighted in yellow, sets its ReplicaSet to 12. Second row: the ReplicaSet controller, highlighted in yellow, creates 8 more Pods. The scheduler picks nodes for them. The kubelet, the final black node, starts the containers until 12 Pods are Ready.](../images/kubernetes-scaling-replicas/1796028661193-50582645.png)

*Scaling only changes a number. Controllers, the scheduler and the kubelet turn that number into running Pods.*

- **API server:** validates the request and writes the new `spec.replicas` to etcd.
- **Deployment controller:** notices the Deployment changed and updates the replicas of its current ReplicaSet. The Pod template did not change, so no rollout happens.
- **ReplicaSet controller:** counts the Pods that match its selector, finds 4, and creates 8 new Pod objects.
- **Scheduler:** places each new Pod on a node that has enough CPU and memory for the Pod's requests.
- **kubelet:** pulls the image if needed, starts the containers and reports readiness back.

> **Note**
> 
> A Pod counts towards the ReplicaSet as soon as the Pod object exists, even if it is still Pending. That is why CURRENT can say 12 while READY says 7.

---

## 4. Hands On: Scale Up and Watch

The outputs below are from a 3 node cluster running Kubernetes 1.31; your names and ages will differ. Start by looking at what exists.

```bash
kubectl get deployment booking-api
kubectl get rs -l app=booking-api
```

```plaintext
NAME          READY   UP-TO-DATE   AVAILABLE   AGE
booking-api   4/4     4            4           41d

NAME                     DESIRED   CURRENT   READY   AGE
booking-api-7c9d5f8b6d   4         4         4       41d
```

Now scale the Deployment and read the events. The `-w` flag on `get` keeps watching and prints a new line each time something changes.

```bash
kubectl scale deployment booking-api --replicas=12
kubectl get deployment booking-api -w
```

```plaintext
deployment.apps/booking-api scaled
NAME          READY   UP-TO-DATE   AVAILABLE   AGE
booking-api   4/12    12           4           41d
booking-api   7/12    12           7           41d
booking-api   12/12   12           12          41d
```

```bash
kubectl describe deployment booking-api | tail -3
```

```plaintext
  Type    Reason             Age   From                   Message
  ----    ------             ----  ----                   -------
  Normal  ScalingReplicaSet  48s   deployment-controller  Scaled up replica set booking-api-7c9d5f8b6d from 4 to 12
```

The ReplicaSet name did not change. A scale reuses the same ReplicaSet; a new one appears only when the Pod template changes.

---

## 5. Scaling Down: Which Pods Go First

When you scale from 12 back to 4, the ReplicaSet controller has to choose 8 Pods to delete. It does not pick at random. It ranks the Pods and removes the ones that matter least first.

1. **Pods that are not scheduled or still Pending** go first, because they are not serving anything.
2. **Pods that are not Ready** go before Ready ones.
3. **Pods with a lower pod deletion cost** go before Pods with a higher one, when you set the annotation.
4. **Pods on crowded nodes**, where more replicas of the same set run, go before Pods on quieter nodes.
5. **Newer Pods and Pods that restarted more** usually go before older, stable ones, which keeps the Pods with warm caches.

You can nudge this order with the `controller.kubernetes.io/pod-deletion-cost` annotation. It takes a whole number, and lower numbers are deleted first. Kubernetes treats it as a hint, not a promise.

```bash
kubectl annotate pod booking-api-7c9d5f8b6d-x2k9p controller.kubernetes.io/pod-deletion-cost=-100
kubectl scale deployment booking-api --replicas=4
```

*Mark one Pod as cheap to remove, then scale down.*

```plaintext
pod/booking-api-7c9d5f8b6d-x2k9p annotated
deployment.apps/booking-api scaled
```

Scale down is also where users can get hurt. Each deleted Pod gets a SIGTERM and, by default, 30 seconds of grace before SIGKILL. If your app does not finish in flight requests on SIGTERM, every scale down drops some requests. A preStop hook and a sensible `terminationGracePeriodSeconds` fix that.

---

## 6. The Ownership Trap

This is exactly what happened to Esha. A ReplicaSet created by a Deployment has an `ownerReferences` entry pointing at that Deployment. The Deployment controller keeps the ReplicaSet at whatever count the Deployment says. If you scale the ReplicaSet directly, the command succeeds, a few Pods may even start, and then the Deployment controller sets the number straight back.

![Decision diagram. A black node says need more Pods, booking-api is at 4. It points to a yellow decision, who owns the ReplicaSet? If a Deployment owns it, scale the Deployment with kubectl scale deploy. If nobody owns it, scale the ReplicaSet with kubectl scale rs. A dotted arrow labelled scale the RS anyway leads to a grey node, the change is undone and the count goes back to 4 in seconds.](../images/kubernetes-scaling-replicas/1796028661935-214745991.png)

*Always scale the top level owner. Anything you change below it gets reconciled back.*

```bash
kubectl get rs booking-api-7c9d5f8b6d -o jsonpath='{.metadata.ownerReferences[0].kind}/{.metadata.ownerReferences[0].name}{"\n"}'
```

```plaintext
Deployment/booking-api
```

Teams with scale scripts should build this check in. This script scales whatever owns the ReplicaSet, or the ReplicaSet itself if it stands alone.

```bash
#!/usr/bin/env bash
set -euo pipefail

rs="$1"
count="$2"
owner=$(kubectl get rs "$rs" -o jsonpath='{range .metadata.ownerReferences[*]}{.kind}/{.name}{end}')

if [ -n "$owner" ]; then
  echo "ReplicaSet $rs is owned by $owner, scaling that instead"
  kubectl scale "$owner" --replicas="$count"
else
  kubectl scale rs "$rs" --replicas="$count"
fi
```

*safe-scale.sh, run as ./safe-scale.sh booking-api-7c9d5f8b6d 12. kubectl accepts Deployment/booking-api as a type and name.*

---

## 7. When New Replicas Stay Pending

Changing a number is free. Running Pods is not. Each `booking-api` Pod requests 500m CPU and 512Mi memory, so 12 Pods need 6 CPU just for this one service. Esha's 3 nodes had 4 vCPU each, and other workloads already used most of it.

```bash
kubectl get pods -l app=booking-api --field-selector=status.phase=Pending
kubectl describe pod booking-api-7c9d5f8b6d-m4zqw | tail -3
```

```plaintext
NAME                           READY   STATUS    RESTARTS   AGE
booking-api-7c9d5f8b6d-m4zqw   0/1     Pending   0          2m4s
booking-api-7c9d5f8b6d-h7tns   0/1     Pending   0          2m4s

  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  2m4s  default-scheduler  0/3 nodes are available: 3 Insufficient cpu. preemption: 0/3 nodes are available: 3 No preemption victims found for incoming pod.
```

There are two common walls. The first is **node capacity**, as above, which you fix by adding nodes or letting a cluster autoscaler add them. The second is a **ResourceQuota** on the namespace. Then the Pods are never even created, and the ReplicaSet shows a *FailedCreate* event that says the quota was exceeded. Check `kubectl describe rs` when DESIRED is higher than CURRENT.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: booking-api
  labels:
    app: booking-api
spec:
  replicas: 12
  selector:
    matchLabels:
      app: booking-api
  template:
    metadata:
      labels:
        app: booking-api
    spec:
      terminationGracePeriodSeconds: 30
      containers:
        - name: api
          image: registry.example.com/booking-api:2.14.0
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
            limits:
              memory: 512Mi
```

*booking-api.yaml with the new count committed to Git. Multiply replicas by requests before you scale to know whether the cluster can hold it.*

---

## 8. Esha's Sale Night, Done Properly

Two weeks later there was another big sale. This time Esha prepared the day before and the whole change took 15 minutes of calm work.

1. **Do the capacity maths:** 12 Pods at 500m CPU is 6 CPU. The cluster had about 2.5 CPU free, so Esha asked the node group to grow from 3 to 5 nodes an hour before the sale.
2. **Scale the right object:** `kubectl scale deployment booking-api --current-replicas=4 --replicas=12`, never the ReplicaSet.
3. **Watch it land:** `kubectl get deployment booking-api -w` until READY showed 12/12.
4. **Commit the number:** `replicas: 12` went into the Git manifest so the 9 PM deploy pipeline would not undo it.
5. **Plan the way back:** after the rush, scale to 4 again and shrink the node group, so nobody pays for idle servers.
6. **Automate next time:** add a HorizontalPodAutoscaler and remove `replicas` from the manifest.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: booking-api
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: booking-api
  minReplicas: 4
  maxReplicas: 20
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 60
```

*booking-api-hpa.yaml. The HPA writes to the same scale subresource you used by hand. It needs metrics-server in the cluster.*

The sale peaked at 3,200 requests per second. Twelve Pods ran at about 65% CPU, no Pod sat in Pending and there was not a single 503.

> 💡 **What changed**
> 
> The command was almost the same. What changed was the order of thinking: check who owns the object, check that the cluster can hold the new Pods, and make sure Git agrees with the cluster before the next deploy.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: scaling only changes spec.replicas; controllers then create or delete Pods.
- Reality: a scale does not roll out anything, because the Pod template is unchanged.
- Reality: Kubernetes ranks Pods and removes Pending, not Ready and newer ones first.
- Reality: more replicas only help if nodes have room for their requests.

**❌ Cons**

- Myth: kubectl scale starts and stops containers directly.
- Myth: scaling a Deployment restarts all of its Pods.
- Myth: Kubernetes deletes random Pods when you scale down.
- Myth: setting replicas to 50 instantly gives you 50 times the capacity.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scaling a ReplicaSet owned by a Deployment | The Deployment sets the count straight back | Scale the Deployment, the top level owner |
| Scaling by hand and not updating Git | The next kubectl apply resets the count | Commit the new replicas value to the manifest |
| Keeping replicas in the manifest with an HPA | Every deploy fights the autoscaler | Remove replicas from the manifest when an HPA owns it |
| Scaling without checking capacity | New Pods sit in Pending | Multiply replicas by requests and compare with free capacity |
| Ignoring graceful shutdown | Scale down drops in flight requests | Handle SIGTERM and add a preStop hook |

---

## 10. Interview Questions on This Topic

Scaling questions often come up as a small scenario rather than a definition.

| Question | What a strong answer includes |
|---|---|
| How do you scale a Deployment? | kubectl scale or editing replicas in Git, and why Git must match afterwards |
| What happens if you scale a ReplicaSet owned by a Deployment? | ownerReferences, the Deployment controller reconciles it back |
| Does scaling trigger a rollout? | No, only Pod template changes create a new ReplicaSet |
| Which Pods are removed on scale down? | Pending first, then not Ready, deletion cost, crowded nodes, newer before older |
| You scaled to 12 but only 7 are Ready. What do you check? | Pending Pods, FailedScheduling events, node capacity, ResourceQuota |

#### A weak answer and a strong one

> I would run kubectl scale with the number of replicas I want and Kubernetes will create the Pods.

> I would scale the Deployment, not its ReplicaSet, because the Deployment controller owns the ReplicaSet and would revert a direct change. Before scaling I multiply replicas by CPU requests to make sure the nodes can hold them, then watch READY reach the target. Afterwards I commit the number to Git, or if traffic varies, I hand the count to an HPA and remove replicas from the manifest.

The second answer covers ownership, capacity and Git, the three places scaling goes wrong in real teams.

---

## 11. Try This Today

You can do all of this for free on your laptop with kind or minikube in about 20 minutes.

- **Create a cluster:** `kind create cluster`, then `kubectl create deployment web --image=nginx:1.27 --replicas=2`.
- **Scale up:** `kubectl scale deployment web --replicas=6` and watch with `kubectl get deployment web -w`.
- **Spring the trap:** find the ReplicaSet with `kubectl get rs`, scale it to 10 and watch the count return to 6.
- **Steer the scale down:** annotate one Pod with `controller.kubernetes.io/pod-deletion-cost=-100`, scale to 3 and check whether that Pod was removed.
- **Hit a wall:** set CPU requests with `kubectl set resources deployment web --requests=cpu=2`, scale to 20 and read the FailedScheduling event on a Pending Pod.

---

## 12. Key Takeaways

- Scaling changes one field, spec.replicas, and controllers make the running Pods match it.
- Always scale the top level owner; a Deployment reverts changes made to its ReplicaSet.
- A scale reuses the same ReplicaSet and never triggers a rollout.
- Scale down removes Pending, not Ready and newer Pods first, and pod deletion cost can steer it.
- Check capacity and quotas before scaling, and commit the new count to Git or hand it to an HPA.
- Next up is **Self-Healing**, which shows how the same controllers replace Pods that crash, fail health checks or lose their node.
