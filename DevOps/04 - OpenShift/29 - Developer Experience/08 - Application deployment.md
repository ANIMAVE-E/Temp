# Application deployment

*OpenShift › Developer Experience*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-application-deployment

Saanvi was a Node.js developer at a healthtech startup in Pune that sold appointment booking software to 140 clinics. The booking API ran on an OpenShift cluster the platform team managed, and every developer could deploy into their own project. Releases went out at 7 PM, right when evening clinics were busiest, because that was when the team finished testing.

Every release took the API down for about four minutes. Around 1,200 receptionists saw a spinning wheel or a 503 page, and the support inbox filled with angry emails. One Thursday a release went out with a broken database driver, and it took Saanvi 25 minutes to work out which image had been running before, because every build was tagged `latest`. In the retro the CTO asked why a new version meant switching the old one off. This lesson is the answer Saanvi found.

![Map of this topic. At the top is Application deployment. Below it are six parts: ways to deploy, through the console, oc or YAML. Rolling updates, releases with no downtime. What gets created, a Deployment, a Service and a Route. Watch and roll back, the oc rollout commands. The Deployment YAML, with probes and resources. And interview questions, what they really ask.](../images/openshift-application-deployment/1796031160026-262317157.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Application Deployment Means on OpenShift

> 💡 **In one line**
> 
> Application deployment on OpenShift means describing the version of your app you want running, usually as a Kubernetes Deployment with a Service and a Route, and letting the platform create the pods, send traffic to healthy ones and replace old versions step by step.

You never log in to a server and copy files. You tell the cluster what you want: this image, three copies, this much memory, this health check, reachable on this HTTPS address. Controllers inside OpenShift keep comparing what is running with what you asked for and fix any difference. If a node dies, the pods come back somewhere else. If you change the image tag, a new version rolls out.

The standard object for this is the Kubernetes **Deployment**. Older OpenShift projects used **DeploymentConfig**, which has been deprecated since OpenShift 4.14. It still works on existing clusters, but new applications should use Deployments, and that is what the console and `oc new-app` create today.

---

## 2. The Ways to Deploy an App

OpenShift gives developers several doors into the same result. All of them end up creating the same kinds of objects.

| Method | How you start it | Good for | Watch out for |
|---|---|---|---|
| Import from Git | Developer console, +Add, Import from Git | First deploy of source code, quick demos | Settings live in the cluster, not in Git |
| Container image | +Add, Container images, or oc new-app --image | Apps already built by your CI | Use a fixed tag, not latest |
| oc new-app | One command in the terminal | Fast experiments and learning | Generated objects need tuning later |
| oc apply -f | YAML files you keep in Git | Real teams and repeatable releases | You own every field, so review them |
| Helm or templates | helm install or oc process | Same app in many projects | Chart values become another thing to manage |
| GitOps | Argo CD in OpenShift GitOps | Many environments and clusters | Needs a separate config repo and discipline |

Most teams start with the console or `oc new-app`, then export what works into YAML and keep it in Git. That is the path Saanvi took.

---

## 3. What Gets Created When You Deploy

A running web app on OpenShift is a small chain of objects. Knowing which one does what is most of the battle when something breaks.

![Two paths that meet at the pods. Request path from top to bottom: users, clinic staff on phones, reach a Route, the HTTPS host on the router. The Route sends traffic to a Service, a stable name on port 8080. The Service sends traffic to three booking-api pods, highlighted in yellow. Control path: the Deployment, the desired state you apply, shown in black, creates a ReplicaSet that keeps three pods running, and the ReplicaSet points to the same pods.](../images/openshift-application-deployment/1796031161019-815140450.png)

*Traffic flows through the Route and Service. The Deployment and ReplicaSet only decide which pods exist.*

- **Deployment:** your desired state: image, replica count, probes, resources and update strategy.
- **ReplicaSet:** created by the Deployment for each version. It keeps the right number of pods alive.
- **Pod:** one running copy of your container, with its own IP address that changes when the pod is replaced.
- **Service:** a stable internal name and IP that load balances across pods whose labels match its selector.
- **Route:** an OpenShift object that gives the Service a public host name through the cluster router, with optional TLS.

---

## 4. Your First Deploy With oc

Saanvi first tried the quick path from the terminal. These outputs come from an OpenShift 4.18 cluster; your host names and IDs will differ.

```bash
oc new-project booking-dev
oc new-app --image=quay.io/clinicbook/booking-api:1.4.2 --name=booking-api
```

*`oc new-app` inspects the image and creates an image stream, a Deployment and, because the image exposes port 8080, a Service.*

```plaintext
--> Found container image 3f9c2d1 (2 days old) from quay.io for "quay.io/clinicbook/booking-api:1.4.2"

    * An image stream tag will be created as "booking-api:1.4.2" that will track this image

--> Creating resources ...
    imagestream.image.openshift.io "booking-api" created
    deployment.apps "booking-api" created
    service "booking-api" created
--> Success
    Application is not exposed. You can expose services to the outside world by executing one or more of the commands below:
     'oc expose service/booking-api'
    Run 'oc status' to view your app.
```

The app runs but nobody outside the cluster can reach it yet. A Route with edge TLS fixes that, so the router handles HTTPS and talks plain HTTP to the pods.

```bash
oc create route edge booking-api --service=booking-api
oc get route booking-api
oc get pods -l deployment=booking-api
```

```plaintext
route.route.openshift.io/booking-api created
NAME          HOST/PORT                                          PATH   SERVICES      PORT       TERMINATION   WILDCARD
booking-api   booking-api-booking-dev.apps.ocp.clinicbook.in            booking-api   8080-tcp   edge          None
NAME                           READY   STATUS    RESTARTS   AGE
booking-api-6d8f7b9c54-k2x7q   1/1     Running   0          48s
```

> **Note**
> 
> OpenShift runs containers under the restricted-v2 security context constraint by default, with a random user ID and no root. If an image only works as root or listens on port 80, it fails here even though it runs fine on a laptop. Build images that run as any user and listen on a port above 1024, such as 8080.

---

## 5. Writing the Deployment YAML Properly

The generated objects work, but they have one replica, no health checks and no resource requests. Saanvi wrote the release version by hand and kept it in the app repository under `deploy/`.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: booking-api
  labels:
    app: booking-api
  annotations:
    kubernetes.io/change-cause: release 1.5.0
spec:
  replicas: 3
  revisionHistoryLimit: 5
  selector:
    matchLabels:
      app: booking-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: booking-api
    spec:
      containers:
        - name: booking-api
          image: quay.io/clinicbook/booking-api:1.5.0
          ports:
            - containerPort: 8080
          envFrom:
            - secretRef:
                name: booking-db
          readinessProbe:
            httpGet:
              path: /healthz/ready
              port: 8080
            initialDelaySeconds: 5
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /healthz/live
              port: 8080
            initialDelaySeconds: 15
            periodSeconds: 10
          resources:
            requests:
              cpu: 100m
              memory: 256Mi
            limits:
              memory: 512Mi
          securityContext:
            allowPrivilegeEscalation: false
            runAsNonRoot: true
            capabilities:
              drop:
                - ALL
            seccompProfile:
              type: RuntimeDefault
```

*deploy/deployment.yaml: three replicas, a careful rolling update, probes, resource requests and a security context that passes restricted-v2.*

- **strategy:** `maxSurge: 1` allows one extra pod during a release and `maxUnavailable: 0` means capacity never drops below three.
- **readinessProbe:** the pod receives traffic only after `/healthz/ready` returns success, for example once the database pool is connected.
- **livenessProbe:** if `/healthz/live` keeps failing, the kubelet restarts the container.
- **resources:** requests help the scheduler place pods; the memory limit stops one leaking pod from hurting its neighbours.
- **envFrom:** database settings come from the `booking-db` Secret, so the same image runs in every environment.
- **change-cause:** this annotation shows up in rollout history, so everyone can see which release each revision was.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: booking-api
spec:
  selector:
    app: booking-api
  ports:
    - name: http
      port: 8080
      targetPort: 8080
---
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: booking-api
spec:
  to:
    kind: Service
    name: booking-api
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*deploy/service-route.yaml: the Service selects pods by label and the Route publishes it over HTTPS, redirecting plain HTTP.*

A Deployment selector cannot be changed after creation, so Saanvi deleted the experiment with `oc delete project booking-dev` and applied the files into a fresh staging project.

```bash
oc new-project booking-staging
oc apply -f deploy/
oc rollout status deployment/booking-api
```

```plaintext
deployment.apps/booking-api created
service/booking-api created
route.route.openshift.io/booking-api created
Waiting for deployment "booking-api" rollout to finish: 0 of 3 updated replicas are available...
Waiting for deployment "booking-api" rollout to finish: 1 of 3 updated replicas are available...
Waiting for deployment "booking-api" rollout to finish: 2 of 3 updated replicas are available...
deployment "booking-api" successfully rolled out
```

---

## 6. Rolling Updates, Watching and Rollback

Saanvi's old setup used the **Recreate** strategy and had no readiness probe. Recreate stops every old pod before starting new ones, which is exactly the four minute outage the clinics saw. A **RollingUpdate** swaps pods one at a time and uses the readiness probe as the gate.

![Rolling update flow from top to bottom. A new image tag is set with oc set image or apply, shown in black. A new ReplicaSet starts one new pod. Decision in yellow: does the readiness probe pass? If yes, the pod gets traffic and one old pod is removed, then the cycle repeats until done, with 3 new pods and 0 old, shown in black. If no, the rollout waits, shown in grey, and old pods keep serving users.](../images/openshift-application-deployment/1796031167238-965938972.png)

*A failed readiness probe pauses the rollout instead of breaking production.*

|  | RollingUpdate | Recreate |
|---|---|---|
| Downtime | None when probes and capacity are right | Yes, from old pods stopping to new pods ready |
| Old and new versions together | Yes, for a short time | Never |
| Extra capacity needed | Up to maxSurge pods | None |
| Use it for | Stateless web apps and APIs | Apps that cannot run two versions at once, such as a single writer to a volume |
| Default for Deployment | Yes, 25% surge and 25% unavailable | No, set it explicitly |

Because old and new pods serve traffic together for a minute, database changes must be backward compatible. Add a column in one release and start using it in the next, never rename it in one step.

#### Updating, watching and rolling back

Day to day releases need only a handful of commands. Here Saanvi ships 1.5.1 and checks the history.

```bash
oc set image deployment/booking-api booking-api=quay.io/clinicbook/booking-api:1.5.1
oc annotate deployment/booking-api kubernetes.io/change-cause="release 1.5.1" --overwrite
oc rollout status deployment/booking-api --timeout=5m
oc rollout history deployment/booking-api
```

*`oc set image` takes the container name, then the new image. The timeout makes a stuck rollout fail a script instead of hanging.*

```plaintext
deployment.apps/booking-api image updated
deployment.apps/booking-api annotated
deployment "booking-api" successfully rolled out
deployment.apps/booking-api
REVISION  CHANGE-CAUSE
1         release 1.5.0
2         release 1.5.1
```

If 1.5.1 misbehaves after it is live, going back is one command. You can also pick a specific revision.

```bash
oc rollout undo deployment/booking-api
oc rollout undo deployment/booking-api --to-revision=1
```

```plaintext
deployment.apps/booking-api rolled back
```

- **oc rollout pause and resume:** stop a Deployment from rolling out while you change several fields, then release them together.
- **oc rollout restart:** replaces every pod with the same spec, useful after a Secret changes.
- **oc set env:** adds or changes environment variables and triggers a rollout, for example `oc set env deployment/booking-api LOG_LEVEL=debug`.
- **oc describe deployment:** shows conditions such as ProgressDeadlineExceeded when a rollout is stuck.

---

## 7. Saanvi's Release, Done Properly

Two weeks later the team shipped version 1.6.0 at 7 PM on a Thursday, during peak clinic hours, on purpose.

1. **Build once, tag clearly:** CI pushed `booking-api:1.6.0` to Quay; nobody used `latest` again.
2. **Change Git first:** the image tag and change-cause in `deploy/deployment.yaml` were updated in a pull request and reviewed.
3. **Apply and watch:** `oc apply -f deploy/` then `oc rollout status --timeout=5m`.
4. **Let probes protect users:** one new pod failed readiness because a config key was missing, and the rollout simply waited while the three old pods kept serving.
5. **Fix or roll back:** Saanvi ran `oc rollout undo`, fixed the Secret, and reapplied ten minutes later.
6. **Confirm:** `oc get pods` showed three Running pods on the new ReplicaSet and the error rate stayed flat.

> 💡 **What changed**
> 
> The app was the same and the cluster was the same. What changed was letting the Deployment do the work: a rolling strategy with no lost capacity, a readiness probe as the gate, clear image tags and a history that makes rollback one command. Zero receptionists saw an error that evening.

---

## 8. Common Myths

**✅ Pros**

- Reality: a RollingUpdate with a readiness probe and maxUnavailable 0 ships during peak hours with no downtime.
- Reality: DeploymentConfig is deprecated since 4.14; use Deployment for new apps.
- Reality: the console and YAML create the same objects, so you can start in one and move to the other.
- Reality: rollback reuses an old ReplicaSet, so it takes seconds, not a rebuild.

**❌ Cons**

- Myth: releases must happen at midnight to avoid hurting users.
- Myth: OpenShift apps need DeploymentConfig to work properly.
- Myth: deploying from the console locks you out of GitOps later.
- Myth: rolling back means rebuilding the old image from source.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the latest tag | You cannot tell which code is running or roll back cleanly | Tag every build with a version or commit SHA |
| No readiness probe | Pods get traffic before the app is ready, so users see errors | Add a readiness endpoint that checks real dependencies |
| Liveness probe pointing at the database | A slow database restarts every pod at once | Keep liveness simple; check dependencies in readiness |
| Image that needs root | Pods crash with permission errors under restricted-v2 | Run as any user and listen on 8080 |
| Breaking database changes in one release | Old pods fail while both versions run | Make changes backward compatible across two releases |

---

## 10. Interview Questions on This Topic

OpenShift and Kubernetes interviews almost always include a deployment question, often framed as a production story.

| Question | What a strong answer includes |
|---|---|
| Deployment vs DeploymentConfig? | DeploymentConfig is OpenShift specific and deprecated since 4.14; Deployment is standard Kubernetes |
| How do you get zero downtime releases? | RollingUpdate, maxUnavailable 0, readiness probes, enough replicas, compatible DB changes |
| Route vs Service? | Service is internal load balancing; Route exposes it through the router with a host and TLS |
| A rollout is stuck. What do you check? | oc rollout status, oc describe deployment, pod events, readiness probe failures, image pull errors |
| How do you roll back? | oc rollout undo, optionally --to-revision, then fix forward through Git |

#### A weak answer and a strong one

> I deploy using oc new-app and if there is a problem I delete the pods and deploy again.

> For new apps I use a Deployment kept in Git, with a Service and an edge TLS Route. The strategy is RollingUpdate with maxSurge 1 and maxUnavailable 0, and a readiness probe gates traffic. Images are tagged by version, change-cause shows up in rollout history, and if a release misbehaves I run oc rollout undo. At my last job this let us ship during peak hours with no 503s.

The strong answer names the objects, explains why the release is safe and ends with a real result.

---

## 11. Try This Today

You can practise all of this for free in about 30 minutes.

- **Get a cluster:** sign up for the free Red Hat Developer Sandbox, or run OpenShift Local on a laptop with at least 16 GB of RAM.
- **Deploy:** run `oc new-app --image=quay.io/openshift/origin-hello-openshift --name=hello` and expose it with `oc create route edge hello --service=hello --port=8080`.
- **Scale and update:** run `oc scale deployment/hello --replicas=3`, then change an environment variable with `oc set env deployment/hello RESPONSE=v2` and watch `oc rollout status`.
- **Roll back:** check `oc rollout history deployment/hello`, run `oc rollout undo` and confirm the pods were replaced.

---

## 12. Key Takeaways

- Deploying on OpenShift means declaring a Deployment, Service and Route and letting controllers do the work.
- Use Deployment for new apps; DeploymentConfig is deprecated since OpenShift 4.14.
- RollingUpdate with maxUnavailable 0 and a real readiness probe gives releases with no downtime.
- Tag images by version and record change-cause so rollback is one oc rollout undo away.
- Images must run as a non root user on a port above 1024 to pass restricted-v2.
- Next up is **Developer Sandbox**, which gives you a free OpenShift project in the cloud to practise every command from this lesson.
