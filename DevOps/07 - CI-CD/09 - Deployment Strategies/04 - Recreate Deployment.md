# Recreate Deployment

*CI/CD › Deployment Strategies*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-recreate-deployment

Esha was a DevOps engineer at a logistics software company in Chennai. One of the quieter services was the invoice worker: four pods on Kubernetes that read delivery events from a RabbitMQ queue and generated GST invoices for about 600 transport companies. Like every other service, it used the default rolling update, and nobody had ever thought twice about it.

Version 4 changed how invoice numbers were generated, moving to a new sequence table with a new format. During a normal rolling update on a Tuesday afternoon, old v3 pods and new v4 pods ran together for about 9 minutes. Both picked up events from the same queue, both wrote invoices, and their numbering schemes collided. By the time anyone noticed, 312 invoices had duplicate or out of order numbers. The finance team spent two full days issuing credit notes and reissuing invoices to customers. In the post incident review someone asked the right question: why were two incompatible versions ever allowed to run at the same time?

![Map of this topic. A black header node reads Recreate Deployment and points to six parts. The core idea, stop all, then start all. When it is right, when versions cannot mix. What happens, the gap between versions. Migrations in the gap, scale, migrate and start. Kubernetes Recreate, one line of YAML. Interview questions, what they really ask.](../images/ci-cd-recreate-deployment/1796034215611-724796404.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Recreate Deployment Actually Is

> 💡 **In one line**
> 
> Recreate deployment stops every instance of the old version first and starts the new version only after all of them are gone, so two versions never run at the same time, at the cost of a short period where nothing is running.

It is the oldest and simplest deployment strategy. Before load balancers and orchestrators, most releases looked like this: stop the app, copy the new files, start the app. Kubernetes keeps it as one of exactly two built in strategies for a Deployment. The other is `RollingUpdate`, the default.

- **No mixed versions:** at no moment do v3 and v4 handle work together.
- **Planned downtime:** between the last old pod stopping and the first new pod becoming ready, nothing serves.
- **No extra capacity:** you never need room for both versions at once, so it needs no spare nodes.
- **Simple to reason about:** the system is either fully old or fully new.

In the last few topics, blue-green and canary went to a lot of effort to avoid downtime. Recreate does the opposite on purpose. It accepts a short gap in exchange for a guarantee those strategies cannot give.

---

## 2. What Happens During a Recreate

![Recreate sequence in two rows. First row from left to right: v3 running with 4 pods serving. All v3 pods terminated at the same time, in yellow. The gap, in grey, with zero pods running. Second row: v4 pods start, pulling the image and booting. Then v4 ready, in black, with 4 pods serving.](../images/ci-cd-recreate-deployment/1796034216257-933468862.png)

*The grey box is the price of the strategy: a window where no version is running.*

The length of that gap is not random. You can work it out, and you should, before choosing this strategy.

| Part of the gap | What controls it | Typical range |
|---|---|---|
| Old pods shutting down | terminationGracePeriodSeconds, default 30 | A few seconds to 45 s |
| New pods scheduled | Free capacity on nodes | Under 2 s if nodes have room |
| Image pulled | Image size and whether nodes cache it | 2 s to 60 s |
| App boots | Your startup code, JVM warm up, cache loads | 5 s to 90 s |
| Readiness probe passes | periodSeconds and the probe check | 5 s to 15 s |

For Esha's worker, the measured gap was about 70 seconds. For a queue consumer that is easy: events simply wait in RabbitMQ and get processed when v4 is up. For a public web API the same 70 seconds would mean failed requests, which is why recreate is usually chosen for workers and internal tools, or scheduled in a maintenance window.

---

## 3. Recreate in Kubernetes: One Line of YAML

Switching a Deployment from rolling to recreate is a single field.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: invoice-worker
  namespace: billing
spec:
  replicas: 4
  revisionHistoryLimit: 5
  strategy:
    type: Recreate
  selector:
    matchLabels:
      app: invoice-worker
  template:
    metadata:
      labels:
        app: invoice-worker
    spec:
      terminationGracePeriodSeconds: 45
      containers:
        - name: worker
          image: registry.example.in/billing/invoice-worker:4.0.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
          resources:
            requests:
              cpu: 200m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*strategy.type: Recreate. All old pods are terminated, and Kubernetes waits for them to be gone before creating any new pod.*

- **strategy.type: Recreate:** there is no `maxSurge` or `maxUnavailable` here; those only apply to RollingUpdate.
- **terminationGracePeriodSeconds: 45:** gives each worker time to finish the invoice it is writing after receiving SIGTERM, instead of the default 30 seconds.
- **readinessProbe:** still matters. It decides when the new pods count as available, which ends the gap.

Apply it and watch the pods. On a test cluster the output looks like this; your pod names and timings will differ.

```bash
kubectl -n billing apply -f invoice-worker.yaml
kubectl -n billing get pods -l app=invoice-worker -w
```

```plaintext
NAME                              READY   STATUS              RESTARTS   AGE
invoice-worker-6d8f7b9c4-2xkqp    1/1     Terminating         0          3d2h
invoice-worker-6d8f7b9c4-8mvtl    1/1     Terminating         0          3d2h
invoice-worker-6d8f7b9c4-q7rzn    1/1     Terminating         0          3d2h
invoice-worker-6d8f7b9c4-wd5hc    1/1     Terminating         0          3d2h
invoice-worker-7f5c8d6b9-hn4tz    0/1     Pending             0          0s
invoice-worker-7f5c8d6b9-hn4tz    0/1     ContainerCreating   0          1s
invoice-worker-7f5c8d6b9-hn4tz    0/1     Running             0          9s
invoice-worker-7f5c8d6b9-hn4tz    1/1     Running             0          21s
```

Notice the order. All four old pods are terminating before any new pod appears. Only the first new pod is shown here; the other three follow the same path. In the pipeline, the usual check still works:

```bash
kubectl -n billing rollout status deployment/invoice-worker --timeout=300s
```

```plaintext
Waiting for deployment "invoice-worker" rollout to finish: 0 of 4 updated replicas are available...
Waiting for deployment "invoice-worker" rollout to finish: 2 of 4 updated replicas are available...
Waiting for deployment "invoice-worker" rollout to finish: 3 of 4 updated replicas are available...
deployment "invoice-worker" successfully rolled out
```

---

## 4. When Recreate Is the Right Choice

![Decision flow from top to bottom. A yellow question asks whether old and new versions can run side by side safely. If yes, a white node says use rolling or canary, with no downtime needed. If no, a second yellow question asks whether users can accept a short planned gap. If yes, a black node says use recreate in a maintenance window. If no, a grey node says redesign the change and make the versions compatible.](../images/ci-cd-recreate-deployment/1796034216841-195667671.png)

*Recreate is a deliberate answer to one question: what if the versions must never overlap?*

| Situation | Why rolling fails | Why recreate works |
|---|---|---|
| Breaking schema or data format change | Old pods break on the new schema | Old pods are gone before the change |
| Workers sharing a sequence or lock | Two versions write conflicting data | Only one version ever writes |
| Pod uses a ReadWriteOnce volume | New pod waits on a Multi-Attach error | Old pod releases the volume first |
| Licence allows one running instance | Surge pod breaks the licence | Never more than the allowed count |
| Dev or test environments | Extra surge capacity costs money | No spare capacity needed |

The ReadWriteOnce case catches many teams. An EBS backed volume in EKS can attach to only one node at a time. With a rolling update, the new pod may land on a different node and sit in `ContainerCreating` with a Multi-Attach error, waiting for a volume the old pod will not release until it is gone. Recreate removes that deadlock.

> **Note**
> 
> Recreate is not only a Kubernetes idea. On Amazon ECS you get the same behaviour by setting minimumHealthyPercent to 0 and maximumPercent to 100, and `docker compose up -d` stops and replaces a changed service's container in place.

```bash
aws ecs update-service --cluster billing --service invoice-worker \
  --task-definition invoice-worker:42 \
  --deployment-configuration minimumHealthyPercent=0,maximumPercent=100
```

*ECS stops all running tasks first, then starts the new ones, because it may drop to 0% but never exceed 100%.*

---

## 5. Running a Migration Inside the Gap

Esha's v4 release needed one more thing: the new sequence table had to be created after all v3 pods stopped and before any v4 pod started. The `Recreate` strategy alone has no hook for that, so Esha wrote a short deploy script that makes the gap explicit.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: invoice-migrate-v4
  namespace: billing
spec:
  backoffLimit: 0
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: migrate
          image: registry.example.in/billing/invoice-worker:4.0.0
          command: ["./bin/migrate", "up"]
```

*migrate-job.yaml runs the migration once. backoffLimit: 0 means a failed migration fails fast instead of retrying.*

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="billing"
app="invoice-worker"
image="$1"
replicas=4

kubectl -n "$ns" scale deployment "$app" --replicas=0

for _ in $(seq 1 60); do
  if [ -z "$(kubectl -n "$ns" get pods -l app="$app" -o name)" ]; then
    break
  fi
  sleep 2
done

if [ -n "$(kubectl -n "$ns" get pods -l app="$app" -o name)" ]; then
  echo "old pods still running, stopping here" >&2
  exit 1
fi

kubectl -n "$ns" apply -f migrate-job.yaml
kubectl -n "$ns" wait --for=condition=complete job/invoice-migrate-v4 --timeout=300s

kubectl -n "$ns" set image deployment "$app" worker="$image"
kubectl -n "$ns" scale deployment "$app" --replicas="$replicas"
kubectl -n "$ns" rollout status deployment "$app" --timeout=300s
```

*deploy-v4.sh: scale to zero, confirm every old pod is gone, migrate, then start the new version.*

The check after scaling is the important part. If even one old pod is still finishing its work, running the migration could break it mid write. The script refuses to continue until the namespace is clean.

> 💡 **What the gap buys you**
> 
> With rolling updates every change must be backward compatible, because old and new code share the system for a while. Recreate gives you a clean moment where nothing is running, which is exactly when a breaking change is safe to make.

---

## 6. Recreate Compared With Other Strategies

|  | Recreate | Rolling | Blue-green | Canary |
|---|---|---|---|---|
| Downtime | Yes, short and planned | No | No | No |
| Two versions at once | Never | Yes, during rollout | Briefly, at switch | Yes, by design |
| Extra capacity needed | None | A little, maxSurge | Double | A little |
| Rollback | Another recreate, more downtime | rollout undo | Switch traffic back | Abort, send traffic to stable |
| Best for | Incompatible changes, workers, dev | Most stateless services | Fast cutover and rollback | Risky user facing changes |

Notice the rollback row. Going back from a recreate is another recreate, with another gap. And if the migration changed data, rolling back the code may not be enough, so plan a reverse migration or a backup before the window.

---

## 7. Esha's Release, Replayed

For the v4 rerun, Esha planned it properly with the finance and support leads.

1. **Pick the window:** Sunday 2:00 AM, when the queue receives about 20 events a minute.
2. **Tell people:** a notice to the finance team that invoices would pause for up to 5 minutes.
3. **Back up:** a snapshot of the invoice database before anything changes.
4. **Run the script:** scale to zero, wait for all v3 pods to go, run the migration, start v4.
5. **Verify:** rollout status succeeds, the queue drains, and the next invoice number follows the new format.
6. **Fix the default:** the Deployment now declares `strategy.type: Recreate` so nobody rolls it by accident later.

The whole gap took 74 seconds. About 25 delivery events waited in RabbitMQ and were processed within a minute of v4 coming up. Zero duplicate invoices, zero credit notes, and the finance lead did not even notice the window had happened.

---

## 8. Common Myths

**✅ Pros**

- Reality: it is the right tool when versions cannot overlap.
- Reality: queue workers and internal tools often have no user facing downtime at all.
- Reality: the gap can be measured and kept to a minute or two.
- Reality: Kubernetes supports it as a first class strategy.

**❌ Cons**

- Myth: recreate is an outdated strategy nobody should use.
- Myth: any downtime means users will see errors.
- Myth: recreate downtime is unpredictable.
- Myth: you need custom scripts to do a recreate in Kubernetes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using recreate on a public API by default | Users see errors on every release | Use rolling unless versions truly cannot mix |
| Never measuring the gap | A 10 second plan becomes a 3 minute outage | Time a recreate on staging first |
| Short grace period on workers | Jobs are killed mid write | Raise terminationGracePeriodSeconds and handle SIGTERM |
| Migrating while old pods still exist | Old code breaks on the new schema | Confirm zero pods before migrating |
| No rollback plan for data | Code rollback fails on migrated data | Back up and write a reverse migration |

---

## 10. Interview Questions on This Topic

Interviewers usually ask this right after rolling and blue-green, to see if you know when the simple option is correct.

| Question | What a strong answer includes |
|---|---|
| What is a recreate deployment? | Stop all old instances, then start new ones; no overlap, short downtime |
| When would you choose it? | Incompatible versions, shared state, RWO volumes, licence limits, dev |
| How do you configure it in Kubernetes? | strategy.type: Recreate on the Deployment |
| How do you reduce the downtime? | Smaller images, faster startup, quick readiness, maintenance window |
| How do you roll back? | Another recreate, plus a data plan if a migration ran |

#### A weak answer and a strong one

> Recreate deletes the old pods and creates new ones. It has downtime so it is not good.

> Recreate terminates every old pod and waits until they are gone before starting the new version, so two versions never overlap. I use it when they cannot overlap safely, like a queue worker whose numbering scheme changed. On one release we scaled to zero, ran the migration Job in the gap, then started the new version. The gap was 74 seconds, events waited in the queue and no invoices were duplicated.

The strong answer shows you know when downtime is the right trade, not just that it exists.

---

## 11. Try This Today

This takes about 15 minutes on your laptop with kind, which is free.

- **Set up:** `kind create cluster --name lab`, then `kubectl create namespace billing`.
- **Deploy:** use the Deployment from section 3 with the image set to `nginx:1.26`, the probe path set to `/` and both ports set to 80.
- **Watch:** in a second terminal run `kubectl -n billing get pods -w`.
- **Update:** run `kubectl -n billing set image deployment/invoice-worker worker=nginx:1.27` and confirm every old pod terminates before a new one appears.
- **Compare:** change the strategy to RollingUpdate, update the image again and see old and new pods running together.

---

## 12. Key Takeaways

- Recreate stops every old instance before starting any new one, so versions never overlap.
- The price is a short, planned gap that you can measure and should measure.
- Choose it for incompatible changes, shared state, ReadWriteOnce volumes, licence limits and dev environments.
- In Kubernetes it is `strategy.type: Recreate`; on ECS it is minimumHealthyPercent 0 and maximumPercent 100.
- When a migration must run in the gap, scale to zero, confirm no pods remain, migrate, then start the new version.
- Next up is **Shadow Deployment (Concept)**, which sends a copy of real traffic to a new version that users never see, so you can test it under production load with zero risk.
