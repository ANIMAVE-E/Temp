# Containers

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-containers

Esha was a DevOps engineer at a fintech company in Hyderabad that verified KYC documents for lending apps. About 50,000 users uploaded a PAN card or Aadhaar photo every day, and the upload service ran as a Java container on OpenShift. One Monday the partner team complained that roughly 6% of uploads were failing with a timeout. That was about 3,000 people a day who had to try again, and some never did.

Esha opened the console and saw the pod was `Running`, so the service looked healthy. Then Esha noticed the RESTARTS column: 37. The container was dying and coming back every 20 minutes or so, and every upload in flight at that moment was lost. The first guess was a slow liveness probe, so Esha raised its timeout. Nothing changed.

The fix took ten minutes once Esha understood what a container really is, how OpenShift starts and limits it, and how to read the reason it stopped. That is this topic.

![Map of this topic. A black header node reads Containers and points to six parts. What a container is, a process with walls. States and exit codes, 0, 1, 137 and 143. Image versus container, template and instance. The container spec, image, env and resources. CRI-O on every node, no Docker daemon. And interview questions, what they really ask.](../images/openshift-containers/1796033469732-556004737.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Container Is

> 💡 **In one line**
> 
> A container is an ordinary Linux process started from an image, with kernel features that give it its own view of the system and a cap on how much CPU and memory it can use.

A container is not a small virtual machine. There is no second kernel inside. The process runs on the node's Linux kernel like any other program, but **namespaces** give it its own process list, network, hostname and filesystem view, and **cgroups** limit its CPU and memory. On OpenShift, **SELinux** labels add another wall so one container cannot read another container's files.

In the previous topic you saw that OpenShift runs pods, not containers. Each pod holds one or more containers, and this topic looks at those containers one level down: how they are defined, which program starts them, and what happens when they stop.

> If you can see the process with ps on the node, it is just a process. The container part is the walls around it.

---

## 2. Image Versus Container

People mix these up all the time, and interviewers notice.

|  | Image | Container |
|---|---|---|
| What it is | A read only package of files and metadata | A running or stopped instance of an image |
| Where it lives | In a registry such as Quay, the internal registry or registry.redhat.io | On one node, inside one pod |
| How many | One image | Many containers can run from the same image |
| Changes | Never change; you build a new tag or digest | Writes go to a thin writable layer that is lost on restart |
| Identified by | Name, tag and sha256 digest | Container ID and the container name in the pod spec |

Because anything written inside the container is lost when it restarts, data that must survive goes to a volume, and configuration comes in through environment variables, ConfigMaps and Secrets.

---

## 3. CRI-O: The Runtime Under Every Pod

OpenShift 4 does not use the Docker daemon. Every node runs **CRI-O**, a lightweight runtime built only for Kubernetes. The kubelet talks to CRI-O through the Container Runtime Interface, and CRI-O hands the actual start to a low level OCI runtime.

![A top to bottom chain of four nodes. A white node, the kubelet, asks for a container over CRI. A yellow node, CRI-O, pulls the image and prepares the filesystem. A white node, the OCI runtime, crun or runc, starts the process. A black node, the Linux kernel, applies namespaces, cgroups and SELinux.](../images/openshift-containers/1796033470541-597359788.png)

*The kubelet never starts processes itself. CRI-O and the OCI runtime do, and the kernel enforces the walls.*

Images built with Docker or Podman run fine on CRI-O, because all of them follow the same OCI image format. On your laptop you can use `podman`, which has nearly the same commands as `docker`. On a node, the debugging tool is `crictl`. A cluster admin can reach it like this:

```bash
oc debug node/ip-10-0-61-27.ap-south-1.compute.internal
chroot /host
crictl ps --name kyc-service
```

*`oc debug node` starts a privileged debug pod on that node, `chroot /host` switches into the node's own filesystem, and `crictl ps` lists running containers. This needs cluster admin rights.*

```plaintext
CONTAINER           IMAGE               CREATED             STATE               NAME                ATTEMPT             POD ID              POD
9b2e41c7d0f3a       5d1f0c8e2a7b4       12 minutes ago      Running             kyc-service         37                  e4a7b19c22d05       kyc-service-7c9b6d5f4-2mzlq
```

This is from a worker node on RHCOS; the exact columns vary slightly between crictl versions. ATTEMPT 37 matches the restart count Esha saw in the console.

---

## 4. How a Container Is Defined in a Pod

You describe containers in the pod template of a Deployment. Here is the KYC service after Esha's fix.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: kyc-service
  namespace: kyc
spec:
  replicas: 3
  selector:
    matchLabels:
      app: kyc-service
  template:
    metadata:
      labels:
        app: kyc-service
    spec:
      containers:
        - name: kyc-service
          image: quay.io/example/kyc-service:2.4.1
          ports:
            - containerPort: 8080
          env:
            - name: UPLOAD_BUCKET
              value: kyc-uploads-prod
          resources:
            requests:
              cpu: 250m
              memory: 768Mi
            limits:
              memory: 1Gi
          readinessProbe:
            httpGet:
              path: /health/ready
              port: 8080
          livenessProbe:
            httpGet:
              path: /health/live
              port: 8080
            periodSeconds: 10
```

- **name:** unique within the pod. You use it with `oc logs POD -c NAME`.
- **image:** the image to run. Pin a version tag or a digest instead of `latest` so every replica runs the same code.
- **command and args:** optional overrides. `command` replaces the image's ENTRYPOINT and `args` replaces its CMD.
- **ports:** documents the port the app listens on. It does not open or block anything by itself.
- **env:** environment variables, either literal values or pulled from ConfigMaps and Secrets.
- **resources:** requests are what the scheduler reserves. Limits are the ceiling. Crossing the memory limit gets the container killed.
- **probes:** readiness decides whether the container gets traffic. Liveness decides whether the kubelet restarts it.

---

## 5. Container States and Exit Codes

Each container in a pod is always in one of three states: **Waiting** (not started yet, with a reason like ContainerCreating or CrashLoopBackOff), **Running**, or **Terminated** (with a reason and an exit code). The last terminated state is kept, which is how you find out why a container died.

```bash
oc get pod kyc-service-7c9b6d5f4-2mzlq \
  -o jsonpath='{.status.containerStatuses[0].lastState.terminated.reason}{" "}{.status.containerStatuses[0].lastState.terminated.exitCode}{"\n"}'
```

```plaintext
OOMKilled 137
```

| Exit code | Usual meaning | What to check |
|---|---|---|
| 0 | The process finished normally | Fine for Jobs; for a web app, why did it exit at all |
| 1 | The app failed on its own | oc logs --previous for the stack trace |
| 126 | The command exists but cannot be executed | File permissions inside the image |
| 127 | The command was not found | A typo in command or args, or a missing binary |
| 137 | Killed with SIGKILL (128 + 9) | OOMKilled reason, or a shutdown that ignored SIGTERM |
| 143 | Stopped with SIGTERM (128 + 15) | Normal during a rollout or a pod delete |

![Two rows. Top row: a white Running node where the heap grows past 512Mi, then a yellow node where the cgroup limit is hit and the kernel OOM killer acts, then a grey Terminated node, OOMKilled, exit 137. This leads to the second row: a white node where the kubelet restarts it in the same pod as a new attempt, then a black node, CrashLoopBackOff, 37 restarts in a day.](../images/openshift-containers/1796033471243-306334298.png)

*A container that crosses its memory limit is killed by the kernel and restarted by the kubelet, again and again.*

When a container keeps failing, the kubelet waits longer before each restart: 10 seconds, then 20, then 40, up to a cap of five minutes. That waiting period is what the status CrashLoopBackOff means.

---

## 6. Esha's Restart Loop, Found and Fixed

1. **Look past Running:** `oc get pods` showed RESTARTS 37. A container that restarts is not healthy, whatever the STATUS says.
2. **Read the last state:** `oc describe pod` showed *Last State: Terminated, Reason: OOMKilled, Exit Code: 137* and a memory limit of 512Mi.
3. **Check real usage:** `oc adm top pod` showed the container at 498Mi just before the next kill.
4. **Find the cause:** the old image started Java with `-Xmx1g`, so the heap was allowed to grow to twice the container limit.
5. **Fix both sides:** raise the limit to 1Gi with a 768Mi request, and let the JVM size its heap from the limit.
6. **Verify:** after a day the restart count stayed at 0 and upload failures dropped below 0.1%.

```plaintext
    State:          Running
      Started:      Mon, 23 Nov 2026 14:42:10 +0530
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Mon, 23 Nov 2026 14:21:55 +0530
      Finished:     Mon, 23 Nov 2026 14:42:08 +0530
    Ready:          True
    Restart Count:  37
    Limits:
      memory:  512Mi
```

This is the container part of `oc describe pod` before the fix. The new image is built on Red Hat's UBI OpenJDK runtime, which already runs as a non root user and starts the JAR found in `/deployments`.

```dockerfile
FROM registry.access.redhat.com/ubi9/openjdk-21-runtime:1.21
COPY --chown=185:0 target/kyc-service.jar /deployments/kyc-service.jar
ENV JAVA_OPTS_APPEND="-XX:MaxRAMPercentage=75.0"
EXPOSE 8080
```

*No hard coded heap. `MaxRAMPercentage=75.0` lets the JVM use 75% of the container's memory limit, which leaves room for threads and native memory.*

> 💡 **What changed**
> 
> The code and the upload logic stayed the same. Esha stopped treating Running as healthy, read the terminated reason and exit code, and made the process inside the container agree with the limit the container was given.

---

## 7. Building Containers That Run Well on OpenShift

By default OpenShift runs each container as a random high UID with group 0. An image that works on a laptop as root can fail here with *Permission denied*. Three habits avoid that.

- **Make writable folders group 0:** in the Containerfile, `chgrp -R 0 /app && chmod -R g=u /app` so any UID in group 0 can write.
- **Listen on a port above 1024:** such as 8080. Ports below 1024 need extra privileges.
- **Handle SIGTERM:** stop cleanly within the 30 second grace period, or the kubelet sends SIGKILL and you see exit code 137.

---

## 8. Common Myths

**✅ Pros**

- Reality: a container is a normal Linux process with namespaces, cgroups and SELinux around it.
- Reality: OpenShift uses CRI-O, and images built by Docker or Podman run on it unchanged.
- Reality: a restarting container can show Running between crashes, so always read RESTARTS.
- Reality: files written inside a container are lost on restart unless they are on a volume.

**❌ Cons**

- Myth: a container is a lightweight virtual machine with its own kernel.
- Myth: you need Docker installed on OpenShift nodes to run Docker images.
- Myth: a pod showing Running means the app is fine.
- Myth: a container keeps its local files across restarts.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coding -Xmx bigger than the limit | The kernel kills the JVM with exit 137 | Use MaxRAMPercentage and set a fitting limit |
| Using the latest tag | Replicas run different code after a pull | Pin a version tag or a digest |
| Raising probe timeouts for every restart | The real cause stays hidden | Read lastState reason and exit code first |
| Writing uploads to the container filesystem | Files vanish on every restart | Use a volume or object storage |
| Building images that need root | Permission denied under the random UID | Group 0 writable folders, port 8080 |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a container? | A Linux process isolated by namespaces and limited by cgroups, not a VM |
| Image versus container? | Read only template versus running instance with a writable layer |
| Which runtime does OpenShift use? | CRI-O with an OCI runtime, no Docker daemon, crictl for debugging |
| What does exit code 137 mean? | 128 plus signal 9, usually OOMKilled or a slow shutdown |
| Why does an image fail on OpenShift but not on Docker? | Random UID with group 0, root only paths and low ports |

#### A weak answer and a strong one

> A container is like a small VM that packages the app with its dependencies.

> A container is a normal Linux process started from an image. Namespaces give it its own view of the system, cgroups cap its CPU and memory, and on OpenShift SELinux and a random UID add more isolation. CRI-O runs it on every node. I once traced 37 restarts to exit code 137, an OOM kill caused by a heap bigger than the memory limit.

The strong answer explains the mechanism, names the OpenShift runtime and ends with a real debugging story built on exit codes.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local. It takes about 30 minutes.

- **Run one:** `oc run memtest --image=registry.access.redhat.com/ubi9/ubi-minimal --restart=Never -- sleep 3600`, then `oc rsh memtest` and run `ps aux` to see how few processes a container has.
- **Read states:** run `oc get pod memtest -o jsonpath='{.status.containerStatuses[0].state}'` and find the running state.
- **Break it:** create a pod whose command is `exit 3` using `sh -c`, and confirm the terminated exit code is 3.
- **Clean up:** delete both pods with `oc delete pod --all` in your sandbox project.

---

## 12. Key Takeaways

- A container is a Linux process with namespaces, cgroups and SELinux around it, started from a read only image.
- OpenShift runs containers with CRI-O and an OCI runtime; use crictl on the node, podman on your laptop.
- The container spec sets image, command, env, ports, resources and probes inside a pod template.
- Terminated reason and exit code tell you why a container died; 137 usually means OOMKilled.
- Next up is **Labels & Selectors**, which shows how OpenShift finds the right pods for Services, Deployments and policies using simple key value tags.
