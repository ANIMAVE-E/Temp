# Init Containers

*Kubernetes › Pods*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-init-containers

Harsh was a platform engineer at a logistics SaaS company in Pune. The `orders-api` service ran as 40 pods on an Amazon EKS cluster and handled about 9,000 delivery bookings an hour. One Tuesday at 11 PM the team upgraded the node group. Every pod was rescheduled at almost the same moment, and so was the PostgreSQL connection pooler they all depended on.

The new `orders-api` pods came up in about 6 seconds. The pooler took about 50. Every app container tried to connect, got *connection refused*, crashed, and went into `CrashLoopBackOff`. Kubernetes doubled the wait between restarts each time, so even after the database path was healthy, many pods sat idle in backoff for minutes. Bookings were down for 18 minutes, and the support team counted roughly 2,700 failed orders. The app was fine. The order of startup was not.

The fix Harsh shipped the next morning was two small blocks of YAML called init containers. This lesson walks through exactly what they are, how they behave and how to use them without creating new problems.

![Map of this topic. A black header node, Init Containers, points to a dashed box with six parts. What they are, setup before the app. Startup order, one by one and exit 0. Your first YAML, wait for DB and fetch config. Watching them run, Init:0/2, logs and describe. Rules and limits, probes, resources and reruns. Interview questions, what they really ask.](../images/kubernetes-init-containers/1796028113841-357574625.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Init Containers Are

> 💡 **In one line**
> 
> An init container is a container in a Pod that runs to completion before any of the Pod's app containers start, so setup work like waiting for a dependency or preparing files is guaranteed to be finished first.

You list them under `spec.initContainers`, next to the normal `spec.containers`. They use the same fields you already know: `image`, `command`, `env`, `volumeMounts`, `resources` and `securityContext`. The difference is the contract. An app container is expected to keep running. An init container is expected to do one job and exit with code 0.

Typical jobs for an init container:

- **Wait for a dependency:** loop until a database, cache or API answers, then exit.
- **Prepare files:** download config, certificates or a machine learning model into a shared `emptyDir` volume.
- **Fix permissions:** `chown` a volume so a non root app can write to it.
- **Keep tools out of the app image:** use `curl`, `git` or `pg_isready` in a separate image, so the app image stays small and has fewer CVEs.

---

## 2. How They Run: The Startup Sequence

The kubelet on the node follows strict rules once a Pod lands there.

![Startup sequence of one Pod in two rows. First row: Pod scheduled and volumes mounted, then the wait-for-postgres init container that loops until the database answers, then the fetch-config init container that writes app.yaml and exits 0. Both init containers are yellow. Second row: the orders-api app container starts and reads /etc/orders/app.yaml, then the Pod is Running and becomes Ready after its probe passes, shown as the black final outcome.](../images/kubernetes-init-containers/1796028114641-581060159.png)

*Init containers run one at a time, in the order listed. The app starts only after the last one succeeds.*

- Init containers run **sequentially**, in the order they appear in the YAML. The second one does not start until the first exits 0.
- App containers start only after **every** init container has succeeded.
- While this happens, the Pod phase is `Pending` and `kubectl get pods` shows `Init:0/2`, `Init:1/2` and then `PodInitializing`.
- If an init container fails, what happens next depends on the Pod's `restartPolicy`.

![What happens when an init container fails. A yellow node, init container fails and exits non zero, like exit 1, splits two ways. With restartPolicy Always or OnFailure the kubelet retries with backoff. With restartPolicy Never, shown in grey, the whole Pod is marked Failed. From the retry path, either the retry succeeds and the next init container runs, or it keeps failing and the Pod shows Init:CrashLoopBackOff, shown as the black outcome.](../images/kubernetes-init-containers/1796028115281-810286998.png)

*Deployments always use restartPolicy Always, so a broken init container shows up as Init:CrashLoopBackOff.*

Pods created by a Deployment, StatefulSet or DaemonSet always have `restartPolicy: Always`, so a failing init container is retried forever with the same backoff that app containers get: 10 seconds, 20, 40 and so on, capped at 5 minutes. In a Job you usually set `Never` or `OnFailure`.

---

## 3. Writing Your First Init Container

Here is the Deployment Harsh shipped. Two init containers prepare the Pod, and the app reads the config file they leave behind in a shared `emptyDir` volume.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
  namespace: orders
spec:
  replicas: 40
  selector:
    matchLabels:
      app: orders-api
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      initContainers:
        - name: wait-for-postgres
          image: postgres:16-alpine
          command:
            - sh
            - -c
            - |
              for i in $(seq 1 60); do
                pg_isready -h pgbouncer.orders.svc.cluster.local -p 5432 -t 2 && exit 0
                echo "waiting for postgres, attempt $i"
                sleep 2
              done
              exit 1
          resources:
            requests:
              cpu: 50m
              memory: 32Mi
            limits:
              memory: 64Mi
        - name: fetch-config
          image: curlimages/curl:8.10.1
          command:
            - curl
            - -fsS
            - --retry
            - "5"
            - -o
            - /config/app.yaml
            - http://config-server.platform.svc.cluster.local:8080/orders/prod.yaml
          volumeMounts:
            - name: config
              mountPath: /config
      containers:
        - name: orders-api
          image: registry.example.in/orders-api:2.14.0
          ports:
            - containerPort: 8080
          volumeMounts:
            - name: config
              mountPath: /etc/orders
              readOnly: true
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
      volumes:
        - name: config
          emptyDir: {}
```

*A Deployment with two init containers. The wait loop gives up after about 2 to 4 minutes, so a real outage still shows up as a failure instead of hanging forever.*

- **wait-for-postgres:** uses the official Postgres image only for its `pg_isready` tool. It exits 0 as soon as the pooler accepts connections, and exits 1 after 60 tries.
- **fetch-config:** `-f` makes curl fail on HTTP errors like 404, so a missing file stops the Pod instead of starting the app with an empty config. `--retry 5` handles short network blips.
- **emptyDir volume:** lives as long as the Pod. The init container writes into it, the app container reads it. This is how init containers hand work to the app.
- **readinessProbe:** sits on the app container only. Init containers cannot have probes.

---

## 4. Watching Them Work

Apply the file and watch the Pod move through its init steps. These outputs are from a kind cluster running Kubernetes 1.34 on a laptop; your names and timings will differ.

```bash
kubectl apply -f orders-api.yaml
kubectl get pods -n orders -l app=orders-api -w
```

```plaintext
NAME                          READY   STATUS            RESTARTS   AGE
orders-api-7c9d8f6b5d-2xkqp   0/1     Init:0/2          0          3s
orders-api-7c9d8f6b5d-2xkqp   0/1     Init:1/2          0          41s
orders-api-7c9d8f6b5d-2xkqp   0/1     PodInitializing   0          43s
orders-api-7c9d8f6b5d-2xkqp   1/1     Running           0          46s
```

`Init:0/2` means zero of two init containers have finished. The Pod sat there for about 40 seconds because the pooler was still starting. To see why, read the logs of that specific init container with `-c`.

```bash
kubectl logs orders-api-7c9d8f6b5d-2xkqp -n orders -c wait-for-postgres
```

```plaintext
pgbouncer.orders.svc.cluster.local:5432 - no response
waiting for postgres, attempt 1
pgbouncer.orders.svc.cluster.local:5432 - no response
waiting for postgres, attempt 2
pgbouncer.orders.svc.cluster.local:5432 - accepting connections
```

For a quick status of every init container in one line each, use a JSONPath query.

```bash
kubectl get pod orders-api-7c9d8f6b5d-2xkqp -n orders \
  -o jsonpath='{range .status.initContainerStatuses[*]}{.name}{"\t"}{.state.terminated.reason}{"\t"}{.state.terminated.exitCode}{"\n"}{end}'
```

```plaintext
wait-for-postgres	Completed	0
fetch-config	Completed	0
```

#### When it goes wrong

Suppose the config server returns 404 because someone renamed the file. `kubectl get pods` shows the failure clearly, and `kubectl describe pod` shows the exit code and the backoff event.

```plaintext
NAME                          READY   STATUS                  RESTARTS      AGE
orders-api-7c9d8f6b5d-9hwzt   0/1     Init:CrashLoopBackOff   3 (25s ago)   2m10s

Init Containers:
  fetch-config:
    State:          Waiting
      Reason:       CrashLoopBackOff
    Last State:     Terminated
      Reason:       Error
      Exit Code:    22
Events:
  Warning  BackOff  12s (x6 over 1m50s)  kubelet  Back-off restarting failed container fetch-config in pod orders-api-7c9d8f6b5d-9hwzt_orders(...)
```

Exit code 22 is curl's code for an HTTP error with `-f`. The app container never started, which is exactly what you want: no traffic reaches a Pod that has no config.

---

## 5. Rules That Surprise People

| Behaviour | Init container | App container |
|---|---|---|
| When it runs | Before app containers, one at a time | After all init containers succeed, all together |
| Expected to exit | Yes, with code 0 | No, it should keep running |
| Liveness, readiness, startup probes | Not allowed | Allowed |
| lifecycle hooks (postStart, preStop) | Not allowed | Allowed |
| Restarted when it fails | Yes, by restartPolicy, and blocks the Pod | Yes, by restartPolicy |
| Reruns later | Only when the whole Pod sandbox restarts | Each time it crashes |
| Resource accounting | Highest single init request counts | Requests of all app containers are added up |

Two of these rows deserve a closer look.

- **Resources:** the scheduler reserves the larger of two numbers: the biggest request of any single init container, or the sum of the app container requests. A heavy init container that asks for 2 CPUs can make a small Pod hard to schedule, even though it runs for ten seconds.
- **Reruns:** if the app container crashes, only the app container restarts. But if the Pod sandbox is recreated, for example after a node reboot, all init containers run again. So every init container must be **idempotent**: running it twice must be safe.

> 💡 **A word on migrations**
> 
> Running database migrations in an init container looks tidy, but with 40 replicas you get 40 copies trying at once. Tools like Flyway and Liquibase take a lock in the database so only one runs, which helps. Many teams still prefer a separate Kubernetes Job, or a Helm pre-upgrade hook, so migrations run once per release instead of once per Pod.

> **Note**
> 
> Kubernetes 1.29 and later also allow an init container with `restartPolicy: Always`. That is a native sidecar, which starts in order but keeps running. It is the subject of the next lesson. In this lesson, every init container is the classic kind that must exit.

---

## 6. Harsh's Outage, Replayed Properly

Two weeks later the team ran the same node group upgrade on purpose, during a quiet afternoon, with the new YAML in place.

1. **Drain starts:** `kubectl drain` moves pods off the old nodes, and PodDisruptionBudgets keep at least 30 of 40 `orders-api` pods running.
2. **New pods wait:** rescheduled pods show `Init:0/2` while the pooler restarts, instead of crashing.
3. **Pooler is back:** about 45 seconds later, `pg_isready` reports accepting connections and each Pod moves on to `fetch-config`.
4. **Config arrives:** curl writes `app.yaml` into the shared volume in under a second.
5. **App starts once:** `orders-api` connects on its first attempt, with zero restarts and no backoff delay.
6. **Traffic resumes:** the readiness probe passes and the Service adds the Pod back to its endpoints.

Total booking errors during the upgrade: zero. The restart count column, which used to read 7 or 8 after every upgrade, stayed at 0.

---

## 7. Common Myths

**✅ Pros**

- Reality: init containers run strictly one after another, in the order listed.
- Reality: they only delay startup; once the app is running, they play no further part.
- Reality: an init container can use a completely different image from the app.
- Reality: if the Pod sandbox restarts, all init containers run again, so they must be safe to repeat.

**❌ Cons**

- Myth: init containers run in parallel to speed up startup.
- Myth: an init container keeps watching the dependency after the app starts.
- Myth: init containers must use the same image as the app.
- Myth: init containers run exactly once in the life of a Deployment.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Wait loop with no limit | A real outage looks like a Pod stuck in Init forever | Cap the attempts and exit 1 so the failure is visible |
| Running kubectl logs without -c | You see the app container, which has not started yet | Use kubectl logs pod -c init-name |
| Adding a readinessProbe to an init container | The API server rejects the Pod spec | Put probes on app containers only |
| Huge resource requests on a short init step | Pods stay Pending for lack of node capacity | Size init requests for the job, not the app |
| Non idempotent setup | A rerun after a node reboot corrupts data or fails | Write steps that are safe to run twice |
| Using latest image tags | Behaviour changes silently between rollouts | Pin versions like curlimages/curl:8.10.1 |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an init container? | Runs to completion before app containers, sequential, must exit 0 |
| What happens if one fails? | Retry with backoff under Always or OnFailure, Pod Failed under Never, status Init:CrashLoopBackOff |
| How do you debug a Pod stuck in Init:1/3? | describe pod, logs with -c for the second init container, check exit code and events |
| Init container or sidecar? | Finishes its job and exits means init; must keep running means sidecar |
| How are init resources counted? | Max of the largest init request and the sum of app requests |

#### A weak answer and a strong one

> Init containers are containers that start first and set things up for the main container.

> Init containers run one by one before any app container, and each must exit 0 or the Pod does not move on. Under a Deployment a failure becomes Init:CrashLoopBackOff, so I read the logs with kubectl logs -c. I used one to wait for our database pooler with a capped pg_isready loop, which removed the crash loops we saw on every node upgrade. I keep them idempotent because they rerun if the Pod sandbox restarts.

The strong answer covers order, failure handling, debugging and a real use, and it mentions idempotency, which shows production experience.

---

## 10. Try This Today

This takes about 20 minutes on a laptop with Docker and costs nothing.

- **Create a cluster:** install kind and run `kind create cluster --name lab`.
- **Write a Pod:** with one init container using `busybox:1.36` that runs `sh -c 'until nslookup redis; do sleep 2; done'` and an app container running `redis:7`. Apply it before any Service named redis exists.
- **Watch it wait:** `kubectl get pod -w` shows `Init:0/1`, and `kubectl logs POD -c INIT_NAME` shows the failed lookups.
- **Unblock it:** create the Service with `kubectl create service clusterip redis --tcp=6379:6379` and watch the Pod move to Running.
- **Break it:** change the init command to `exit 1` and watch `Init:CrashLoopBackOff` appear.

---

## 11. Key Takeaways

- Init containers run before app containers, one at a time, and each must exit 0.
- Under a Deployment, a failing init container retries with backoff and shows Init:CrashLoopBackOff.
- Use them to wait for dependencies, prepare files in an emptyDir and keep tools out of the app image.
- They cannot have probes or lifecycle hooks, and their logs need `kubectl logs -c`.
- Keep them idempotent and give every wait loop a limit.
- Next up is **Sidecar Containers**, which covers helpers that start with the app and keep running beside it for the whole life of the Pod.
