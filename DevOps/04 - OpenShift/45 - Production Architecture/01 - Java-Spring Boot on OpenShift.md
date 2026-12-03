# Java/Spring Boot on OpenShift

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-java-spring-boot-on-openshift

Aadhya worked on the platform team of a non banking finance company in Chennai that gives small business loans across Tamil Nadu. The main service, loan-api, was a Spring Boot application that had run happily for four years on two large virtual machines. When the company moved to OpenShift, the developers copied their old start command into the container: `java -Xmx2g -jar loan-api.jar`. The pod got a 1 GiB memory limit, because that was the team default.

The first week was painful. Every three hours or so a pod was killed with `OOMKilled`, and each restart dropped around 2% of in flight loan applications. Then a release added a few more Spring beans, startup went from 45 seconds to 70 seconds, and the liveness probe, which started checking at 30 seconds, kept killing pods before they finished starting. All three replicas went into `CrashLoopBackOff` at 11 AM on a Monday, the busiest hour for loan officers, and new applications stopped for 25 minutes. The application code was fine. The way it was packaged and run on OpenShift was not, and this lesson walks through how Aadhya fixed it.

![Map of this topic. A black header node reads Java/Spring Boot on OpenShift and points to six parts in a dashed box. Two ways to build, S2I or a Dockerfile. JVM memory, heap inside the limit. OpenShift rules, random user ID and logging to stdout. Health probes, startup, liveness and readiness. Config and shutdown, environment variables and a graceful stop. Interview questions, what they really ask.](../images/openshift-java-spring-boot-on-openshift/1796028257423-960970643.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Running Spring Boot on OpenShift Really Involves

> 💡 **In one line**
> 
> Running Spring Boot well on OpenShift means building it into a container image from a Red Hat OpenJDK base, letting the JVM size its heap from the pod's memory limit, wiring Spring Boot Actuator health endpoints into startup, liveness and readiness probes, taking config from environment variables, and shutting down gracefully when OpenShift stops a pod.

A Spring Boot fat jar already contains an embedded web server, usually Tomcat, so it needs only a Java runtime to run. That makes it a natural fit for containers. The traps are in the edges: memory limits the JVM must respect, a startup time that probes must allow for, a random user ID that OpenShift assigns, and a SIGTERM that arrives during every rolling update.

> The app was the same on the VM and on OpenShift. Only the contract with the platform changed.

---

## 2. Two Ways to Build the Image

OpenShift gives you two common build paths for Java. Both end with an image in a registry that a Deployment runs.

|  | Source to Image (S2I) | Dockerfile build |
|---|---|---|
| What you provide | A Git repository with a pom.xml | A Dockerfile in the repository |
| Who runs Maven | The OpenJDK builder image, inside an OpenShift build | Your Dockerfile, in a multi stage build |
| Control over layers | Low, the builder decides | Full, you write each step |
| Works outside OpenShift | Mostly OpenShift specific | Builds anywhere: CI, laptop, OpenShift |
| Good fit | Quick start, teams new to containers | Teams with CI pipelines and image scanning |

#### Path one: S2I in a single command

```bash
oc new-project lending
oc new-app registry.access.redhat.com/ubi9/openjdk-21~https://github.com/example-lending/loan-api.git --name=loan-api
oc logs -f bc/loan-api
```

*The builder image and the repository are joined with a tilde. OpenShift creates a BuildConfig, an ImageStream, a Deployment and a Service, then runs the first build.*

```plaintext
Cloning "https://github.com/example-lending/loan-api.git" ...
[INFO] Building loan-api 2.3.0
[INFO] BUILD SUCCESS
[INFO] Total time:  1:42 min
Successfully pushed image-registry.openshift-image-registry.svc:5000/lending/loan-api@sha256:4c1e9a...
Push successful
```

*A trimmed build log from an OpenShift 4 cluster. Times and digests will differ.*

#### Path two: a multi stage Dockerfile

Aadhya's team already used GitHub Actions and image scanning, so they chose a Dockerfile. The first stage uses the Red Hat OpenJDK builder image, which includes Maven. The second stage uses the smaller runtime image, which only has the Java runtime and a start script that runs the jar it finds in `/deployments`.

```dockerfile
FROM registry.access.redhat.com/ubi9/openjdk-21:1.21 AS build
WORKDIR /home/default
COPY --chown=185:0 pom.xml .
COPY --chown=185:0 src ./src
RUN mvn -B -q package -DskipTests

FROM registry.access.redhat.com/ubi9/openjdk-21-runtime:1.21
COPY --from=build /home/default/target/loan-api.jar /deployments/loan-api.jar
ENV JAVA_OPTS_APPEND="-XX:MaxRAMPercentage=75.0"
EXPOSE 8080
```

*Dockerfile: build with Maven in the first stage, copy only the jar into the runtime image. The pom.xml sets finalName to loan-api so the jar name is fixed.*

---

## 3. JVM Memory Inside a Pod

This was the cause of the OOMKilled pods. The pod limit is enforced by the Linux kernel through cgroups. The JVM uses memory for much more than the heap: metaspace for classes, a stack for every thread, the JIT code cache and direct buffers used by networking. With `-Xmx2g` in a 1 GiB pod, the heap was allowed to grow well past the limit, and the kernel killed the process.

![Memory inside a Spring Boot pod from top to bottom. The black node is the pod memory limit of 1 GiB, set by the cgroup. It splits into two parts: the yellow Java heap, sized by MaxRAMPercentage 75 to about 768 MiB, and the white non heap memory for metaspace, threads and buffers. Both lead to the grey outcome: if the total crosses 1 GiB, the kernel kills the process with exit code 137.](../images/openshift-java-spring-boot-on-openshift/1796028258291-241566454.png)

*Heap plus everything else must fit under the limit. Leave room for non heap memory.*

```bash
oc get pods -l app=loan-api
oc describe pod loan-api-7f9c6d8b5-q4m2z | grep -A3 'Last State'
```

*How Aadhya confirmed the problem. Output from the old setup; pod names will differ.*

```plaintext
NAME                      READY   STATUS    RESTARTS      AGE
loan-api-7f9c6d8b5-q4m2z  1/1     Running   4 (38m ago)   11h
loan-api-7f9c6d8b5-t8wkd  1/1     Running   3 (2h ago)    11h
loan-api-7f9c6d8b5-zp6rn  1/1     Running   4 (51m ago)   11h
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Mon, 16 Nov 2026 14:02:11 +0530
```

The fix was to remove `-Xmx` and let the JVM size the heap as a percentage of the container limit. Modern JDKs detect the container limit automatically. The Red Hat OpenJDK images already set a container aware heap percentage, and `JAVA_OPTS_APPEND` adds your own flags after theirs, so `-XX:MaxRAMPercentage=75.0` wins and gives about 768 MiB of heap in a 1 GiB pod. Setting the memory request equal to the limit also stops the pod being placed on a node that cannot really give it 1 GiB.

> **Note**
> 
> Exit code 137 means the process received SIGKILL (128 plus 9). Combined with the reason OOMKilled, it tells you the container crossed its memory limit. It is not a Java OutOfMemoryError, which would appear in the application log instead.

---

## 4. OpenShift Specific Rules for Java Apps

- **Random user ID:** OpenShift's default restricted security context runs containers as a random high user ID in group 0. Do not write to folders owned by a fixed user. Aadhya's app wrote logs to `/app/logs` and failed with permission denied.
- **Log to stdout:** write logs to the console, not to files, so `oc logs` and the cluster logging stack can collect them.
- **Port 8080:** the app listens on an unprivileged port. Ports below 1024 are not allowed for non root users.
- **Temporary files:** use `/tmp`, or mount an `emptyDir` volume if the app needs more scratch space.

---

## 5. Health Probes with Spring Boot Actuator

Spring Boot Actuator exposes `/actuator/health/liveness` and `/actuator/health/readiness`. Liveness answers "is the app broken beyond repair?" Readiness answers "can it take traffic right now?" Spring Boot turns these groups on automatically when it detects Kubernetes, and the property below makes it explicit. Graceful shutdown lets in flight requests finish when OpenShift sends SIGTERM.

```yaml
server:
  port: 8080
  shutdown: graceful
spring:
  lifecycle:
    timeout-per-shutdown-phase: 30s
management:
  endpoint:
    health:
      probes:
        enabled: true
  endpoints:
    web:
      exposure:
        include: health,info,prometheus
```

*application.yaml: probe endpoints, graceful shutdown with a 30 second limit, and only the endpoints the team needs. The prometheus endpoint needs the micrometer-registry-prometheus dependency.*

The **startup probe** fixed the CrashLoopBackOff. While it runs, OpenShift does not run the liveness probe at all. With 30 tries every 5 seconds, the app has up to 150 seconds to start, which covers the 70 second startup with plenty of room, and after that liveness takes over with a short, strict check.

![Pod lifecycle with probes in two rows. Top row from left to right: the container starts the JVM and the Spring context, then the yellow startup probe allows 30 tries, 5 seconds apart, then readiness reports UP and the pod joins the Service. Second row: liveness checks run every 10 seconds, leading to the black outcome, serving loans with safe rolling updates.](../images/openshift-java-spring-boot-on-openshift/1796028259132-556604894.png)

*Startup protects slow boots, readiness controls traffic, liveness restarts a stuck app.*

---

## 6. The Deployment That Ties It Together

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: loan-api
  labels:
    app: loan-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: loan-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 1
  template:
    metadata:
      labels:
        app: loan-api
    spec:
      terminationGracePeriodSeconds: 45
      containers:
        - name: loan-api
          image: image-registry.openshift-image-registry.svc:5000/lending/loan-api:2.3.0
          ports:
            - containerPort: 8080
          env:
            - name: SPRING_PROFILES_ACTIVE
              value: prod
            - name: SPRING_DATASOURCE_URL
              valueFrom:
                configMapKeyRef:
                  name: loan-api-config
                  key: db-url
            - name: SPRING_DATASOURCE_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: loan-api-db
                  key: password
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
            limits:
              memory: 1Gi
          startupProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            periodSeconds: 5
            failureThreshold: 30
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            periodSeconds: 10
            failureThreshold: 3
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: 8080
            periodSeconds: 5
            failureThreshold: 3
```

*deployment.yaml: config from a ConfigMap and a Secret through Spring's relaxed binding, request equal to limit for memory, all three probes, and a rolling update that never drops below three ready pods.*

Spring Boot maps environment variables to properties automatically, so `SPRING_DATASOURCE_URL` sets `spring.datasource.url`. The same image runs in dev, UAT and prod with different ConfigMaps. `terminationGracePeriodSeconds: 45` is longer than the 30 second shutdown phase, so Spring finishes before OpenShift would send SIGKILL.

```bash
oc apply -f deployment.yaml
oc rollout status deployment/loan-api
oc exec deploy/loan-api -- curl -s localhost:8080/actuator/health/readiness
```

```plaintext
deployment.apps/loan-api configured
Waiting for deployment "loan-api" rollout to finish: 1 out of 3 new replicas have been updated...
Waiting for deployment "loan-api" rollout to finish: 2 out of 3 new replicas have been updated...
Waiting for deployment "loan-api" rollout to finish: 1 old replicas are pending termination...
deployment "loan-api" successfully rolled out
{"status":"UP"}
```

> 💡 **The real lesson**
> 
> Every one of Aadhya's outages came from a mismatch between the JVM's assumptions and the pod's contract: memory, startup time, user ID and shutdown signal. Make each one explicit and Java runs on OpenShift as calmly as anything else.

---

## 7. Aadhya's Fix, Step by Step

1. **Rebuild the image** on the UBI OpenJDK 21 runtime with a multi stage Dockerfile.
2. **Remove -Xmx** and set `-XX:MaxRAMPercentage=75.0` through `JAVA_OPTS_APPEND`.
3. **Set memory request equal to the limit** at 1 GiB, after load testing showed a peak of about 820 MiB.
4. **Add a startup probe** with a 150 second budget, then strict liveness and readiness on Actuator.
5. **Switch logs to stdout** and stop writing to fixed folders.
6. **Turn on graceful shutdown** and set the grace period above the shutdown timeout.
7. **Use maxUnavailable 0** so rollouts never reduce serving capacity.

In the month after the change, loan-api had zero OOMKilled restarts and zero failed rollouts, and the error spike that used to appear during each deploy disappeared from the dashboard.

---

## 8. Common Myths

**✅ Pros**

- Reality: modern JVMs read the container limit; size the heap as a percentage and leave non heap room.
- Reality: a startup probe handles slow starts without weakening liveness.
- Reality: OpenShift runs containers with a random user ID, so images must not depend on a fixed user.
- Reality: liveness should only check the app itself; a database outage should not restart every pod.

**❌ Cons**

- Myth: set -Xmx to the pod limit and the JVM will stay inside it.
- Myth: a long initialDelaySeconds on liveness is the right fix for slow Java startup.
- Myth: if the image runs on Docker on a laptop, it will run unchanged on OpenShift.
- Myth: liveness should fail when the database is down.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| -Xmx equal to or above the pod limit | OOMKilled with exit code 137 | Use MaxRAMPercentage around 70 to 75 |
| No startup probe for a slow app | Liveness kills pods mid start, CrashLoopBackOff | Add a startup probe with enough failureThreshold |
| Database check inside liveness | A DB blip restarts every pod at once | Keep liveness local; use readiness for dependencies carefully |
| Writing logs to a fixed folder | Permission denied under a random user ID | Log to stdout |
| Grace period shorter than shutdown timeout | Requests are cut off by SIGKILL | Set terminationGracePeriodSeconds above the timeout |
| Baking passwords into application.yaml | Secrets end up in Git and in the image | Use Secrets as environment variables |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why was my Java pod OOMKilled? | Heap plus non heap over the cgroup limit, exit 137, use MaxRAMPercentage |
| Liveness versus readiness versus startup? | Restart a stuck app, control traffic, protect slow startup |
| S2I or Dockerfile for Spring Boot? | S2I for quick start, Dockerfile for control and portable CI |
| How do you pass config to Spring Boot on OpenShift? | ConfigMaps and Secrets as env vars, relaxed binding, profiles |
| How do you avoid errors during rollouts? | Readiness probes, graceful shutdown, grace period, maxUnavailable 0 |

#### A weak answer and a strong one

> We increased the memory of the pod and the OOMKilled errors went away.

> The pod limit was 1 GiB but the JVM had -Xmx2g, and heap plus metaspace and thread stacks crossed the cgroup limit, so the kernel killed it with exit 137. We removed -Xmx, set MaxRAMPercentage to 75 so the heap is about 768 MiB, set request equal to limit, and added a startup probe because boot took 70 seconds. After that we had zero OOMKilled restarts for a month.

The strong answer explains the mechanism, names the exact flags and probes, and gives a measurable outcome.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local.

- **Create an app:** generate a Spring Boot project on start.spring.io with the Web and Actuator dependencies and push it to GitHub.
- **Build with S2I:** run `oc new-app registry.access.redhat.com/ubi9/openjdk-21~YOUR_REPO_URL --name=demo` and follow `oc logs -f bc/demo`.
- **Add probes:** use `oc set probe deployment/demo --startup --get-url=http://:8080/actuator/health/liveness --period-seconds=5 --failure-threshold=30`, then add liveness and readiness the same way.
- **Break it on purpose:** set `JAVA_OPTS_APPEND=-Xmx1g` with a 512Mi limit using `oc set env` and `oc set resources`, load it, and watch for OOMKilled in `oc describe pod`.

---

## 12. Key Takeaways

- Build Spring Boot images on the Red Hat UBI OpenJDK images, with S2I or a multi stage Dockerfile.
- Never set -Xmx to the pod limit; use MaxRAMPercentage and leave room for non heap memory.
- Actuator gives liveness and readiness endpoints; add a startup probe for slow boots.
- Respect OpenShift's random user ID, log to stdout and take config from ConfigMaps and Secrets.
- Graceful shutdown plus a longer grace period and maxUnavailable 0 make rollouts invisible to users.
- Next up is **Node.js on OpenShift**, which applies the same platform contract to Node.js services, from builds and probes to memory and signals.
