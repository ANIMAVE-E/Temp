# Pod replicas

*OpenShift › High Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pod-replicas

Samar was the only DevOps engineer at an edtech company in Noida that ran board exam practice tests and published mock test results. The `results-api` service ran on the company's OpenShift cluster as a single pod, `replicas: 1`, because on normal days it handled barely 20 requests a second. Nobody had changed that number since the first deploy two years earlier.

On result day the scores went live at 10 AM and around 60,000 students opened the page in the first ten minutes. The one pod hit its 1 GiB memory limit at 10:03 and was `OOMKilled`. Its restart took about 70 seconds, because the Java app had to start and warm its cache before the readiness check passed. Then it was killed again, and again. For 25 minutes students saw 503 errors, parents flooded the support line and the result day hashtag trended for the wrong reason. The cluster had six healthy workers with plenty of free memory. The app simply had one copy, and one copy is a single point of failure.

![Map of this topic. A black header node reads Pod replicas and points to six parts. What replicas are, identical copies of a pod. Traffic to replicas, Service and readiness. Setting the count, YAML and oc scale. When a replica dies, the ReplicaSet replaces it. Rollouts and HPA, who owns the count. Interview questions, what they really ask.](../images/openshift-pod-replicas/1796029484703-144152859.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Replicas Are

> 💡 **In one line**
> 
> Pod replicas are identical copies of the same pod, created from one template by a Deployment through its ReplicaSet, so that traffic is shared between them and the app keeps serving when one copy crashes, is evicted or is being updated.

You almost never create pods by hand in OpenShift. You create a **Deployment** and set `spec.replicas`. The Deployment creates a **ReplicaSet**, and the ReplicaSet controller keeps comparing two numbers: how many pods you asked for and how many are running. If the numbers differ, it creates or deletes pods until they match.

Older OpenShift projects may use a `DeploymentConfig`, which has its own `replicas` field and creates ReplicationControllers. DeploymentConfigs are deprecated since OpenShift 4.14, so new work should use Deployments. The idea of replicas is the same in both.

- **Availability:** if one replica dies, the others keep answering while a replacement starts.
- **Capacity:** requests are spread, so each replica handles only part of the load.
- **Safe changes:** rolling updates and node drains replace replicas one by one instead of all at once.

---

## 2. How Traffic Reaches the Replicas

Replicas only help if traffic is spread across them, and only to the ones that are ready.

![Request path in two rows. First row: a Route for results.example.in, shown in black, goes to the router pods, which run HAProxy in OpenShift, and then to the Service named results-api. Second row: the EndpointSlice, highlighted in yellow, lists ready pod IPs only. It sends requests to 3 ready replicas that share the requests, and skips 1 starting replica, shown in grey, until it is ready.](../images/openshift-pod-replicas/1796029485389-534492437.png)

*Only replicas that pass their readiness probe receive traffic.*

- **Route and router:** the OpenShift router, based on HAProxy, receives outside traffic and sends it to the pods behind the Service.
- **Service:** a stable name and virtual IP that picks pods by label, here `app: results-api`.
- **EndpointSlice:** the live list of pod IPs behind the Service. A pod is listed as ready only while its readiness probe passes.

This is why a **readiness probe** matters as much as the replica count. Without one, a replica that is still starting gets traffic straight away, and users see errors even though you have several copies.

---

## 3. Setting the Replica Count

Here is the Deployment Samar wrote after result day. It is a normal production setup, not a special HA feature.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
  namespace: exams
spec:
  replicas: 4
  selector:
    matchLabels:
      app: results-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: results-api
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: kubernetes.io/hostname
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app: results-api
      containers:
        - name: results-api
          image: quay.io/examprep/results-api:3.2.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /health/ready
              port: 8080
            periodSeconds: 5
            failureThreshold: 3
          livenessProbe:
            httpGet:
              path: /health/live
              port: 8080
            initialDelaySeconds: 60
            periodSeconds: 10
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
            limits:
              memory: 1536Mi
```

*Four replicas, spread over nodes, with probes and a rollout that never drops below four ready pods.*

- **replicas: 4:** the desired number of copies. The ReplicaSet keeps exactly this many.
- **topologySpreadConstraints:** asks the scheduler to put the replicas on different nodes, so one node failure does not take several at once.
- **readinessProbe:** keeps a replica out of the Service until `/health/ready` answers.
- **livenessProbe:** restarts a replica that is stuck. The 60 second delay stops it killing a slow starting Java app.

#### Scaling and checking from the command line

```bash
oc scale deployment/results-api --replicas=6 -n exams
oc get deployment results-api -n exams
oc get pods -l app=results-api -n exams -o wide
oc get endpointslices -l kubernetes.io/service-name=results-api -n exams
```

*Scale to six, then check the Deployment, where each pod landed and which IPs the Service is using.*

On an OpenShift 4.20 cluster the output looks like this a minute later; your names and IPs will differ.

```plaintext
deployment.apps/results-api scaled

NAME          READY   UP-TO-DATE   AVAILABLE   AGE
results-api   6/6     6            6           41d

NAME                           READY   STATUS    RESTARTS   AGE   IP             NODE
results-api-7c9f6d8b54-2kxqp   1/1     Running   0          3d    10.128.2.41    worker-0
results-api-7c9f6d8b54-8wmvt   1/1     Running   0          3d    10.129.2.17    worker-1
results-api-7c9f6d8b54-dj4fz   1/1     Running   0          3d    10.130.0.52    worker-2
results-api-7c9f6d8b54-hq7ln   1/1     Running   0          3d    10.131.0.23    worker-3
results-api-7c9f6d8b54-r5tbx   1/1     Running   0          58s   10.128.4.19    worker-4
results-api-7c9f6d8b54-zp2mc   1/1     Running   0          58s   10.129.4.33    worker-5

NAME                ADDRESSTYPE   PORTS   ENDPOINTS                                            AGE
results-api-x8f2k   IPv4          8080    10.128.2.41,10.129.2.17,10.130.0.52 + 3 more...      41d
```

> **Note**
> 
> `oc scale` is a quick, temporary change. If the Deployment is managed from Git by Argo CD or OpenShift GitOps, the next sync puts the old number back. Change the replica count in Git for anything permanent.

---

## 4. When a Replica Dies

This is the self healing loop that would have saved Samar's morning, as long as there is more than one replica.

![Self healing in two rows. First row: a replica is lost because its node failed. It drops out of the endpoints, so no traffic is sent to it. The ReplicaSet notices 3 running and 4 wanted, highlighted in yellow. Second row: a new pod is created and scheduled on a node. Its readiness probe passes once the app is warmed up. The Deployment is back to 4 ready replicas at full capacity, shown in black.](../images/openshift-pod-replicas/1796029486256-492514350.png)

*The other replicas carry the load while the failed one is replaced.*

Strictly, an OOMKilled container is restarted in the same pod by the kubelet, while a pod that is deleted or evicted is replaced by the ReplicaSet with a new pod. Either way, the Service stops sending traffic to it as soon as readiness fails, and the other replicas keep answering.

Replicas only protect you if the app is **stateless**. If a user's login session or uploaded file lives in the memory or disk of one pod, that data vanishes when the pod does. Samar's team moved sessions to Redis and uploads to object storage before raising the count.

---

## 5. Rolling Updates and Autoscaling

Replicas also decide how safely you can ship a new version. A rolling update creates new pods and removes old ones in steps controlled by two fields.

| Setting | Default | What it means | With replicas: 4 |
|---|---|---|---|
| maxSurge | 25% | Extra pods allowed above the replica count during a rollout | Works out to 1 extra pod |
| maxUnavailable | 25% | Pods allowed to be unready during a rollout | Works out to 1 pod; Samar set 0 |
| minReadySeconds | 0 | How long a new pod must stay ready before it counts | Raise it for apps that fail after startup |

Load on result day is not flat, so a fixed number is not enough either. A **HorizontalPodAutoscaler** (HPA) changes the replica count based on CPU or memory use compared with the pod's requests.

```bash
oc autoscale deployment/results-api --min=4 --max=12 --cpu-percent=70 -n exams
oc get hpa -n exams
```

*Keep at least 4 replicas, allow up to 12, and aim for 70% of the requested CPU.*

```plaintext
horizontalpodautoscaler.autoscaling/results-api autoscaled

NAME          REFERENCE                TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
results-api   Deployment/results-api   cpu: 38%/70%   4         12        4          2m
```

> 💡 **Who owns the number?**
> 
> Once an HPA targets a Deployment, the HPA owns the replica count. If Git also sets replicas, every sync fights the autoscaler. Remove replicas from the managed manifest, or tell the GitOps tool to ignore that field, and let minReplicas be your floor.

---

## 6. How Many Replicas Is Enough?

| Kind of workload | Sensible replicas | Why |
|---|---|---|
| Dev or test app | 1 | Cheap, and short outages are fine |
| Any production web app or API | At least 2 | One can fail or be drained while the other serves |
| Critical app on a multi zone cluster | 3 or more, spread across zones | Survives a whole zone failing |
| Spiky traffic | HPA with a min of 2 to 4 | Floor for safety, ceiling for peaks |
| Databases and stateful apps | StatefulSet or an operator | Copies are not interchangeable and need replication |
| Jobs that must run once | 1 with leader election | Two copies would do the same work twice |

---

## 7. Common Myths

**✅ Pros**

- Reality: more replicas help only if they are spread over nodes and have readiness probes.
- Reality: a crashing pod is restarted, but users still see errors while it restarts.
- Reality: replicas need a stateless app; sessions and files must live outside the pod.
- Reality: with an HPA, the autoscaler owns the count and Git should not fight it.

**❌ Cons**

- Myth: setting replicas to 5 automatically makes an app highly available.
- Myth: OpenShift restarts failed pods, so one replica is enough.
- Myth: any app can be scaled just by raising the number.
- Myth: you can set replicas in Git and use an HPA at the same time.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| replicas: 1 in production | Every crash, drain or rollout is an outage | Run at least 2, spread across nodes |
| No readiness probe | Starting replicas get traffic and return errors | Add a readiness probe on a real health path |
| All replicas on one node | One node failure takes every copy | Use topology spread or pod anti affinity |
| Sessions kept in pod memory | Users are logged out when a replica changes | Store sessions in Redis or a database |
| oc scale on a GitOps app | The next sync reverts the change | Change the count in Git or use an HPA |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What keeps the replica count correct? | Deployment creates a ReplicaSet; its controller matches desired and actual pods |
| How does traffic avoid a starting replica? | Readiness probe, EndpointSlice lists only ready pods |
| Why can replicas: 1 survive a rollout? | maxSurge rounds up to 1 and maxUnavailable rounds down to 0 |
| When should you not just add replicas? | Stateful apps, local sessions or files, run once jobs |
| How do HPA and GitOps work together? | HPA owns the count; drop replicas from Git or ignore the field |

#### A weak answer and a strong one

> I would increase the replicas so the app is highly available.

> I run at least three replicas from a Deployment, spread across nodes and zones with topology spread constraints, with a readiness probe so only warm pods get traffic. The app is stateless, with sessions in Redis. An HPA keeps a floor of four and scales on CPU, and the replica count is left out of Git so Argo CD does not fight it. On a result day launch that turned a 25 minute outage into zero downtime.

The strong answer connects the count to spread, readiness, state and ownership, then backs it with a real result.

---

## 10. Samar's Next Result Day

1. Moved sessions to Redis and checked that any replica could answer any request.
2. Added readiness and liveness probes and raised the memory limit to 1.5 GiB after load testing.
3. Set four replicas spread across nodes, with `maxUnavailable: 0` for rollouts.
4. Added an HPA from 4 to 12 replicas at 70% CPU and removed `replicas` from the Git manifest.
5. Ran a load test at 2,000 requests a second the week before and watched it scale to 9 replicas.

On the next result day traffic peaked at about 1,700 requests a second. The HPA scaled to ten replicas by 10:04. One replica was OOMKilled at 10:06 after a bad cached query, and nobody outside the team noticed, because nine others were serving while it restarted. Support tickets that morning: four, all about forgotten passwords.

---

## 11. Try This Today

The free Red Hat Developer Sandbox gives you an OpenShift project for 30 days, which is enough for all of this.

- **Deploy:** create a Deployment from any small web image with `replicas: 1` and expose it with a Service and Route.
- **Break it:** delete the pod with `oc delete pod` while running `curl` in a loop, and count the failed requests.
- **Fix it:** run `oc scale deployment/<name> --replicas=3`, add a readiness probe and repeat the test.
- **Watch it heal:** in a second terminal run `oc get pods -w` and see the ReplicaSet create the replacement.

---

## 12. Key Takeaways

- A Deployment's ReplicaSet keeps the running pod count equal to spec.replicas.
- Only ready replicas are listed in the EndpointSlice, so readiness probes are part of availability.
- Run at least two replicas in production, spread across nodes, and three or more across zones for critical apps.
- Replicas need a stateless app; keep sessions and files outside the pod.
- With an HPA, the autoscaler owns the count; do not also set it in Git.
- Next up is **Pod disruption budgets**, which make sure node drains and cluster updates never take too many of your replicas down at once.
