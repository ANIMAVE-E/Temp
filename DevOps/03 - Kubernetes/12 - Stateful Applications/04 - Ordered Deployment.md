# Ordered Deployment

*Kubernetes › Stateful Applications*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-ordered-deployment

Advik was a DevOps engineer at a logistics startup in Hyderabad. Every feature branch got its own staging environment on a shared EKS cluster, about 30 new environments a day, and each one included a small three pod PostgreSQL StatefulSet: `pg-0` as the primary and two replicas that cloned from it. Someone had added `podManagementPolicy: Parallel` to make environments start faster, and the container had no readiness probe.

The result was the opposite of faster. All three pods started together. The replicas tried `pg_basebackup` against `pg-0` while it was still running `initdb`, failed, and went into `CrashLoopBackOff`. Each failure doubled the backoff, so a database that should have been usable in 3 minutes took about 14. Across 30 environments that was roughly 5 hours of developers waiting every single day, and QA had started calling staging "the coffee break button".

![Map of this topic. A black header node, Ordered Deployment, points to a dashed box with six parts. The ordering rule, 0 then 1 then 2. Readiness is the gate, probes decide the pace. OrderedReady vs Parallel, the podManagementPolicy field. Watching it happen with get pods -w and events. Stuck rollouts, where one pod blocks the rest. Interview questions, what they really ask.](../images/kubernetes-ordered-deployment/1796028943802-740091932.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Ordered Deployment Is

> 💡 **In one line**
> 
> Ordered deployment is the default StatefulSet behaviour where pods are created one at a time in ordinal order, 0, 1, 2 and so on, and each pod is created only after every pod before it is Running and Ready.

A Deployment creates all its pods at once because they are interchangeable. A StatefulSet assumes they are not. In clustered software, the first member often has a special job: it initialises the data, becomes the primary, or forms the quorum that others join. Starting the others before it is ready causes exactly the crash loops Advik saw.

This behaviour comes from the field `podManagementPolicy`. Its default value is `OrderedReady`, so you get ordering without writing anything. Advik's team had switched it off.

---

## 2. The Rule: Running and Ready Before the Next

The StatefulSet controller follows one simple rule when it creates pods: before it creates pod N, all pods from 0 to N minus 1 must be Running and Ready. If `minReadySeconds` is set, they must also have stayed Ready for that many seconds.

![Ordered startup in two rows. Top row: pg-0 is created and claim data-pg-0 is bound. pg-0 is Running but initdb is still working. pg-0 becomes Ready when the probe passes and the 10 second minReadySeconds wait ends, highlighted yellow. Bottom row: pg-1 is created and clones from pg-0. pg-1 becomes Ready, then pg-2 is created, highlighted yellow. Finally all 3 are Ready and the StatefulSet is complete, shown in black.](../images/kubernetes-ordered-deployment/1796028946286-706001873.png)

*Each pod waits for the one before it to be Ready, not just Running.*

Notice the gap between Running and Ready. Running only means the container process started. Ready means the readiness probe says the app can do its job. That gap is where PostgreSQL runs `initdb`, where a Kafka broker loads its logs, and where an Elasticsearch node joins the cluster.

---

## 3. Readiness Probes Are the Gate

Without a readiness probe, Kubernetes treats a container as Ready the moment it starts. Ordering still happens, but it only waits a second or two, which protects nothing. The probe is what makes ordering meaningful.

Here is the StatefulSet Advik shipped. The clone script it runs is shown right after.

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: pg
spec:
  serviceName: pg
  replicas: 3
  podManagementPolicy: OrderedReady
  minReadySeconds: 10
  selector:
    matchLabels:
      app: pg
  template:
    metadata:
      labels:
        app: pg
    spec:
      initContainers:
        - name: clone-from-primary
          image: postgres:17
          command: ["bash", "/scripts/clone.sh"]
          env:
            - name: PGPASSWORD
              valueFrom:
                secretKeyRef:
                  name: pg-secret
                  key: replicator-password
          volumeMounts:
            - name: data
              mountPath: /var/lib/postgresql/data
            - name: scripts
              mountPath: /scripts
      containers:
        - name: postgres
          image: postgres:17
          ports:
            - containerPort: 5432
          env:
            - name: PGDATA
              value: /var/lib/postgresql/data/pgdata
            - name: POSTGRES_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: pg-secret
                  key: password
          readinessProbe:
            exec:
              command: ["pg_isready", "-U", "postgres", "-h", "127.0.0.1"]
            periodSeconds: 5
            failureThreshold: 3
          volumeMounts:
            - name: data
              mountPath: /var/lib/postgresql/data
      volumes:
        - name: scripts
          configMap:
            name: pg-scripts
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes: ["ReadWriteOnce"]
        resources:
          requests:
            storage: 20Gi
```

*statefulset-pg.yaml*

- **podManagementPolicy: OrderedReady:** the default, written out so nobody flips it again by accident.
- **minReadySeconds: 10:** a pod must stay Ready for 10 seconds before the next one starts. It filters out a probe that passes once and then flaps.
- **readinessProbe with -h 127.0.0.1:** during first start, the official image runs a temporary server that only listens on a Unix socket. Checking over TCP means the probe passes only when the real server is up.
- **clone-from-primary:** an init container that copies data from `pg-0` on the replicas.

```bash
#!/bin/bash
set -e
ordinal="${HOSTNAME##*-}"
if [ "$ordinal" = "0" ]; then
  exit 0
fi
if [ -s /var/lib/postgresql/data/pgdata/PG_VERSION ]; then
  exit 0
fi
until pg_isready -h pg-0.pg -U replicator; do
  sleep 2
done
pg_basebackup -h pg-0.pg -U replicator -D /var/lib/postgresql/data/pgdata -R -X stream
```

*clone.sh, stored in the pg-scripts ConfigMap. It reads the ordinal from the pod's hostname, skips pg-0 and skips replicas that already have data.*

The `until` loop is a second safety net. Ordering already guarantees `pg-0` is Ready before `pg-1` exists, but after a node failure `pg-0` might restart while `pg-1` is being recreated, so the script still waits.

---

## 4. OrderedReady vs Parallel

|  | OrderedReady (default) | Parallel |
|---|---|---|
| Initial creation | One pod at a time, 0 to N minus 1 | All pods at once |
| Waits for Ready | Yes, every predecessor | No |
| Scale down | Highest ordinal first, one at a time | All removed pods at once |
| Rolling updates | Not affected, updateStrategy controls them | Not affected, updateStrategy controls them |
| Stable names and storage | Yes | Yes |
| Good for | Databases, quorum systems, primary and replica setups | Peers that discover each other, like some caches |
| Change after creation | Not allowed, the field is immutable | Not allowed, the field is immutable |

Parallel is not wrong. Cassandra and similar peer systems often use it to start faster because any node can join any other. The question to ask is simple: does pod N need pod N minus 1 to be working before it starts? If yes, keep OrderedReady.

> **Note**
> 
> Since `podManagementPolicy` is immutable, Advik had to delete the StatefulSet and apply the new one. Because claims survive StatefulSet deletion by default, the staging data stayed on its disks.

---

## 5. Watching It Happen

These outputs are from one of Advik's staging namespaces on EKS. Your timings will differ.

```bash
kubectl apply -f statefulset-pg.yaml
kubectl get pods -l app=pg -w
```

```plaintext
NAME   READY   STATUS    RESTARTS   AGE
pg-0   0/1     Pending   0          0s
pg-0   0/1     Init:0/1   0          4s
pg-0   0/1     PodInitializing   0          6s
pg-0   0/1     Running   0          8s
pg-0   1/1     Running   0          21s
pg-1   0/1     Pending   0          0s
pg-1   0/1     Init:0/1   0          5s
pg-1   0/1     PodInitializing   0          29s
pg-1   0/1     Running   0          31s
pg-1   1/1     Running   0          37s
pg-2   0/1     Pending   0          0s
```

In the live watch there is a pause of about 10 seconds between `pg-0` turning 1/1 and `pg-1` appearing. That is the `minReadySeconds` wait. The 24 seconds in `Init:0/1` on `pg-1` is `pg_basebackup` copying the primary.

```bash
kubectl rollout status statefulset/pg
kubectl describe statefulset pg | tail -8
```

```plaintext
Waiting for 1 pods to be ready...
statefulset rolling update complete 3 pods at revision pg-6c8f9d7b54...
  Type    Reason            Age    From                    Message
  ----    ------            ----   ----                    -------
  Normal  SuccessfulCreate  2m10s  statefulset-controller  create Claim data-pg-0 Pod pg-0 in StatefulSet pg success
  Normal  SuccessfulCreate  2m10s  statefulset-controller  create Pod pg-0 in StatefulSet pg successful
  Normal  SuccessfulCreate  1m39s  statefulset-controller  create Claim data-pg-1 Pod pg-1 in StatefulSet pg success
  Normal  SuccessfulCreate  1m39s  statefulset-controller  create Pod pg-1 in StatefulSet pg successful
  Normal  SuccessfulCreate  52s    statefulset-controller  create Claim data-pg-2 Pod pg-2 in StatefulSet pg success
  Normal  SuccessfulCreate  52s    statefulset-controller  create Pod pg-2 in StatefulSet pg successful
```

The event timestamps are the ordering, written down. Each pair of claim and pod events comes only after the previous pod was ready.

---

## 6. When One Pod Gets Stuck

Ordering has a cost. If one pod never becomes Ready, nothing after it is created. The controller does not skip ahead and does not give up.

![Decision the controller makes before creating the next pod. A black question node asks: is pg-1 Running and Ready for minReadySeconds? If yes, create pg-2, the next ordinal starts, shown in yellow. If no, wait and create nothing, the controller checks again later. Three grey causes hang off the wait: Pending because there is no node or no disk, probe failing because the app is not answering, and CrashLoopBackOff from a bad config or image.](../images/kubernetes-ordered-deployment/1796028947570-621875475.png)

*The controller only moves forward. A stuck pod means a stuck StatefulSet.*

```plaintext
NAME   READY   STATUS    RESTARTS   AGE
pg-0   1/1     Running   0          9m
pg-1   0/1     Running   0          8m
```

Only two pods exist and `pg-2` is nowhere. Debug the stuck pod, not the missing one:

```bash
kubectl describe pod pg-1 | grep -i readiness
kubectl logs pg-1 -c clone-from-primary
kubectl logs pg-1 -c postgres --tail=20
```

```plaintext
    Readiness:      exec [pg_isready -U postgres -h 127.0.0.1] delay=0s timeout=1s period=5s #success=1 #failure=3
  Warning  Unhealthy  14s (x95 over 8m)  kubelet  Readiness probe failed: 127.0.0.1:5432 - no response
```

> 💡 **Fix the pod, not the order**
> 
> When a StatefulSet looks frozen, the answer is almost never to switch to Parallel. Find out why the stuck pod is not Ready, fix that cause, and the controller carries on by itself within seconds. If the cause was a bad pod template, fix the template first and then delete the stuck pod so it is recreated from the corrected version.

---

## 7. Where Ordering Applies and Where It Does Not

- **Initial creation and scale up:** ordered, 0 upwards, one at a time.
- **Scale down:** ordered in reverse, highest ordinal first. The next lessons cover this in detail.
- **Rolling updates:** controlled by `updateStrategy`. With the default `RollingUpdate` settings, pods are replaced one at a time from the highest ordinal down, whatever the pod management policy.
- **A single pod restarting:** if `pg-0` crashes and restarts, the others keep running. Ordering is about the controller creating pods, not about live pods watching each other.
- **Startup inside the app:** ordering does not replace app level checks. That is why clone.sh still waits for pg-0.

---

## 8. Advik's Staging Environments, Fixed

1. **Remove Parallel:** set `podManagementPolicy: OrderedReady` explicitly in the shared Helm chart.
2. **Add a real probe:** `pg_isready` over 127.0.0.1 so Ready means the real server is up.
3. **Add minReadySeconds:** 10 seconds so a flapping primary does not start the replicas.
4. **Make the clone idempotent:** skip ordinal 0 and skip replicas that already have `PG_VERSION`.
5. **Recreate:** delete and reapply the StatefulSet in each environment, since the policy is immutable.
6. **Measure:** time from `helm install` to all three pods Ready, tracked in the CI job.

The next morning the CI job reported a median of 2 minutes 40 seconds for a full database, with zero replica restarts. Starting pods one by one was faster than starting them together, because nothing crashed and nothing sat in backoff. Developers got about 5 hours a day back, and the coffee break button went back to being a staging environment.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: OrderedReady is the default, so ordering is on unless someone turns it off.
- Reality: the gate is Ready, so the readiness probe decides how safe the ordering is.
- Reality: careful ordering is often faster overall because it avoids crash loops and backoff.
- Reality: rolling updates follow updateStrategy, not podManagementPolicy.

**❌ Cons**

- Myth: you must configure something special to get ordered startup.
- Myth: the next pod starts as soon as the previous container is running.
- Myth: Parallel always makes a stateful app start faster.
- Myth: Parallel also makes rolling updates replace every pod at once.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No readiness probe | Pods count as Ready instantly, so ordering protects nothing | Probe the real service, like pg_isready over TCP |
| Switching to Parallel to speed up | Replicas start before the primary and crash loop | Keep OrderedReady when members depend on earlier ones |
| Waiting for pod 2 to appear | Nothing happens because pod 1 is not Ready | Debug the highest ordinal that exists |
| Editing podManagementPolicy in place | The API rejects the change | Delete and recreate the StatefulSet; claims are kept |
| Trusting order alone in scripts | A restarted primary breaks the clone step | Add an app level wait like pg_isready |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a StatefulSet start its pods? | OrderedReady default, 0 to N minus 1, each waits for predecessors Running and Ready |
| What decides when the next pod starts? | The readiness probe, plus minReadySeconds if set |
| When would you use Parallel? | Peer systems with no startup dependency, and its effect on scaling only |
| A StatefulSet has 2 of 5 pods. What do you check? | The highest existing pod: probe, logs, events, Pending reasons |
| Does podManagementPolicy affect rolling updates? | No, updateStrategy does; RollingUpdate goes highest ordinal first |

#### A weak answer and a strong one

> StatefulSets start pods in order so that the database works properly.

> With the default OrderedReady policy, the controller creates pod 0 first and only creates pod 1 once pod 0 is Running and Ready, and so on. Ready comes from the readiness probe, so for PostgreSQL I probe with pg_isready over TCP and add minReadySeconds. Parallel skips the wait and suits peer systems like Cassandra. On one project, Parallel made replicas clone a primary that was still running initdb, and moving back to OrderedReady took startup from 14 minutes to under 3.

---

## 11. Try This Today

You need only a free local cluster, like kind or minikube, and about 20 minutes.

- **Create a cluster:** `kind create cluster --name order-lab`.
- **Deploy with a slow probe:** create a StatefulSet of 3 `nginx:1.27` pods with a headless Service, and a readiness probe `exec: ["sh", "-c", "test -f /tmp/ready"]`.
- **Watch it stall:** run `kubectl get pods -w`. Only `web-0` appears and stays 0/1.
- **Release it:** run `kubectl exec web-0 -- touch /tmp/ready` and watch `web-1` get created. Repeat for `web-1`.
- **Compare:** delete the StatefulSet, add `podManagementPolicy: Parallel`, apply again and see all three pods appear together.
- **Clean up:** `kind delete cluster --name order-lab`.

---

## 12. Key Takeaways

- OrderedReady is the default podManagementPolicy and creates pods one at a time from ordinal 0 upwards.
- Pod N is created only after every earlier pod is Running and Ready, and stays Ready for minReadySeconds if set.
- The readiness probe is the real gate, so it must check that the service truly works.
- One stuck pod blocks all later pods; debug the highest ordinal that exists.
- Parallel suits peer systems, the policy is immutable, and rolling updates follow updateStrategy instead.
- Next up is **Ordered Scaling**, which shows how the same rules apply when you add replicas and why scale down always removes the highest ordinal first.
