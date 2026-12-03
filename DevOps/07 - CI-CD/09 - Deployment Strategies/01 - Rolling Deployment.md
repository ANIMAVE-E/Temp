# Rolling Deployment

*CI/CD › Deployment Strategies*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-rolling-deployment

Esha was the only SRE at a food delivery startup in Hyderabad. The order service ran as 12 pods on a managed Kubernetes cluster, and between 12:30 and 2 PM it handled about 1,800 orders a minute. One Tuesday a developer merged a small fix for UPI retries and the pipeline deployed it at 1:05 PM, right in the lunch rush.

Within a minute the support channel lit up. For almost four minutes about one order in five failed with a 502 error, and the team later counted roughly 1,300 lost orders. The strange part was that the new code had no bug. The Deployment used a rolling update, but someone had set `maxUnavailable` to 50% and the pods had no readiness probe. Six pods went down at once, and the new Java pods got traffic while the JVM was still warming up. Esha spent that evening learning how rolling deployments really work, and this lesson follows the same path.

![Map of this topic. A black header node reads Rolling Deployment and points to six parts. The core idea, swap pods in batches. The two dials, surge and unavailable. How a rollout moves, batch by batch. Watch and roll back, kubectl rollout. Beyond Kubernetes, ECS, ASG and Ansible. Interview questions, what they really ask.](../images/ci-cd-rolling-deployment/1796024425643-268454056.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Rolling Deployment Actually Is

> 💡 **In one line**
> 
> A rolling deployment replaces the old version of an application with the new one a few instances at a time, so some healthy instances are always serving users and no extra full environment is needed.

Imagine 12 cash counters at a busy railway station. You need to upgrade the software on every counter, but you cannot close the station. So you close two counters, upgrade them, open them again, then move to the next two. Passengers queue a little longer, but nobody is turned away. That is a rolling deployment.

It is the default strategy in Kubernetes, in Amazon ECS services and in most tools that manage groups of servers. During the rollout both versions run side by side and both receive real traffic. That single fact explains most of what can go right or wrong.

- **Instance:** one copy of the app: a pod, an ECS task or a VM.
- **Batch:** the group of instances replaced in one step.
- **Health check:** the signal that tells the system a new instance is ready for traffic.
- **Revision:** a saved version of the deployment you can return to.

---

## 2. How a Rollout Moves, Batch by Batch

In Kubernetes a Deployment does not touch pods directly. It owns **ReplicaSets**, one per version. A rollout creates a new ReplicaSet for the new pod template, scales it up a little, waits for its pods to become ready, scales the old ReplicaSet down a little, and repeats.

![Rolling update in two rows. First row: start with 12 pods on version 2.4.0. Surge, 3 new version 2.4.1 pods are created. Readiness probe passes on the new pods, highlighted in yellow. Second row: the Service endpoints add the new pods. Drain old pods, 3 version 2.4.0 pods stop. Repeat until all 12 pods run version 2.4.1, shown as the black final outcome.](../images/ci-cd-rolling-deployment/1796024430270-1330534.png)

*Each loop adds new pods first, waits for them to be ready, and only then removes old ones.*

The readiness probe is the gate in the middle of this loop. A pod that is running but not ready gets no traffic from the Service and does not count as available, so the controller will not remove more old pods. Without a readiness probe Kubernetes treats a pod as ready the moment its containers start, which is exactly what hurt Esha's Java service.

---

## 3. The Deployment YAML That Controls It

Here is the order service Deployment after Esha fixed it. Every field below changes how the rollout behaves.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service
spec:
  replicas: 12
  revisionHistoryLimit: 10
  minReadySeconds: 10
  progressDeadlineSeconds: 300
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 25%
      maxUnavailable: 0
  selector:
    matchLabels:
      app: order-service
  template:
    metadata:
      labels:
        app: order-service
    spec:
      terminationGracePeriodSeconds: 40
      containers:
        - name: order-service
          image: registry.example.com/order-service:2.4.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: 8080
            initialDelaySeconds: 15
            periodSeconds: 5
            failureThreshold: 3
          lifecycle:
            preStop:
              sleep:
                seconds: 10
```

*order-service.yaml, a rolling update that never drops below 12 ready pods.*

- **maxSurge: 25%:** at most 3 extra pods (25% of 12) may exist during the rollout, so the count can reach 15.
- **maxUnavailable: 0:** never go below 12 available pods. New capacity must arrive before old capacity leaves.
- **readinessProbe:** the pod joins the Service only after the Spring Boot readiness endpoint returns 200.
- **minReadySeconds: 10:** a new pod must stay ready for 10 seconds before it counts as available, which catches pods that crash right after starting.
- **progressDeadlineSeconds: 300:** if the rollout makes no progress for 5 minutes, Kubernetes marks it failed. It does not roll back on its own.
- **preStop sleep:** the old pod waits 10 seconds before getting SIGTERM, giving load balancers time to stop sending it requests. The built in sleep action needs Kubernetes 1.30 or later.
- **revisionHistoryLimit: 10:** keeps the last 10 old ReplicaSets so you can roll back to any of them.

---

## 4. The Maths of maxSurge and maxUnavailable

These two dials decide speed, safety and cost. Percentages are converted to pod counts: maxSurge rounds up and maxUnavailable rounds down. Both cannot be zero, or the rollout could never move. The defaults are 25% and 25%.

| Setting (12 replicas) | Most pods at once | Fewest available pods | Good for |
|---|---|---|---|
| maxSurge 25%, maxUnavailable 25% (default) | 15 | 9 | General services with spare headroom |
| maxSurge 25%, maxUnavailable 0 | 15 | 12 | Busy services where capacity must never drop |
| maxSurge 0, maxUnavailable 1 | 12 | 11 | Clusters with no spare CPU or memory |
| maxSurge 100%, maxUnavailable 0 | 24 | 12 | Fast rollouts when the cluster has room |
| maxSurge 0, maxUnavailable 50% | 12 | 6 | Almost never; this was Esha's outage |

Esha's old setting halved the capacity in the middle of the lunch peak. The remaining six pods were overloaded, and the six new ones received traffic before they could handle it.

---

## 5. Watching and Controlling a Rollout

These commands are what you actually type during a deployment. The outputs below are from a kubectl 1.31 client against the order service; names and timings will differ on your cluster.

#### Start the rollout

```bash
kubectl set image deployment/order-service order-service=registry.example.com/order-service:2.4.1
kubectl annotate deployment/order-service kubernetes.io/change-cause="2.4.1 UPI retry fix" --overwrite
```

*Changing the image in the pod template is what triggers a new rollout. The annotation records why.*

```plaintext
deployment.apps/order-service image updated
deployment.apps/order-service annotated
```

#### Watch it move

```bash
kubectl rollout status deployment/order-service --timeout=360s
```

```plaintext
Waiting for deployment "order-service" rollout to finish: 3 out of 12 new replicas have been updated...
Waiting for deployment "order-service" rollout to finish: 6 out of 12 new replicas have been updated...
Waiting for deployment "order-service" rollout to finish: 9 out of 12 new replicas have been updated...
Waiting for deployment "order-service" rollout to finish: 3 old replicas are pending termination...
deployment "order-service" successfully rolled out
```

```bash
kubectl get rs -l app=order-service
```

*Run this in a second terminal while the rollout is halfway.*

```plaintext
NAME                       DESIRED   CURRENT   READY   AGE
order-service-6d9f7c8b5d   9         9         9       12d
order-service-7f4b9d6c8f   6         6         3       48s
```

Notice the numbers: 9 old plus 6 new is 15 pods, the maxSurge limit. Ready pods are 9 plus 3, which is 12, so maxUnavailable 0 is respected.

#### Look back and roll back

```bash
kubectl rollout history deployment/order-service
kubectl rollout undo deployment/order-service
```

```plaintext
deployment.apps/order-service
REVISION  CHANGE-CAUSE
6         2.4.0 coupon cache
7         2.4.1 UPI retry fix

deployment.apps/order-service rolled back
```

Add `--to-revision=6` to jump to a specific older revision. `kubectl rollout pause` and `kubectl rollout resume` also exist. Pausing lets you change several fields and release them as one rollout.

---

## 6. When a Rollout Goes Wrong

A rolling update protects you only if the bad version fails its health checks. Then the rollout stalls safely, and your pipeline should notice and undo it.

![Failure path from top to bottom. A new pod fails its readiness probe because of bad config in version 2.4.1. The rollout stalls while old pods keep serving, highlighted in yellow. The deadline passes and kubectl rollout status exits with a non zero code. The pipeline runs kubectl rollout undo and the previous ReplicaSet scales back up, also yellow. The final black node: back on the last good revision, and users never saw an error.](../images/ci-cd-rolling-deployment/1796024431275-445103670.png)

*Kubernetes stops a bad rollout; your pipeline decides to roll it back.*

Esha wired this into the GitHub Actions workflow so a failed rollout reverts itself without anyone waking up.

```yaml
name: deploy-order-service
on:
  push:
    tags: ["v*"]
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - name: Write kubeconfig
        env:
          KUBECONFIG_B64: ${{ secrets.KUBECONFIG_B64 }}
        run: |
          mkdir -p "$HOME/.kube"
          echo "$KUBECONFIG_B64" | base64 -d > "$HOME/.kube/config"
      - name: Start rolling update
        run: |
          kubectl set image deployment/order-service \
            order-service=registry.example.com/order-service:${{ github.ref_name }}
          kubectl annotate deployment/order-service \
            kubernetes.io/change-cause="${{ github.ref_name }}" --overwrite
      - name: Wait or roll back
        run: |
          if ! kubectl rollout status deployment/order-service --timeout=360s; then
            kubectl rollout undo deployment/order-service
            exit 1
          fi
```

*.github/workflows/deploy.yml, the job fails and reverts if the rollout does not finish in 6 minutes.*

> **Note**
> 
> Health checks only catch what they test. If v2.4.1 starts fine but charges the wrong amount, every pod passes readiness and the rollout completes. Catching that needs metrics and a canary, which comes two topics later.

---

## 7. Rolling Updates Outside Kubernetes

The same idea appears under different names across platforms.

| Platform | Where the setting lives | The two dials |
|---|---|---|
| Kubernetes Deployment | spec.strategy.rollingUpdate | maxSurge and maxUnavailable |
| Amazon ECS service | deploymentConfiguration | maximumPercent (default 200) and minimumHealthyPercent (default 100) |
| EC2 Auto Scaling group | Instance refresh preferences | MinHealthyPercentage, MaxHealthyPercentage, InstanceWarmup |
| Ansible on VMs | serial at the play level | serial: "25%" and max_fail_percentage |
| Azure VM Scale Sets | Rolling upgrade policy | maxBatchInstancePercent, maxUnhealthyInstancePercent |

ECS also has a deployment circuit breaker that can roll back a failing service on its own when you enable it with rollback set to true. For plain VMs behind a load balancer, Ansible does the batching. This playbook updates a quarter of the servers at a time and stops if any host fails.

```yaml
- name: Rolling update of order-service on VMs
  hosts: order_servers
  serial: "25%"
  max_fail_percentage: 0
  tasks:
    - name: Install the new release
      ansible.builtin.copy:
        src: order-service-2.4.1.jar
        dest: /opt/order-service/app.jar
        mode: "0644"
    - name: Restart the service
      ansible.builtin.systemd_service:
        name: order-service
        state: restarted
    - name: Wait until healthy
      ansible.builtin.uri:
        url: http://localhost:8080/actuator/health
        status_code: 200
      register: health
      retries: 12
      delay: 5
      until: health.status == 200
```

*rolling.yml, one batch must be healthy before Ansible moves to the next.*

---

## 8. Esha's Deploy, Done Properly

Two weeks later the same UPI fix went out again, this time at 1:10 PM on purpose, to prove the setup.

1. **Readiness first:** the pods now report ready only after the JVM, database pool and Kafka consumer are up.
2. **Capacity never drops:** maxSurge 25% and maxUnavailable 0 keep 12 ready pods at every moment.
3. **Clean exits:** the preStop sleep lets in flight requests finish before old pods stop.
4. **Disruption budget:** a PodDisruptionBudget with minAvailable 10 protects the service during node drains.
5. **Automatic undo:** the pipeline waits 6 minutes for rollout status and runs rollout undo if it fails.
6. **Compatible changes:** the database migration added a new column without removing the old one, because v2.4.0 and v2.4.1 would run together for a few minutes.

The rollout took 3 minutes 40 seconds. The 502 count on the dashboard stayed at zero, and the lunch rush never noticed.

> 💡 **What changed**
> 
> The strategy was always a rolling update. What changed was the gate: real readiness probes, a surge instead of an outage window, and a pipeline that treats a stalled rollout as a failure.

---

## 9. Common Myths

**✅ Pros**

- Reality: a rolling update is zero downtime only when readiness probes and graceful shutdown are set up.
- Reality: Kubernetes marks a stuck rollout as failed, but rolling back is your job or your pipeline's job.
- Reality: old and new versions serve traffic together, so APIs and schemas must stay compatible.
- Reality: rolling needs little extra capacity, which is why it is the default almost everywhere.

**❌ Cons**

- Myth: any rolling update is automatically zero downtime.
- Myth: Kubernetes rolls back a bad deployment on its own.
- Myth: users only ever see one version during a deploy.
- Myth: rolling deployments need a second full environment.

---

## 10. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No readiness probe | Pods get traffic before the app can serve it | Add a readiness probe that checks real dependencies |
| Using the liveness probe as readiness | Slow starts cause restart loops | Keep separate readiness, liveness and startup probes |
| High maxUnavailable at peak | Capacity drops and the rest overload | Use maxUnavailable 0 with a surge |
| Dropping a column in the same release | Old pods crash mid rollout | Expand first, remove the column in a later release |
| Pipeline ends after kubectl apply | A stalled rollout looks green in CI | Wait on rollout status with a timeout |
| Reusing the latest tag | No rollout starts, or rollback finds the same image | Use a unique tag or digest per release |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a rolling deployment? | Replace instances in batches, both versions live, no second environment |
| Explain maxSurge and maxUnavailable | Extra pods allowed versus pods allowed down, rounding, defaults of 25% |
| How do you make it zero downtime? | Readiness probe, maxUnavailable 0, preStop delay, PDB, graceful shutdown |
| How do you roll back? | kubectl rollout undo, revision history, pipeline timeout on rollout status |
| Rolling vs blue green? | Rolling is cheaper but slower to revert and mixes versions |

#### A weak answer and a strong one

> Rolling deployment updates pods one by one so there is no downtime. Kubernetes does it by default.

> A rolling deployment replaces instances in batches while both versions serve traffic. In Kubernetes I control it with maxSurge and maxUnavailable; for a busy service I use a 25% surge and zero unavailable, plus a readiness probe and a preStop delay. The pipeline waits on rollout status with a timeout and runs rollout undo if it stalls. I also keep schema changes backward compatible because old and new pods overlap. That setup took our lunch peak deploys from about 1,300 failed orders to zero.

The strong answer names the dials, the gate, the rollback and the version overlap, then ends with a real result.

---

## 12. Try This Today and Key Takeaways

#### Try this today

Everything here runs free on your laptop with kind or minikube in about 30 minutes.

- **Create:** a Deployment of `nginx:1.27` with 6 replicas, maxSurge 1 and maxUnavailable 0.
- **Roll:** `kubectl set image deployment/web nginx=nginx:1.28` and watch `kubectl get rs -w` in another terminal.
- **Break it:** set the image to `nginx:does-not-exist` and watch the rollout stall while old pods keep serving.
- **Recover:** run `kubectl rollout undo deployment/web` and check `kubectl rollout history`.

#### Key takeaways

- A rolling deployment swaps instances in small batches, so the service stays up without a second environment.
- maxSurge adds capacity first; maxUnavailable decides how much capacity may leave. Zero unavailable is safest at peak.
- Readiness probes are the gate. Without them a rolling update can still cause errors.
- Kubernetes stalls a failed rollout but does not undo it; your pipeline should.
- Old and new versions overlap, so keep APIs and database changes backward compatible.
- Next up is **Blue-Green Deployment**, which runs two full environments and switches all traffic at once for instant rollback.
