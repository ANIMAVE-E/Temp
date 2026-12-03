# Security Context

*Kubernetes › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-security-context

Advik was a platform engineer at an insurance company in Gurugram. The claims team ran a Java service on Kubernetes that accepted photos and PDFs of hospital bills from customers. It used an old image processing library, and in March a remote code execution bug in that library was made public. Nobody patched it for three weeks.

An attacker uploaded a crafted file and got a shell inside one of the claims pods. The container ran as root, its filesystem was writable, and it had the default set of Linux capabilities. The attacker downloaded a crypto miner into `/usr/local/bin`, started it, and repeated the trick on all 12 replicas. CPU on the nodes sat at 95%, the cluster autoscaler added 9 nodes, and by the time Advik traced it three days later the cloud bill had grown by ₹1.6 lakh. Patching the library was the first fix. The second fix, the one that would have turned this into a non event, was a few lines of YAML called a security context.

![Map of this topic. A black header node reads Security Context and points to a dashed box with six parts in two rows. Who the process is, user, group and non root. Proving it works, with id, touch and /proc. Pod vs container, defaults and overrides. Advik's breach, a miner and then a fix. Locking it down, with capabilities, seccomp and a read only filesystem. Interview questions, what they really ask.](../images/kubernetes-security-context/1796029314771-989031720.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Security Context Is

> 💡 **In one line**
> 
> A security context is the part of a pod or container spec that sets the Linux privileges its processes run with: which user and group, whether they may gain more privileges, which capabilities and system calls they keep, and whether the root filesystem is writable.

A container is just a Linux process on a node, isolated by namespaces and cgroups. Isolation decides what the process can see. The security context decides what the process is allowed to do. Without one, most images run as root (UID 0) inside the container, with a writable filesystem and capabilities such as `CHOWN`, `SETUID` and `NET_RAW`. If an attacker lands inside, they land with all of that.

RBAC, which you met in the last two topics, controls who can talk to the Kubernetes API. The security context controls the workload itself. You need both.

---

## 2. Pod Level and Container Level

You can set a `securityContext` in two places: under `spec` for the whole pod, and under each container. Pod level values are defaults for every container. Container level values override them for that one container.

![How settings are applied, from top to bottom. The pod securityContext sets defaults for all containers. The container securityContext, highlighted in yellow, overrides them where set. Together they give the effective settings: uid, capabilities, seccomp and filesystem. The kubelet and the container runtime, containerd or CRI-O, apply them. At the bottom, in black, the Linux process on the node runs with those limits.](../images/kubernetes-security-context/1796029315442-759196794.png)

*Pod level gives defaults. Container level wins when both set the same field.*

| Field | Where | What it does |
|---|---|---|
| runAsUser, runAsGroup | Pod and container | Numeric UID and primary GID of the process |
| runAsNonRoot | Pod and container | kubelet refuses to start the container if it would run as UID 0 |
| fsGroup | Pod only | Extra group added to processes; supported volumes are made group owned by it |
| fsGroupChangePolicy | Pod only | OnRootMismatch skips the slow recursive chown when ownership already matches |
| seccompProfile | Pod and container | RuntimeDefault blocks dangerous system calls |
| allowPrivilegeEscalation | Container only | false sets no_new_privs so setuid binaries cannot raise privileges |
| readOnlyRootFilesystem | Container only | Mounts the image filesystem read only |
| capabilities | Container only | drop and add Linux capabilities such as NET_BIND_SERVICE |
| privileged | Container only | true gives near full access to the host; avoid it |

There are also `seLinuxOptions` and `appArmorProfile` for clusters whose nodes use SELinux or AppArmor, and `supplementalGroups` and `sysctls` at pod level. You will meet them less often than the fields above.

---

## 3. Who the Process Runs As

Start with identity. `runAsUser` and `runAsGroup` override whatever `USER` the image declares. `runAsNonRoot: true` is a safety check: if the final UID would be 0, the kubelet refuses to start the container.

The best fix is in the image itself. Build it with a numeric non root user, so it is safe even without a security context.

```dockerfile
FROM eclipse-temurin:21-jre
RUN groupadd --system --gid 10001 app \
 && useradd --system --uid 10001 --gid app --no-create-home app
WORKDIR /app
COPY target/claims-api.jar app.jar
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
```

*Dockerfile for the claims API. The numeric USER lets the kubelet verify the container is not root.*

Use a number, not a name. If the image says `USER app` and the pod sets `runAsNonRoot: true` without `runAsUser`, the kubelet cannot map the name to a UID and refuses to start. If the image runs as root, you get this instead:

```bash
kubectl get pods -n claims
kubectl describe pod claims-api-6d8f7b9c4-kq2lm -n claims | tail -2
```

```plaintext
NAME                         READY   STATUS                       RESTARTS   AGE
claims-api-6d8f7b9c4-kq2lm   0/1     CreateContainerConfigError   0          41s
  Warning  Failed     12s (x5 over 41s)  kubelet            Error: container has runAsNonRoot and image will run as root (pod: "claims-api-6d8f7b9c4-kq2lm_claims(3f1c2a7e-9b1d-4c0e-8f52-6a1d2b7c9e10)", container: api)
  Normal   Pulled     12s (x5 over 41s)  kubelet            Container image "registry.example.com/claims-api:2.13.0" already present on machine
```

That is the check doing its job. It is far better to see this error in staging than to run root containers in production.

---

## 4. Locking Down What the Process Can Do

- **allowPrivilegeEscalation: false:** sets the Linux `no_new_privs` flag, so a setuid program like `su` or `sudo` cannot give the process more power than it started with.
- **capabilities.drop: ["ALL"]:** root's power in Linux is split into about 40 capabilities. Most web apps need none. Drop them all, then add back one only if needed, such as `NET_BIND_SERVICE` to bind a port below 1024.
- **seccompProfile: RuntimeDefault:** applies the container runtime's default seccomp filter, which blocks rarely needed and risky system calls such as `mount` and `kexec_load`.
- **readOnlyRootFilesystem: true:** the image's files cannot be changed. Attackers cannot drop binaries into `/usr/local/bin`. Give the app writable `emptyDir` volumes only where it really writes, such as `/tmp`.
- **privileged: false:** the default, but write it out. A privileged container can reach host devices and is close to root on the node.

> 💡 **Why read only matters so much**
> 
> Most real container attacks follow the same script: get a shell, download a tool, run it. A read only root filesystem with no capabilities and a non root user breaks the second step for most attackers, even when the app itself has a bug you have not patched yet.

---

## 5. Seeing It Work in a Demo Pod

This small pod sets everything at once, so you can check each setting from inside.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: sc-demo
spec:
  securityContext:
    runAsUser: 1000
    runAsGroup: 3000
    fsGroup: 2000
    runAsNonRoot: true
    seccompProfile:
      type: RuntimeDefault
  volumes:
    - name: data
      emptyDir: {}
  containers:
    - name: app
      image: busybox:1.36
      command: ["sh", "-c", "sleep 3600"]
      volumeMounts:
        - name: data
          mountPath: /data
      securityContext:
        allowPrivilegeEscalation: false
        readOnlyRootFilesystem: true
        capabilities:
          drop: ["ALL"]
```

*sc-demo.yaml*

```bash
kubectl apply -f sc-demo.yaml
kubectl exec sc-demo -- id
kubectl exec sc-demo -- touch /test
kubectl exec sc-demo -- sh -c 'touch /data/ok && ls -ln /data'
kubectl exec sc-demo -- grep -E 'CapEff|NoNewPrivs|Seccomp:' /proc/self/status
```

On a kind cluster the output looks like this; the date will differ.

```plaintext
pod/sc-demo created
uid=1000 gid=3000 groups=2000,3000
touch: /test: Read-only file system
command terminated with exit code 1
total 0
-rw-r--r--    1 1000     2000             0 Nov 30 06:12 ok
CapEff:	0000000000000000
NoNewPrivs:	1
Seccomp:	2
```

- `id` shows UID 1000 and GID 3000 from the pod spec, plus the fsGroup 2000.
- Writing to `/` fails because the root filesystem is read only, while `/data` works and the new file is group owned by 2000.
- `CapEff` is all zeros, so no capabilities are left. `NoNewPrivs: 1` comes from allowPrivilegeEscalation false, and `Seccomp: 2` means a seccomp filter is active.

---

## 6. Advik's Production Deployment

After the incident, Advik rewrote the claims Deployment. The Java app writes temporary files and uploads, so those two paths get small `emptyDir` volumes. Everything else is read only.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims
spec:
  replicas: 3
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
    spec:
      automountServiceAccountToken: false
      securityContext:
        runAsNonRoot: true
        runAsUser: 10001
        runAsGroup: 10001
        fsGroup: 10001
        fsGroupChangePolicy: OnRootMismatch
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: api
          image: registry.example.com/claims-api:2.14.0
          ports:
            - containerPort: 8080
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            privileged: false
            capabilities:
              drop: ["ALL"]
          volumeMounts:
            - name: tmp
              mountPath: /tmp
            - name: uploads
              mountPath: /var/claims/uploads
      volumes:
        - name: tmp
          emptyDir:
            sizeLimit: 256Mi
        - name: uploads
          emptyDir:
            sizeLimit: 2Gi
```

*claims-api.yaml: identity at pod level, lock down at container level.*

The app listens on 8080, so it needs no capabilities. `automountServiceAccountToken: false` is not part of the security context, but it is a good partner: the pod never calls the Kubernetes API, so it should not carry a token an attacker could steal.

1. **Fix the image:** add a numeric `USER 10001` and rebuild.
2. **Add pod level identity:** runAsNonRoot, runAsUser, runAsGroup, fsGroup and RuntimeDefault seccomp.
3. **Add container lock down:** no privilege escalation, read only root, drop ALL capabilities.
4. **Find writable paths:** run the app in staging, watch for `Read-only file system` errors, and mount `emptyDir` only there.
5. **Roll out and verify:** `kubectl exec` into one pod and run `id` and the `/proc/self/status` check.

A month later an outside penetration testing firm replayed the same exploit against staging, which still had the old library on purpose. They got a shell as UID 10001. Downloading the miner failed with `Read-only file system`, and `/tmp` was capped at 256 MiB. Their report marked the finding as contained. The node count stayed flat, and so did the bill.

![Two outcomes of the same attack. At the top, an attacker gets a shell through a library bug. On the left, a grey default pod running as root with a writable filesystem and full capabilities leads to a grey box: miner installed, runs for three days. On the right, a yellow hardened pod running as uid 10001 with a read only filesystem leads to a black box: writes fail, attack contained.](../images/kubernetes-security-context/1796029316176-340911794.png)

*The same bug, two very different bills.*

---

## 7. Myth vs Reality

**✅ Pros**

- Reality: root inside a container is still a risky starting point if the container escapes or mounts host paths.
- Reality: a security context limits damage even while a known bug is waiting to be patched.
- Reality: most apps run fine with all capabilities dropped and a read only root plus emptyDir.
- Reality: Kubernetes does not apply RuntimeDefault seccomp to pods by default unless you set it or enable the kubelet's seccomp default.

**❌ Cons**

- Myth: root in a container is harmless because it is isolated.
- Myth: patching libraries is enough, so security contexts are optional.
- Myth: read only filesystems break every real application.
- Myth: every pod already gets a seccomp profile automatically.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Read only root with no writable /tmp | Java, Python and nginx crash on startup | Mount emptyDir at /tmp and other write paths |
| USER with a name, not a number | runAsNonRoot cannot verify it and the pod will not start | Use a numeric USER or set runAsUser |
| Setting privileged: true to fix a permission error | The container gets near root access to the node | Find the exact file or capability the app needs |
| fsGroup on a huge volume | Pods take minutes to start while files are chowned | Set fsGroupChangePolicy: OnRootMismatch |
| Dropping ALL and binding port 80 | bind fails with permission denied | Listen on 8080, or add only NET_BIND_SERVICE |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a security context? | Process privileges for pods and containers: user, group, caps, seccomp, filesystem |
| Pod level vs container level? | Pod sets defaults; container overrides; some fields exist only at one level |
| What does runAsNonRoot do? | kubelet refuses to start a container that would run as UID 0 |
| What does allowPrivilegeEscalation false do? | Sets no_new_privs so setuid binaries cannot raise privileges |
| How do you harden a pod quickly? | Non root UID, drop ALL, no escalation, read only root, RuntimeDefault seccomp |

#### A weak answer and a strong one

> Security context is used for security in Kubernetes. You can set runAsUser so it does not run as root.

> A security context sets the Linux privileges a container runs with. At pod level I set runAsNonRoot, a numeric runAsUser, fsGroup and RuntimeDefault seccomp. At container level I set allowPrivilegeEscalation false, readOnlyRootFilesystem true and drop ALL capabilities, then add emptyDir volumes where the app writes. After a crypto miner incident, I verified it with id and /proc/self/status, and a later pentest of the same bug could not write a single binary.

The strong answer lists the actual fields, explains the levels and shows how the candidate proved it worked.

---

## 10. Try This Today

A free kind or minikube cluster is enough. Plan for 20 minutes.

- **Run the demo:** apply `sc-demo.yaml` from section 5 and run the four `kubectl exec` checks.
- **Compare with defaults:** run `kubectl run plain --image=busybox:1.36 -- sleep 3600`, then `kubectl exec plain -- id` and the same `/proc/self/status` grep. Note the UID and the CapEff value.
- **Break it on purpose:** run nginx:1.27 with `runAsNonRoot: true` and read the error in `kubectl describe pod`.
- **Fix it:** switch to an unprivileged nginx image that listens on 8080 and runs as a non root UID, and confirm it starts.

---

## 11. Key Takeaways

- A security context sets the Linux privileges of pods and containers.
- Pod level sets defaults; container level overrides; some fields live at only one level.
- Run as a numeric non root UID, and let runAsNonRoot enforce it.
- Drop ALL capabilities, block privilege escalation, use RuntimeDefault seccomp and a read only root.
- Check it from inside with id, a test write and /proc/self/status.
- Next up is **Pod Security Standards**, which define the Privileged, Baseline and Restricted levels and let a namespace reject pods whose security context is too weak.
