# Monolith to containers

*OpenShift › Application Modernization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-monolith-to-containers

Avni was a senior Java developer at a logistics company in Ahmedabad that delivered parcels for about 900 online sellers. Everything ran in one Spring Boot application: bookings, pricing, tracking, invoices and the seller dashboard. It was about 380,000 lines of code, packaged as a single JAR and started by systemd on six virtual machines behind a load balancer. Releases happened every second Saturday night, took three hours, and needed two people to SSH into each VM one by one.

Then the Diwali sale season arrived. Order volume jumped four times in a week, and getting two more VMs approved, built and configured took the infra team two full days. During that gap tracking pages timed out for thousands of customers. The CTO announced a plan: "We move to microservices on OpenShift this quarter." Avni had seen that plan fail at a previous company, where a team spent eight months splitting code and shipped nothing. So Avni proposed something less exciting and far more useful: put the monolith in a container first, exactly as it is, and run it on OpenShift.

![Map of this topic. At the top is Monolith to containers in a black box. Below it, inside a dashed box, are six parts: containerise first, split later. Run it on OpenShift with build, deploy and route. Fix what breaks, meaning config, logs and sessions. Avni's Diwali sale, scaling in minutes. Write the Containerfile, a multi stage Java build. And interview questions, what they really ask.](../images/openshift-monolith-to-containers/1796022720500-979103373.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Moving a Monolith to Containers Means

> 💡 **In one line**
> 
> Moving a monolith to containers means packaging the existing application, with as few code changes as possible, into a container image that OpenShift can build, run as several identical pods, scale and roll out, so that you get platform benefits now and can split the code into services later at your own pace.

A **monolith** is one deployable unit that holds many business features. That is not automatically bad. Many monoliths are well structured and fast. The pain usually comes from how they are deployed: hand built servers, long release windows and slow scaling.

Containerising first separates two very different problems. Changing *how the app runs* is mostly platform work and takes weeks. Changing *how the app is designed* is architecture work and takes months or years. Doing the first one first gives the team quick wins and a safe place to do the second.

---

## 2. Why Containerise Before You Split

| Concern | Monolith on VMs | Same monolith on OpenShift |
|---|---|---|
| Adding capacity | Request, build and configure a VM, often days | Change replicas or let an autoscaler add pods in minutes |
| Releases | Manual SSH steps in a night window | Rolling update with readiness checks, no downtime |
| Rollback | Redeploy the old JAR by hand | `oc rollout undo` back to the previous ReplicaSet |
| Environment drift | Each VM slowly becomes different | Every pod runs the same image |
| Path to microservices | Big bang rewrite is tempting | New services can sit beside the monolith behind the same host |

None of these benefits needs the code to be split. That is the key argument Avni used with the CTO, and it is the one interviewers want to hear.

---

## 3. Writing the Containerfile

A multi stage build keeps the final image small. The first stage compiles with Maven, the second stage holds only the Java runtime and the JAR. Red Hat's Universal Base Images work well on OpenShift because they are built to run as a non root, arbitrary user ID.

```dockerfile
FROM registry.access.redhat.com/ubi9/openjdk-21:1.20 AS build
WORKDIR /home/default
COPY --chown=185:0 pom.xml .
COPY --chown=185:0 src ./src
RUN mvn -B -q package -DskipTests

FROM registry.access.redhat.com/ubi9/openjdk-21-runtime:1.20
COPY --from=build /home/default/target/shipfast.jar /deployments/app.jar
ENV JAVA_OPTS_APPEND="-XX:MaxRAMPercentage=75.0"
EXPOSE 8080
USER 185
```

*The build image includes Maven. The runtime image starts any JAR placed in `/deployments` through its run script. `MaxRAMPercentage` sizes the Java heap from the container memory limit instead of the node's memory.*

- **Pinned tags:** use a specific image version, not `latest`, so builds are repeatable.
- **Non root user:** OpenShift's default security context runs containers as a random user ID in group 0, so never assume root or a fixed UID.
- **Tests:** skipped here because the pipeline runs them in an earlier stage; do not skip them everywhere.

---

## 4. Building and Running It on OpenShift

![Path from code to users in two rows. First row: source and Containerfile in one Git repository, then an OpenShift build started with oc start-build, then the image in the internal registry, highlighted in yellow. Second row: a Deployment with 3 identical pods, then a Service with a stable internal address, then a Route giving HTTPS to users, shown in black.](../images/openshift-monolith-to-containers/1796022721246-15221926.png)

*The same image runs in every pod, and the Route is the only thing users see.*

For a first run Avni used a binary Docker build, which uploads the local folder and builds it inside the cluster. No local container engine is needed.

```bash
oc new-project shipfast
oc new-build --strategy docker --binary --name shipfast
oc start-build shipfast --from-dir=. --follow
```

*`--binary` means the source comes from your machine instead of Git. `--follow` streams the build log.*

On an OpenShift 4 cluster the end of the build log looks similar to this; digests and timings will differ.

```plaintext
Uploading directory "." as binary input for the build ...
Uploading finished
build.build.openshift.io/shipfast-1 started
Receiving source from STDIN as archive ...
STEP 1/10: FROM registry.access.redhat.com/ubi9/openjdk-21:1.20 AS build
...
STEP 10/10: USER 185
COMMIT temp.builder.openshift.io/shipfast/shipfast-1:6c1d2e3f
Pushing image image-registry.openshift-image-registry.svc:5000/shipfast/shipfast:latest ...
Successfully pushed image-registry.openshift-image-registry.svc:5000/shipfast/shipfast@sha256:8b1f0c2d...
Push successful
```

Then the Deployment. Probes matter a lot for a monolith because it can take a minute or more to start.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: shipfast
  labels:
    app: shipfast
spec:
  replicas: 3
  selector:
    matchLabels:
      app: shipfast
  template:
    metadata:
      labels:
        app: shipfast
    spec:
      containers:
        - name: shipfast
          image: image-registry.openshift-image-registry.svc:5000/shipfast/shipfast:1.0.0
          ports:
            - containerPort: 8080
          envFrom:
            - configMapRef:
                name: shipfast-config
            - secretRef:
                name: shipfast-db
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
            limits:
              memory: 1536Mi
          startupProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            failureThreshold: 30
            periodSeconds: 5
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: 8080
            periodSeconds: 10
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            periodSeconds: 10
```

*The startup probe gives the app up to 150 seconds to boot before liveness checks begin. Readiness keeps traffic away until Spring Boot says it is ready.*

```bash
oc apply -f deployment.yaml
oc expose deployment shipfast --port=8080
oc create route edge shipfast --service=shipfast
oc get pods -l app=shipfast
```

```plaintext
NAME                        READY   STATUS    RESTARTS   AGE
shipfast-6d8f9b7c54-2kq9x   1/1     Running   0          2m11s
shipfast-6d8f9b7c54-7wzrp   1/1     Running   0          2m11s
shipfast-6d8f9b7c54-tn4lh   1/1     Running   0          2m11s
```

---

## 5. Fixing What Breaks When a Monolith Moves

The app started on the first day. It did not work properly until the end of the second week. These were the real problems, and almost every monolith hits the same ones.

| Habit on VMs | Why it breaks in pods | The container friendly fix |
|---|---|---|
| Config in a properties file on the server | Pods are rebuilt from the image every time | ConfigMap and Secret injected as environment variables |
| Logs written to /opt/app/logs | Files vanish with the pod and nobody reads them | Log to stdout and let the cluster logging stack collect it |
| HTTP sessions kept in memory | Users get logged out when a request hits another pod | Store sessions in Redis with Spring Session |
| Uploads saved to local disk | Each pod has a different disk, files go missing | Object storage, or a shared ReadWriteMany volume |
| Scheduled jobs inside the app | Three pods run the same job three times | A Kubernetes CronJob, or a leader lock in the app |

Configuration moved out of the image into a ConfigMap. Passwords went into a Secret named `shipfast-db`.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: shipfast-config
data:
  SPRING_PROFILES_ACTIVE: prod
  SPRING_DATA_REDIS_HOST: redis.shipfast.svc
  SHIPFAST_UPLOAD_BUCKET: shipfast-invoices
```

*Spring Boot maps environment variables such as `SPRING_DATA_REDIS_HOST` onto properties like `spring.data.redis.host` automatically.*

> **Note**
> 
> The OpenShift router can keep a user on the same pod with a cookie, which hides the session problem during testing. Do not rely on it. When that pod restarts during a rollout, the user is logged out anyway. Shared session storage is the real fix.

---

## 6. Splitting Later with the Strangler Pattern

Once the monolith runs well on OpenShift, splitting becomes gradual. You pick one feature, build it as a separate service, and send only its URL path to the new service. Everything else still goes to the monolith. Over time the new services grow around the old app, which is why this is called the **strangler fig** pattern.

![Strangler pattern on OpenShift from top to bottom. Users and the mobile app call shipfast.apps.prod.example.in. The OpenShift router, highlighted in yellow, matches the Route path. Requests for /api/tracking go to the new tracking service, small and separate, shown in black. Everything else goes to the monolith pods, the same code now containerised. The monolith uses a PostgreSQL database, shared for now, shown in grey.](../images/openshift-monolith-to-containers/1796022721896-850028291.png)

*Two Routes on the same host let one path move to a new service while the rest stays put.*

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: tracking
spec:
  host: shipfast.apps.prod.example.in
  path: /api/tracking
  to:
    kind: Service
    name: tracking
  port:
    targetPort: 8080
  tls:
    termination: edge
```

*When two Routes share a host, the router sends a request to the Route with the longest matching path. The monolith's Route has no path, so it catches everything else.*

---

## 7. Avni's Diwali Sale, Done Properly

This is the order Avni followed. The whole move took five weeks with a team of three.

1. **Containerise:** write the multi stage Containerfile and get the JAR running locally with Podman.
2. **Externalise:** move config to a ConfigMap and Secret, logs to stdout, sessions to Redis, invoices to object storage.
3. **Add health checks:** turn on Spring Boot Actuator health groups and wire them to startup, readiness and liveness probes.
4. **Run in parallel:** deploy to OpenShift and send 10% of traffic from the old load balancer for a week.
5. **Cut over:** move all traffic, keep the VMs stopped but not deleted for two weeks.
6. **Autoscale:** add `oc autoscale deployment/shipfast --min=4 --max=12 --cpu-percent=70` before the next sale.

At the next sale, traffic climbed from 400 to 1,700 requests per second in an evening. The autoscaler went from 4 to 11 pods in about six minutes, and nobody was woken up. Releases moved to weekday afternoons as rolling updates. Three months later the tracking feature became the first separate service, behind its own Route.

> 💡 **What changed**
> 
> The code was almost the same. What changed was that the monolith became a repeatable image with health checks and external state, so OpenShift could scale it, replace it and roll it back without humans touching servers.

---

## 8. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: a monolith can run well in containers and still get scaling and rolling releases.
- Reality: containerising first is usually faster and safer than rewriting first.
- Reality: most work is in config, logs, sessions and storage, not in the Containerfile.
- Reality: splitting can happen one feature at a time behind Routes.

**❌ Cons**

- Myth: containers only make sense for microservices.
- Myth: you must split the code before moving to OpenShift.
- Myth: containerising is just writing a Dockerfile.
- Myth: the move to microservices has to be one big switch.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No startup probe on a slow app | Liveness kills the pod before it finishes booting, in a loop | Use a startupProbe with enough failureThreshold |
| No memory limit awareness in Java | Heap grows past the limit and the pod is OOMKilled | Set a memory limit and use MaxRAMPercentage |
| Baking passwords into the image | Anyone with registry access can read them | Use Secrets injected at runtime |
| Keeping sessions in memory | Users are logged out during every rollout | Use shared session storage such as Redis |
| Splitting and moving at the same time | Two risky changes, hard to tell which one broke | Move first, stabilise, then split |

---

## 9. Interview Questions on This Topic

Modernisation questions are common for OpenShift roles at banks, telecoms and large services firms with old Java estates.

| Question | What a strong answer includes |
|---|---|
| How would you move a monolith to OpenShift? | Containerise first, externalise state and config, probes, then strangler split |
| What breaks when a monolith runs as many pods? | Local sessions, local files, file logs, duplicate scheduled jobs |
| Why use a multi stage build? | Small runtime image without build tools, smaller attack surface |
| How do you size a Java app in a container? | Memory limit plus MaxRAMPercentage, startup probe for slow boot |
| What is the strangler fig pattern? | Route one path at a time to new services while the monolith serves the rest |

#### A weak answer and a strong one

> I would break the monolith into microservices and deploy each one on OpenShift.

> I would containerise the monolith first with a multi stage UBI build, move config into ConfigMaps and Secrets, send logs to stdout, put sessions in Redis and uploads in object storage, and add startup and readiness probes. Once it runs as several pods with autoscaling, I would extract one feature at a time and use a path based Route to send just that path to the new service.

The strong answer orders the work, names the real problems and shows a safe path to microservices instead of a promise.

---

## 10. Try This Today

Practise the whole flow for free on the Red Hat Developer Sandbox, which gives you a personal OpenShift project with a free account.

- **Get an app:** generate a small Spring Boot app with the Web and Actuator dependencies from start.spring.io.
- **Containerise it:** write the multi stage Containerfile from section 3 and build it locally with `podman build -t demo .`.
- **Run it on OpenShift:** log in with `oc login`, then use `oc new-build --strategy docker --binary` and `oc start-build --from-dir=. --follow`.
- **Break it on purpose:** store a counter in the HTTP session, scale to 3 pods, and watch it reset as requests move between pods.

---

## 11. Key Takeaways

- Containerise the monolith first and split it later; these are two different problems.
- A multi stage UBI build gives a small, non root image that suits OpenShift.
- Most of the effort is moving config, logs, sessions, files and jobs out of the pod.
- Startup, readiness and liveness probes plus memory aware Java settings keep slow apps stable.
- Path based Routes let you strangle the monolith one feature at a time.
- Next up is **Legacy application migration**, which covers older stacks such as WebLogic, JBoss and Tomcat WAR apps and how to choose between rehosting, replatforming and refactoring them.
