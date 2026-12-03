# Non-Root Containers

*Security (DevSecOps) › Container & Kubernetes Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-non-root-containers

Samar was the only platform engineer at a healthtech startup in Pune. The company ran 38 microservices on an Amazon EKS cluster, and a large hospital chain was about to sign a contract worth ₹1.2 crore a year. Before signing, the hospital sent a penetration tester. The tester found an old image parsing library in the report upload service, used it to get a shell inside the container, and typed `id`. The answer was `uid=0(root)`.

From there it got worse. As root, the tester installed curl and nmap with `apt-get`, edited the app's own Python files so every upload was copied to an outside server, and read a hostPath volume that held logs from every pod on that node, including patient IDs. The report said 31 of the 38 services ran as root. The hospital gave Samar 14 days to fix it or lose the deal. Samar had heard the phrase "do not run containers as root" many times but had never actually done anything about it.

![Map of this topic. A black header node, Non-Root Containers, points to six parts inside a dashed box. Why root is risky, UID 0 is UID 0. Kubernetes enforcement with runAsNonRoot and Pod Security Admission. Check the user with id and docker inspect. OpenShift random UIDs and group 0 permissions. USER in the Dockerfile with a numeric UID and correct file owners. And interview questions, what they really ask.](../images/security-devsecops-non-root-containers/1796026056305-883045923.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Non-Root Container Is

> 💡 **In one line**
> 
> A non-root container is one whose main process runs as an ordinary Linux user with a non zero UID, so that if an attacker takes over the process, they get the limited rights of that user instead of the full power of root.

A container is not a tiny virtual machine. It is a normal Linux process on the host, isolated with namespaces and limited with cgroups. Unless you turn on user namespaces, the kernel sees the same UID inside and outside the container. So **root in the container is UID 0 on the host kernel**. Docker trims some of that power by dropping most Linux capabilities, but root still owns every file in the image, can install packages, and can write to anything mounted into the container.

Most official base images such as `python`, `nginx` and `ubuntu` start as root by default, because that makes building them easy. Running as root is therefore the default you have to change on purpose, not something that happens by accident.

---

## 2. Why Root Inside a Container Is Risky

Running as non-root does not stop an attacker from breaking into your app. It decides how much damage they can do after they get in.

![Two paths after an app process is exploited and the attacker gets a shell. Left path: the process runs as UID 0, the same UID the host kernel sees, highlighted in yellow, and the attacker can install tools, edit the code and write to host mounts, shown in grey. Right path: the process runs as UID 10001, an ordinary unprivileged user, and the attacker is boxed in with permission denied almost everywhere, shown as the black outcome node.](../images/security-devsecops-non-root-containers/1796026057312-301529375.png)

*The bug is the same on both paths. Only the user decides how far it goes.*

| What the attacker tries | As root (UID 0) | As UID 10001 |
|---|---|---|
| apt-get install nmap | Works, the package database is writable | Fails with permission denied |
| Edit the app's own code in /app | Works, root owns the files | Fails if the code is owned by root |
| Write to a hostPath mount | Writes as root on the node's disk | Only where that UID has permission |
| Use a kernel bug to escape | Lands as root on the node | Lands as an ordinary user, far less useful |
| Change file owners with chown | Allowed by the CHOWN capability | Not allowed |

Several real container escape bugs over the years, such as the runc flaw CVE-2019-5736, needed the container process to run as root. A non-root user simply closes that door for a whole class of attacks.

---

## 3. Check Who Your Container Runs As

Before fixing anything, Samar measured. These commands answer the question in seconds. The outputs below are from Docker Engine 27 on an Ubuntu 24.04 laptop and an EKS cluster; your image names will differ.

#### Ask the image what user it is configured with

```bash
docker image inspect --format 'user=[{{.Config.User}}]' nginx:1.27 registry.example.com/reports:2.0
```

*Empty brackets mean no USER instruction, so the container starts as root.*

```plaintext
user=[]
user=[10001:10001]
```

#### Ask a running container directly

```bash
docker run --rm nginx:1.27 id
kubectl exec -n reports deploy/reports -- id
```

```plaintext
uid=0(root) gid=0(root) groups=0(root)
uid=10001(app) gid=10001(app) groups=10001(app)
```

The first line is the stock nginx image running as root. The second is the fixed reports service. Samar ran the `kubectl exec` check across every deployment with a small loop and pasted the list into a spreadsheet: 31 rows said `uid=0`.

---

## 4. Setting USER in the Dockerfile

The fix starts in the image. Create a dedicated user, keep the code owned by root so the app cannot change it, give the app write access only where it truly needs it, and switch users before the process starts.

```dockerfile
FROM python:3.12-slim
RUN groupadd --system --gid 10001 app \
 && useradd --system --uid 10001 --gid app --no-create-home --shell /usr/sbin/nologin app
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
RUN mkdir /app/uploads && chown 10001:10001 /app/uploads
USER 10001:10001
EXPOSE 8080
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "--workers", "3", "app:app"]
```

*The report upload service after the fix. hadolint passes it with no warnings.*

- **groupadd and useradd:** create a system user with a fixed UID and GID of 10001, no home directory and no login shell.
- **COPY . .:** runs before `USER`, so the code stays owned by root and is only readable by the app. An attacker cannot rewrite it.
- **chown on /app/uploads:** is the one folder the app must write to, so only that folder belongs to UID 10001.
- **USER 10001:10001:** uses numbers, not the name `app`. Kubernetes can only prove a user is non-root when it is numeric.
- **Port 8080:** is used instead of 80. Ports below 1024 traditionally need root or the `NET_BIND_SERVICE` capability, and some runtimes allow them for non-root users while others do not, so a high port works everywhere.

> **Note**
> 
> Several images already ship a non-root user: `node` images have `node` with UID 1000, `nginxinc/nginx-unprivileged` listens on 8080, and distroless images offer a `:nonroot` tag that runs as UID 65532. Check before creating your own.

---

## 5. Enforcing It in Kubernetes

A good Dockerfile is not enough, because someone can always deploy an old image. Kubernetes lets you refuse to start root containers at two levels.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reports
  namespace: reports
spec:
  replicas: 3
  selector:
    matchLabels:
      app: reports
  template:
    metadata:
      labels:
        app: reports
    spec:
      securityContext:
        runAsNonRoot: true
        runAsUser: 10001
        runAsGroup: 10001
        fsGroup: 10001
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: reports
          image: registry.example.com/reports:2.0
          ports:
            - containerPort: 8080
          securityContext:
            allowPrivilegeEscalation: false
            capabilities:
              drop: ["ALL"]
```

*Pod and container securityContext for the reports service. kubeconform and yamllint pass it.*

- **runAsNonRoot: true:** tells the kubelet to refuse to start the container if it would run as UID 0.
- **runAsUser and runAsGroup:** set the UID and GID even if the image says something else.
- **fsGroup:** makes mounted volumes group owned by 10001 so the app can write to them.
- **allowPrivilegeEscalation: false:** blocks setuid binaries like sudo from gaining more rights.
- **capabilities drop ALL:** removes every Linux capability, including the ones Docker grants by default.

Then Samar labelled every application namespace with the **restricted** Pod Security Standard, which is enforced by the built in Pod Security Admission controller.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: reports
  labels:
    pod-security.kubernetes.io/enforce: restricted
    pod-security.kubernetes.io/enforce-version: latest
    pod-security.kubernetes.io/warn: restricted
```

![How a non-root setting travels to a running container, in two rows. First row: the Dockerfile sets USER 10001:10001, the pod securityContext sets runAsNonRoot true, and Pod Security Admission runs the restricted check for the namespace, highlighted in yellow. Second row: the kubelet checks the image user, highlighted in yellow, and the container starts as UID 10001, shown as the black outcome node.](../images/security-devsecops-non-root-containers/1796026057943-593204882.png)

*Three layers check the same thing, so one mistake does not reach production.*

When a team applied an old manifest with no securityContext to the restricted namespace, this is what `kubectl apply` printed on the EKS 1.31 cluster:

```plaintext
Warning: would violate PodSecurity "restricted:latest": allowPrivilegeEscalation != false (container "reports" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "reports" must set securityContext.capabilities.drop=["ALL"]), runAsNonRoot != true (pod or container "reports" must set securityContext.runAsNonRoot=true), seccompProfile (pod or container "reports" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")
deployment.apps/reports configured
```

The Deployment object is accepted, but its ReplicaSet cannot create pods. If a pod passes admission but the image user turns out to be root, the kubelet stops it instead:

```plaintext
NAME                       READY   STATUS                       RESTARTS   AGE
reports-6d9f7c8b5d-x2kqp   0/1     CreateContainerConfigError   0          14s

Warning  Failed  12s (x3 over 14s)  kubelet  Error: container has runAsNonRoot and image will run as root (pod: "reports-6d9f7c8b5d-x2kqp_reports(4f1c2a9e-8b3d-4c1e-9f6a-2d7b5e0c1a33)", container: reports)
```

---

## 6. OpenShift and Random UIDs

OpenShift goes one step further. Its default `restricted-v2` Security Context Constraint ignores the UID in your image and runs the container with a random UID from a range assigned to the project, such as 1000680000, with the root group (GID 0) as a supplementary group. An image that only works for UID 10001 will crash there with permission denied.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
RUN mkdir /app/uploads \
 && chgrp -R 0 /app/uploads \
 && chmod -R g=u /app/uploads
USER 10001
EXPOSE 8080
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
```

*The OpenShift friendly pattern: give group 0 the same rights as the owner on writable folders.*

```plaintext
uid=1000680000(1000680000) gid=0(root) groups=0(root),1000680000
```

Belonging to group 0 is not the same as being root. The group only grants file permissions, not capabilities, so the `chmod g=u` trick is safe and is what Red Hat's own image guidelines recommend.

| Approach | Who the process is | Where you meet it | Main catch |
|---|---|---|---|
| Default root image | UID 0, same as host | Most official base images | Biggest blast radius |
| USER in Dockerfile | Fixed UID like 10001 | Any runtime | Old images can still run as root |
| runAsNonRoot in Kubernetes | Whatever the image or spec says, never 0 | Kubernetes and EKS, AKS, GKE | Named users cannot be verified |
| OpenShift restricted-v2 | Random UID per project, group 0 | OpenShift | Writable paths need group 0 rights |
| User namespaces | Root inside maps to an unprivileged host UID | Rootless Docker and Podman, Kubernetes hostUsers: false | Needs newer kernels and runtime support |

---

## 7. Samar's Fix, Step by Step

With 14 days on the clock, Samar did not fix 31 services by hand one at a time. The work followed a plan.

1. **Measure:** list every deployment with its UID using `kubectl exec ... -- id`, and note which ones write to disk.
2. **Fix the base images:** add the user and `USER 10001:10001` to the two shared base images most services built from.
3. **Move ports:** change four services from port 80 to 8080 and update their Service objects with `targetPort: 8080`.
4. **Fix writable paths:** chown upload and cache folders, and mount an `emptyDir` where an app wrote to a temp folder.
5. **Remove the hostPath:** replace the shared log mount with stdout logging and the cluster's log agent.
6. **Warn first, then enforce:** set `pod-security.kubernetes.io/warn: restricted` for three days, read the warnings, then switch on `enforce`.

On day 13 the tester came back and used the same library bug. The shell opened, and `id` printed `uid=10001(app)`. `apt-get install nmap` failed with a lock file permission error, the Python files were read only, and there was no hostPath left to read. The finding was closed and the contract was signed.

> 💡 **What changed**
> 
> The vulnerable library was still there on day 13; it was patched the following week. What changed was the blast radius. Non-root did not stop the break in, it made the break in nearly worthless.

---

## 8. Common Myths

**✅ Pros**

- Reality: root in a container is UID 0 to the host kernel unless user namespaces remap it.
- Reality: most apps need only a few writable folders, and fixing them takes minutes.
- Reality: non-root is one layer; you still patch images and drop capabilities.
- Reality: Kubernetes can check runAsNonRoot only when the image user is numeric.

**❌ Cons**

- Myth: containers are isolated, so root inside is harmless.
- Myth: my app will break everywhere if it is not root.
- Myth: once the container is non-root, the app is secure.
- Myth: USER appuser is just as good as USER 10001.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| USER with a name only | Kubernetes cannot verify it and refuses to start | Use a numeric UID and GID |
| chown -R on all of /app | The attacker can rewrite your code | Keep code root owned, chown only writable folders |
| Putting USER before RUN apt-get | The build fails with permission denied | Install packages first, switch user last |
| Listening on port 80 | Bind fails on some runtimes | Listen on 8080 and map it in the Service |
| Enforcing restricted on day one | Pods stop starting across the cluster | Run in warn mode first and fix what it reports |

---

## 10. Interview Questions on This Topic

This comes up in almost every DevSecOps and Kubernetes security round, often as a follow up to a Dockerfile review.

| Question | What a strong answer includes |
|---|---|
| Why not run containers as root? | Shared kernel, UID 0 on the host, escape bugs, writable host mounts |
| How do you make an image non-root? | Create a user, keep code root owned, USER with numeric UID last |
| What does runAsNonRoot do? | Kubelet refuses UID 0 and fails with CreateContainerConfigError |
| How do you enforce it cluster wide? | Pod Security Admission restricted label, warn mode before enforce |
| Why do images break on OpenShift? | Random UID with group 0, so writable paths need group rights |

#### A weak answer and a strong one

> We should not run containers as root because it is not secure. I add USER in the Dockerfile.

> Containers share the host kernel, so root inside is UID 0 to that kernel unless user namespaces are on. I create a user with a fixed UID like 10001, keep the code owned by root, chown only the folders the app writes to and set USER 10001:10001 last. In Kubernetes I add runAsNonRoot, drop all capabilities and label namespaces with the restricted Pod Security Standard, in warn mode first. On a past project that turned a pentester's shell from root into an ordinary user who could not install tools or edit code.

The strong answer explains the reason, covers image and cluster, mentions the rollout plan and ends with a real result.

---

## 11. Try This Today

Everything here runs on a laptop with Docker and a free local cluster such as kind or minikube, in about 30 minutes.

- **Check a stock image:** run `docker run --rm python:3.12-slim id` and see root.
- **Build a non-root image:** copy the Dockerfile from section 4 with a tiny Flask app, build it and run `id` again.
- **Try to misbehave:** `docker run --rm -it yourimage sh`, then try `apt-get update` and `touch /app/x` and read the errors.
- **Enforce in a cluster:** create the namespace from section 5, deploy `nginx:1.27` into it and read the PodSecurity warning.
- **Fix it:** switch to `nginxinc/nginx-unprivileged` with the full securityContext and watch the pod reach Running.

---

## 12. Key Takeaways

- Containers share the host kernel, so root inside a container is UID 0 to that kernel unless user namespaces remap it.
- Create a dedicated user, keep code owned by root, chown only writable folders and set a numeric USER last.
- In Kubernetes, use runAsNonRoot, allowPrivilegeEscalation false and drop ALL capabilities.
- Enforce cluster wide with the restricted Pod Security Standard, in warn mode first.
- On OpenShift, expect a random UID with group 0 and give group 0 rights on writable paths.
- Next up is **Read-Only Filesystem**, which locks the container's root filesystem so even a non-root attacker cannot drop files or change binaries.
