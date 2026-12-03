# Cloud-native development

*OpenShift › Developer Experience*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cloud-native-development

Yuvan was a backend engineer at a parcel delivery startup in Pune. The tracking service was a Spring Boot app on four virtual machines. Releases happened every second Friday at 11 PM, needed a 3 hour downtime window, and a senior engineer copied JAR files over SSH by hand. When the Diwali sale pushed traffic to six times normal, ordering two new VMs took the infra team two days, and around 40,000 customers saw a spinning tracking page.

So the team moved to OpenShift. Yuvan wrapped the same JAR in a container, pushed it and celebrated. Within a week the cracks showed. Customer photo uploads vanished whenever a pod restarted, because they were saved to local disk. Every rollout threw about 300 HTTP 502 errors. The database password was baked into the image, so changing it meant a rebuild. A colleague said it plainly: "We did not build a cloud native app. We built a VM app and put it in a box."

That sentence is the heart of this topic. Running on OpenShift does not make an app cloud native. How you design and build it does.

![Map of this topic. A black header node reads Cloud-native development and points to six parts in a dashed box. Top row: What it really means, built for the platform, in yellow; Twelve factor rules, config, logs, stateless; and An OpenShift ready image, UBI, non root, 8080. Bottom row: Probes and shutdown, ready, alive, SIGTERM, in yellow; Scaling out, HPA and many pods; and Interview questions, what they really ask, in grey.](../images/openshift-cloud-native-development/1796030891812-648643952.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud-Native Development Actually Means

> 💡 **In one line**
> 
> Cloud-native development means designing apps as small, stateless, containerised services that read config from the environment, report their own health and can be started, stopped and copied by a platform like OpenShift at any moment without anyone noticing.

The Cloud Native Computing Foundation (CNCF) describes cloud native technology as building scalable apps in dynamic environments using containers, microservices, immutable infrastructure and declarative APIs. In plain words, the platform is in charge. OpenShift decides where a pod runs, kills it during a node upgrade, starts three more when traffic jumps and routes traffic away when a health check fails.

A cloud native app cooperates with all of that. A traditional app fights it, because it assumes the server it started on will still be there tomorrow.

> Treat every pod as disposable. If losing one pod loses data or users, the design is not finished.

---

## 2. Traditional App Versus Cloud-Native App

| Concern | Yuvan's VM app | Cloud-native on OpenShift |
|---|---|---|
| Where config lives | application.properties inside the JAR | ConfigMaps and Secrets injected as env vars |
| Where files go | Local disk of one server | Object storage or a PersistentVolume, never the pod |
| Sessions | In memory on one server | Stateless tokens or a shared cache like Redis |
| Logs | Written to /var/log/app.log | Printed to stdout, collected by the cluster logging stack |
| Scaling | Order a VM, wait two days | Add replicas in seconds, often automatically |
| Releases | 3 hour window, manual copy | Rolling update with probes, no downtime |
| Health | Someone notices the site is down | Startup, readiness and liveness probes |

---

## 3. The Twelve-Factor Rules That Matter Most

The Twelve-Factor App is a set of guidelines written by engineers at Heroku in 2011. It is still the best short checklist for cloud native code. These six factors cause most real problems on OpenShift.

- **Config:** anything that changes between dev, staging and prod (URLs, passwords, feature flags) comes from environment variables, not from the code or the image.
- **Backing services:** databases, caches and queues are attached resources reached by a URL. Swapping one should need a config change, not a code change.
- **Build, release, run:** build an image once, combine it with config to make a release, then run it. The same image moves from staging to prod.
- **Processes:** the app is stateless. Anything that must survive goes to a database, cache or object store.
- **Disposability:** fast startup and graceful shutdown, so the platform can move pods freely.
- **Logs:** write to stdout and stderr as an event stream. Let the platform ship them.

Yuvan's first container broke four of these six. Uploads on local disk broke *processes*, the baked in password broke *config*, log files inside the container broke *logs*, and the 502s on rollout broke *disposability*.

---

## 4. Building an Image OpenShift Is Happy With

OpenShift runs containers under the `restricted-v2` security context constraint by default. Your container gets a random high user ID from the project's range and belongs to the root group (GID 0). It cannot bind to ports below 1024 and cannot run as root. Images built for Docker on a laptop often break here.

```dockerfile
FROM registry.access.redhat.com/ubi9/openjdk-21-runtime:1.21
WORKDIR /deployments
COPY --chown=185:0 target/parcel-api.jar /deployments/app.jar
USER 185
EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75.0", "-jar", "/deployments/app.jar"]
```

*A runtime image built on Red Hat's Universal Base Image (UBI) for Java 21. The JAR is built earlier in CI.*

- **UBI base:** freely redistributable Red Hat images with security updates, a natural fit on OpenShift.
- **--chown=185:0:** the file belongs to group 0, so whatever random UID OpenShift assigns can still read it.
- **USER 185:** the image declares a non root user. OpenShift will override the number, but the image no longer expects root.
- **EXPOSE 8080:** a high port, because the app cannot bind to 80 without root.
- **MaxRAMPercentage=75.0:** the JVM sizes its heap from the container memory limit instead of the node's total RAM.

> **Note**
> 
> If a container works under Docker but fails on OpenShift with "permission denied" on a file or directory, the cause is almost always a path owned by root that the random UID cannot write. Fix the image with group 0 ownership and group write permission, not by asking for the anyuid SCC.

---

## 5. Config, Probes and Graceful Shutdown

Yuvan moved every environment specific value into a ConfigMap, and the database credentials into a Secret named `parcel-api-db`.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: parcel-api-config
data:
  SPRING_PROFILES_ACTIVE: prod
  SERVER_SHUTDOWN: graceful
  SPRING_LIFECYCLE_TIMEOUT_PER_SHUTDOWN_PHASE: 20s
  TRACKING_CACHE_URL: redis://parcel-cache:6379
```

*Spring Boot maps SERVER_SHUTDOWN to server.shutdown, so no code change is needed.*

Then came the Deployment. Read it slowly, because almost every line exists to stop a real failure.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: parcel-api
  labels:
    app: parcel-api
spec:
  selector:
    matchLabels:
      app: parcel-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 1
  template:
    metadata:
      labels:
        app: parcel-api
    spec:
      terminationGracePeriodSeconds: 40
      containers:
        - name: parcel-api
          image: quay.io/swiftparcel/parcel-api:1.4.0
          ports:
            - containerPort: 8080
          envFrom:
            - configMapRef:
                name: parcel-api-config
            - secretRef:
                name: parcel-api-db
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 768Mi
          startupProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            periodSeconds: 5
            failureThreshold: 24
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: 8080
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            periodSeconds: 10
            failureThreshold: 3
          lifecycle:
            preStop:
              exec:
                command: ["sh", "-c", "sleep 5"]
```

*The full Deployment for the tracking API.*

- **No replicas field:** the HPA in the next section owns the replica count, so leaving it out stops every `oc apply` from resetting it.
- **maxUnavailable: 0, maxSurge: 1:** during a rollout OpenShift adds one new pod before removing an old one, so capacity never drops.
- **startupProbe:** gives the JVM up to 2 minutes (24 checks every 5 seconds) to start before liveness checks begin.
- **readinessProbe:** a pod receives traffic only after this passes. A pod that is busy warming its cache stays out of the Service.
- **livenessProbe:** restarts the container if it is stuck. Keep it cheap and never make it depend on the database, or one slow database restarts every pod.
- **preStop sleep 5:** runs before SIGTERM reaches the app, giving routers and kube-proxy a few seconds to stop sending traffic.
- **terminationGracePeriodSeconds: 40:** the total time before OpenShift sends SIGKILL. It must cover the preStop sleep plus the 20 second shutdown phase.

Spring Boot Actuator exposes `/actuator/health/liveness` and `/actuator/health/readiness` automatically when it detects it is running on Kubernetes. Quarkus offers the same idea at `/q/health/live` and `/q/health/ready`.

![Graceful shutdown flow from top to bottom. A black node: rollout replaces a pod, the pod is marked Terminating. Next: removed from endpoints, no new requests arrive. Next: preStop sleep 5 seconds, routers catch up. Then in yellow: SIGTERM reaches the app, which finishes in flight work. Final black node: process exits cleanly, zero failed requests.](../images/openshift-cloud-native-development/1796030894712-930048827.png)

*This sequence is what turned Yuvan's 300 errors per rollout into zero.*

---

## 6. Scaling Out Instead of Up

A stateless app can grow by adding pods. A HorizontalPodAutoscaler watches CPU usage against the *requests* you set and adjusts the replica count.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: parcel-api
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: parcel-api
  minReplicas: 4
  maxReplicas: 16
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 65
```

*Keep at least 4 pods, allow up to 16, and aim for 65% of requested CPU on average.*

On an OpenShift 4 cluster during an evening sale, checking the autoscaler looks like this; your numbers will differ.

```bash
oc get hpa parcel-api
```

```plaintext
NAME         REFERENCE               TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
parcel-api   Deployment/parcel-api   cpu: 71%/65%   4         16        11         6d
```

Eleven pods are running because average CPU is 71% against a 65% target. Without CPU requests in the Deployment, the HPA cannot calculate utilisation at all, which is a very common reason an autoscaler sits idle.

---

## 7. The Whole Flow, From Commit to Customer

![Delivery flow in two rows. Top row from left to right: Git push of code and YAML, image build on a UBI base running as non root, and the registry holding tag 1.4.0. The registry connects down to the second row: the Deployment with config from a ConfigMap, in yellow, then the readiness probe where the pod joins the Service, in yellow, and finally a black node, Route traffic, users hit new pods.](../images/openshift-cloud-native-development/1796030893883-251423866.png)

*The same image travels unchanged from build to production. Only config differs per environment.*

Yuvan's day to day loop for a release became four commands. In a mature team these run inside a pipeline, but knowing them by hand makes debugging easy.

```bash
podman build -t quay.io/swiftparcel/parcel-api:1.4.0 .
podman push quay.io/swiftparcel/parcel-api:1.4.0
oc apply -f k8s/
oc rollout status deployment/parcel-api
```

*Build, push, apply the manifests in the k8s folder and watch the rollout.*

Against the team's OpenShift 4 cluster the output looks like this; your resource names and timing will differ.

```plaintext
configmap/parcel-api-config configured
deployment.apps/parcel-api configured
service/parcel-api unchanged
horizontalpodautoscaler.autoscaling/parcel-api unchanged
Waiting for deployment "parcel-api" rollout to finish: 1 out of 4 new replicas have been updated...
Waiting for deployment "parcel-api" rollout to finish: 3 out of 4 new replicas have been updated...
Waiting for deployment "parcel-api" rollout to finish: 1 old replicas are pending termination...
deployment "parcel-api" successfully rolled out
```

1. **Tag images with a version**, never only `latest`, so a rollback points to a known image.
2. **Keep manifests in Git** next to the code, so a review covers both.
3. **Apply, then watch** with `oc rollout status` and stop if pods do not become ready.
4. **Check logs from stdout** with `oc logs deployment/parcel-api` instead of hunting for files.
5. **Roll back fast** with `oc rollout undo deployment/parcel-api` if errors rise.

> 💡 **What changed for Yuvan**
> 
> Two months later the next big sale arrived. The HPA grew the tracking API from 4 to 12 pods in about two minutes, photo uploads went to object storage, a password rotation was a Secret update and a restart, and three releases went out during business hours with zero 502 errors. Same JAR logic, different design.

---

## 8. Common Myths

**✅ Pros**

- Reality: cloud native is about design. A container that keeps state on local disk is still a VM app.
- Reality: a well built modular monolith can be cloud native too. Microservices are optional.
- Reality: OpenShift restarts and moves pods all the time, so disposability is a daily need.
- Reality: Java runs very well in containers when heap is sized from the container limit.

**❌ Cons**

- Myth: putting an app in a container makes it cloud native.
- Myth: cloud native means splitting everything into fifty microservices.
- Myth: graceful shutdown only matters for huge companies.
- Myth: Java is too heavy for cloud native work.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Saving uploads inside the pod | Files vanish when the pod restarts or moves | Use object storage or a PersistentVolume |
| Baking passwords into the image | Rotation needs a rebuild and the secret leaks | Inject a Secret as env vars or a file |
| Liveness probe checks the database | A slow database restarts every pod at once | Keep liveness local; put dependencies in readiness |
| No CPU requests set | HPA shows unknown targets and never scales | Set requests on every container |
| Image needs root or port 80 | Pods crash under the restricted SCC | Use a non root user, group 0 and port 8080 |
| Logging to files in the container | Logs disappear and fill the writable layer | Log to stdout and stderr |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What makes an app cloud native? | Stateless, config from environment, health endpoints, disposable, scales horizontally |
| Readiness vs liveness probe? | Readiness controls traffic; liveness restarts a stuck container; startup protects slow boots |
| Why do some images fail on OpenShift? | Random UID in group 0, no root, no ports below 1024 under restricted-v2 |
| How do you get zero downtime rollouts? | maxUnavailable 0, readiness probes, preStop delay, graceful shutdown within the grace period |
| Name some twelve-factor principles | Config in env, stateless processes, logs as streams, disposability, build release run |

#### A weak answer and a strong one

> Cloud native means the app runs in containers on Kubernetes or OpenShift in the cloud.

> Cloud native is a design style, not a location. The app is stateless, takes config from ConfigMaps and Secrets, logs to stdout, exposes readiness and liveness endpoints and shuts down gracefully on SIGTERM. On our OpenShift cluster that took rollout errors from about 300 per release to zero, and the HPA scaled us from 4 to 12 pods during a sale.

The strong answer separates design from hosting, names concrete mechanisms and backs them with a measured result.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox, which gives you an OpenShift project in the browser.

- **Deploy:** create the ConfigMap and Deployment above with a small Spring Boot or Quarkus app of your own, or any image that listens on 8080 as non root.
- **Break it:** remove the readinessProbe, run `oc rollout restart deployment/parcel-api` while a loop runs `curl` against the Route, and count the errors.
- **Fix it:** add the probe, the preStop sleep and graceful shutdown back, repeat the test and compare the error count.
- **Scale it:** run `oc scale deployment/parcel-api --replicas=3` and watch the new pods join only after they are ready.

---

## 12. Key Takeaways

- Cloud native is a way of designing apps, not a place where they run.
- Keep pods stateless and disposable; data belongs in backing services.
- Config and secrets come from the environment, so one image serves every environment.
- Startup, readiness and liveness probes plus graceful shutdown give zero downtime rollouts.
- OpenShift images must run as a random non root UID in group 0 on a high port.
- Next up is **Helm fundamentals**, which shows how to package all these manifests into one versioned chart you can install in any environment with a single command.
