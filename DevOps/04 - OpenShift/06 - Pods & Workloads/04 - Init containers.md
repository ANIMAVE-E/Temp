# Init containers

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-init-containers

Manav ran the platform for an edtech company in Hyderabad that published exam results for coaching centres. The results API ran on OpenShift with 8 replicas, and every release went out at 6 PM, right when students were refreshing the page. The entrypoint script of the app started with `sleep 60`, a hack someone had added two years earlier "so the database is ready". It also copied a 300 MB question bank from a bundled folder and ran database migrations, all before the web server opened port 8080.

A rollout of 8 pods took 9 minutes. On a bad day it was worse: the database was still failing over, 60 seconds was not enough, the app crashed, and the kubelet backed off before trying again. One release in November produced 1,200 failed requests in the first 3 minutes, and three replicas ran the same migration at once and fought over a table lock. Manav knew there had to be a cleaner way to say "do these steps first, in this order, and only then start the app".

That cleaner way is the init container. This lesson shows how they run, how to write them, how they fail, and the OpenShift specific rules that trip people up.

![Map of this topic. A black header node reads Init containers and points to a dashed box with six parts. Yellow: what they are, setup before the app, and failures and status, such as Init:0/2 and Init:Error. White: run order, one by one with exit 0, and OpenShift rules, SCC and resources. White: writing the YAML, wait, copy and share. Grey: interview questions, what they really ask.](../images/openshift-init-containers/1796026716721-558943895.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Init Container Is

> 💡 **In one line**
> 
> An init container is a container in the pod spec under `initContainers` that runs to completion before any app container starts. Init containers run one at a time, in order, and each must exit with code 0.

You declare them in the same pod template as your app, so they share the pod's network, its volumes and its service account. The difference is their job. An app container is meant to run for a long time. An init container does one setup task and exits.

Typical tasks are waiting for a dependency, downloading or copying files into a shared volume, rendering a config file, or checking that a required Secret has the right keys. Because each one is a separate image, the setup tools never need to live inside your app image.

- **Separate images:** a wait script can use a tiny UBI minimal image while the app stays slim.
- **Strict order:** the second init container does not start until the first has exited 0.
- **Gate for the app:** no app container starts until every init container has succeeded.

---

## 2. How They Run, Step by Step

![Start sequence in two rows. First row, left to right: pod scheduled with volumes mounted, then Init 1 wait-for-db which exits 0 when the port opens, then Init 2 copy-content which fills the emptyDir, both yellow. Second row: the app container starts and reads the shared files, then pod Ready in black, which means it gets traffic.](../images/openshift-init-containers/1796026717601-712276187.png)

*Init containers form a queue in front of the app. Nothing behind them starts until each one exits cleanly.*

1. The scheduler places the pod on a node and the kubelet sets up the network and volumes.
2. The kubelet starts the first init container and waits for it to exit.
3. Exit code 0 means move on. The next init container starts.
4. When the last init container succeeds, the `Initialized` condition becomes True.
5. All app containers start together, and the pod becomes Ready once their readiness probes pass.

The pod phase stays **Pending** for this whole time. A pod running its init containers is not Running yet, which matters for anyone reading phases in a monitoring script.

> **Note**
> 
> Init containers run again whenever the pod itself restarts, for example after a node reboot. A plain app container restart does not re-run them. Write every init container so that running it twice is harmless.

---

## 3. Writing the YAML

Here is the Deployment Manav ended up with. It was checked with `kubeconform -strict` and yamllint.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
  namespace: exams
spec:
  replicas: 8
  selector:
    matchLabels:
      app: results-api
  template:
    metadata:
      labels:
        app: results-api
    spec:
      initContainers:
        - name: wait-for-db
          image: registry.access.redhat.com/ubi9/ubi-minimal:9.6
          command:
            - bash
            - -c
            - |
              until timeout 2 bash -c '</dev/tcp/postgres/5432'; do
                echo "waiting for postgres:5432"
                sleep 2
              done
              echo "postgres is reachable"
          resources:
            requests:
              cpu: 10m
              memory: 16Mi
        - name: copy-content
          image: image-registry.openshift-image-registry.svc:5000/exams/exam-content:2026.11
          command: ["cp", "-r", "/content/.", "/data/"]
          volumeMounts:
            - name: content
              mountPath: /data
          resources:
            requests:
              cpu: 50m
              memory: 64Mi
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/exams/results-api:3.8
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
          volumeMounts:
            - name: content
              mountPath: /app/content
              readOnly: true
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 1Gi
      volumes:
        - name: content
          emptyDir: {}
```

*Two init containers in front of one app container, sharing an emptyDir volume.*

- **wait-for-db:** loops until a TCP connection to the `postgres` Service on port 5432 opens. It uses bash's `/dev/tcp` so the UBI minimal image needs no extra tools, and `timeout 2` stops each attempt from hanging.
- **copy-content:** uses an image that only holds the question bank and copies it into the volume. Updating content no longer means rebuilding the app.
- **emptyDir:** a scratch volume created with the pod. The init container writes to it and the app mounts it read only at `/app/content`.
- **resources:** init containers get their own requests. They matter for scheduling, as section 6 explains.

Migrations are missing on purpose. With 8 replicas, an init container would run them 8 times at once, which is exactly the lock fight Manav saw. They moved to a one time Job that the pipeline runs before the rollout:

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: results-migrate-3-8
  namespace: exams
spec:
  backoffLimit: 1
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: migrate
          image: image-registry.openshift-image-registry.svc:5000/exams/results-api:3.8
          command: ["./migrate.sh"]
```

---

## 4. Watching Init Containers Work

Apply the Deployment and watch one pod start. This output is from an OpenShift 4 cluster; names and timings will differ.

```bash
oc apply -f results-api.yaml
oc get pods -n exams -l app=results-api -w
```

```plaintext
NAME                          READY   STATUS            RESTARTS   AGE
results-api-5c8d7b9f6-k2v8p   0/1     Init:0/2          0          3s
results-api-5c8d7b9f6-k2v8p   0/1     Init:1/2          0          9s
results-api-5c8d7b9f6-k2v8p   0/1     PodInitializing   0          14s
results-api-5c8d7b9f6-k2v8p   0/1     Running           0          16s
results-api-5c8d7b9f6-k2v8p   1/1     Running           0          22s
```

`Init:0/2` means zero of two init containers have finished. `PodInitializing` means all of them are done and the app container is being started. Each init container has its own logs, which you read with `-c`:

```bash
oc logs results-api-5c8d7b9f6-k2v8p -n exams -c wait-for-db
```

```plaintext
waiting for postgres:5432
waiting for postgres:5432
waiting for postgres:5432
postgres is reachable
```

`oc describe pod` lists init containers in their own section above the app containers, with the state and exit code of each:

```plaintext
Init Containers:
  wait-for-db:
    State:          Terminated
      Reason:       Completed
      Exit Code:    0
  copy-content:
    State:          Terminated
      Reason:       Completed
      Exit Code:    0
```

---

## 5. When an Init Container Fails

![Failure decision. A black node, init container exits, splits two ways. Exit code 0 means the next init container or the app starts. Non zero exit, highlighted yellow, means app containers never start. From there, restartPolicy Always means the kubelet retries with back off, and restartPolicy Never, in grey, means the pod ends Failed.](../images/openshift-init-containers/1796026718307-300871903.png)

*A failing init container blocks the whole pod. What happens next depends on the pod's restartPolicy.*

Deployments always use `restartPolicy: Always`, so a failing init container is retried with the same exponential back off as a crashing app, up to 5 minutes between tries. The STATUS column tells you exactly where you are stuck:

| STATUS you see | What it means | First command to run |
|---|---|---|
| Init:0/2 | The first init container is still running | oc logs pod -c first-init-name |
| Init:Error | An init container exited non zero | oc logs pod -c name, check the exit code |
| Init:CrashLoopBackOff | It failed repeatedly and the kubelet is backing off | oc logs pod -c name --previous |
| Init:ImagePullBackOff | The init image cannot be pulled | oc describe pod, check image name and pull secret |
| PodInitializing | All init containers done, app starting | Wait, or check app container events |

A wait loop with no limit can hold a pod at `Init:0/2` forever, which looks like a hang rather than an error. In production, Manav later added a counter so the loop exits 1 after 5 minutes, turning a silent hang into a visible `Init:Error`.

---

## 6. OpenShift Rules: SCC and Resources

Init containers obey the same security rules as app containers. On OpenShift, a normal project gets the `restricted-v2` SCC, which runs every container as a random non root UID from the namespace range and drops all capabilities.

- **No chown or chmod as root:** the classic Kubernetes pattern of an init container running `chown -R 1000:1000 /data` fails here. Let OpenShift set `fsGroup` on the volume instead.
- **No privileged setup:** an init container asking for `privileged: true` to set sysctls is rejected at admission, so the pod is never created. Look for `FailedCreate` events on the ReplicaSet, not on a pod.
- **No probes:** regular init containers cannot have liveness, readiness or startup probes, or lifecycle hooks. They are judged only by their exit code.

Scheduling uses an effective request for the pod. Because init containers run one at a time, only the largest one counts:

| Example | Init requests | App requests (sum) | Pod effective CPU request |
|---|---|---|---|
| Manav's pod | 10m and 50m, so 50m | 250m | 250m, the app is larger |
| Heavy data loader | 1500m | 250m | 1500m, the init container wins |
| Many small inits | 100m each, five of them | 500m | 500m, inits are not added up |

> 💡 **Why the largest init counts**
> 
> Init containers never run at the same time as each other or as the app. The scheduler only needs room for the biggest single step, so a heavy init container can make an otherwise small pod hard to place.

---

## 7. Manav's Rollout, Replayed Properly

With the new design, the 6 PM release looked very different. Here is the order Manav's pipeline follows now:

1. **Run migrations once:** `oc apply -f migrate-job.yaml`, then `oc wait --for=condition=complete job/results-migrate-3-8 -n exams --timeout=300s`.
2. **Roll out the app:** `oc set image deployment/results-api api=image-registry.openshift-image-registry.svc:5000/exams/results-api:3.8 -n exams`.
3. **Let init containers gate each pod:** wait-for-db returns in seconds when the database is healthy and holds the pod safely when it is not.
4. **Watch:** `oc rollout status deployment/results-api -n exams` until it reports success.

The `sleep 60` is gone, the app image is 300 MB smaller, and no replica ever starts before the database answers. A rollout of 8 pods now takes about 2 minutes, and the next database failover during a release caused zero failed requests because new pods simply waited at `Init:0/2` while old ones kept serving.

---

## 8. Common Myths

**✅ Pros**

- Reality: init containers run strictly one after another, never in parallel.
- Reality: they rerun when the pod restarts, so they must be safe to repeat.
- Reality: on OpenShift they run under the same SCC as the app, usually without root.
- Reality: a one time task for the whole app, like a migration, belongs in a Job.

**❌ Cons**

- Myth: all init containers start together to save time.
- Myth: init containers run exactly once in the life of a Deployment.
- Myth: init containers can run as root because they finish quickly.
- Myth: init containers are the right place for database migrations.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Migrations in an init container | Every replica runs them at once and fights for locks | Run migrations in a Job before the rollout |
| Endless wait loop | Pod sits at Init:0/2 with no error | Exit 1 after a time limit |
| chown as root in an init container | Permission denied under restricted-v2 | Rely on fsGroup for volume permissions |
| Huge requests on a short init step | The pod cannot be scheduled on smaller nodes | Size init requests for the task |
| Reading only app logs | The real error sits in the init container | Use oc logs pod -c init-name |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an init container? | Runs before app containers, one by one, each must exit 0 |
| What happens when one fails? | App never starts; retry with back off under Always, Failed under Never |
| How do they share data with the app? | Shared volumes such as emptyDir |
| How are resources calculated? | Highest init request versus sum of app requests, the larger wins |
| Init container or Job for migrations? | Job, so it runs once instead of once per replica |

#### A weak answer and a strong one

> Init containers are containers that start first. We use them for setup things.

> Init containers run sequentially before the app containers, and each must exit 0 or the app never starts. They share the pod's volumes, so I use them to wait for a database or copy files into an emptyDir. They rerun on pod restart, so I keep them idempotent, and I keep migrations in a Job because an init container would run them once per replica. On OpenShift they run under restricted-v2 too, so no chown as root.

The strong answer covers order, failure, data sharing and one OpenShift detail, and shows a judgement call about migrations.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local on your laptop.

- **Deploy:** apply the Deployment from section 3 with the copy-content step and the volume removed, the app image swapped for `registry.access.redhat.com/ubi9/httpd-24` and the readiness probe deleted. wait-for-db still points at a Service named `postgres` that does not exist yet.
- **Observe:** run `oc get pods -w` and see the pod sit at `Init:0/1`. Read the loop with `oc logs pod-name -c wait-for-db`.
- **Unblock:** create a database, for example with `oc new-app postgresql-ephemeral` if your cluster has the sample templates. Its Service is named `postgresql`, so update the host in the init command and watch the pod move to Running.
- **Break it:** change the init command to `exit 1` and watch `Init:Error` turn into `Init:CrashLoopBackOff`.

---

## 12. Key Takeaways

- Init containers run before app containers, one at a time, and each must exit 0.
- They share the pod's volumes and network, so emptyDir is the usual way to hand files to the app.
- A failing init container blocks the app; Init:Error and Init:CrashLoopBackOff tell you where to look.
- They rerun when the pod restarts, so make them idempotent, and keep migrations in a Job.
- On OpenShift they run under restricted-v2, and the largest init request counts toward scheduling.
- Next up is **Sidecar containers**, which run alongside the app for the whole life of the pod instead of finishing before it starts.
