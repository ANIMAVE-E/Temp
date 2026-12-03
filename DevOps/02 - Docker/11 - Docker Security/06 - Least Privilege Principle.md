# Least Privilege Principle

*Docker › Docker Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-least-privilege-principle

Vanya was a platform engineer at a lending fintech in Pune. The company ran 38 containers across 6 EC2 hosts, and a large private bank was about to sign a ₹40 crore co-lending deal with them. Before signing, the bank sent an outside firm to run a penetration test. Vanya expected a few warnings about TLS versions. The report that came back two days later had a red first page.

The tester had found a template injection bug in the invoice PDF service and used it to run commands inside its container. The first command, `id`, printed `uid=0(root)`. The container also had `/var/run/docker.sock` mounted, copied years ago from a monitoring agent's compose file. In under 20 minutes the tester used that socket to list every container on the host and read the database password from the payments container's environment. The summary table was worse: 31 of 38 containers ran as root, 4 had the Docker socket mounted, and 2 ran with `--privileged`. The bank gave the team 30 days.

Every one of those settings was a default, or a line copied from a blog that "just worked".

![Map of this topic. A black header node labelled Least Privilege Principle points to a dashed box with six parts. Top row: the principle, only what the job needs, in yellow. Default powers, root plus 14 capabilities. Capabilities, drop ALL and add back one. Bottom row: escalation and seccomp, close the side doors, in yellow. Dangerous flags, privileged and docker.sock. Interview questions, what they really ask, in grey.](../images/docker-least-privilege-principle/1796028165565-375483561.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Least Privilege Means for Containers

> 💡 **In one line**
> 
> Least privilege means a container gets exactly the user, Linux capabilities, system calls, files, devices and host access its job needs, and nothing more, so a bug in the app gives an attacker as little as possible.

The idea is decades older than Docker. A cashier gets the key to the till, not the bank vault. Containers simply add new knobs for the same rule.

The important shift is in the question you ask. Teams ask "what does this container need to work?" Least privilege also asks "what can it do that it never uses?" Everything in that second list is a gift to whoever breaks in.

> Assume the app will be broken into one day. Least privilege decides how bad that day is.

---

## 2. What a Default Container Is Allowed to Do

A plain `docker run` is already safer than a normal process on the host. Docker uses namespaces, applies a default seccomp profile and removes many dangerous capabilities. But it still leaves a lot switched on, because Docker has to run thousands of different images without breaking them.

- **User:** root (UID 0) unless the image sets `USER` or you pass `--user`. Without user namespaces this is the same UID 0 the host kernel knows.
- **Capabilities:** 14 Linux capabilities stay on, including `CHOWN`, `DAC_OVERRIDE`, `SETUID`, `SETGID`, `NET_RAW` and `MKNOD`.
- **Filesystem:** the container's root filesystem is writable.
- **Resources:** no memory, CPU or process count limit.

You can see the capability set from inside any container by reading the kernel's view of the process.

```bash
docker run --rm alpine:3.22 grep Cap /proc/self/status
```

*Each line is a bit mask. CapEff is the set the process can use right now.*

```plaintext
CapInh:	0000000000000000
CapPrm:	00000000a80425fb
CapEff:	00000000a80425fb
CapBnd:	00000000a80425fb
CapAmb:	0000000000000000
```

The mask `a80425fb` is Docker's default set. The `capsh` tool from the libcap package turns it into names. This output is from an Ubuntu 24.04 host with `libcap2-bin` installed.

```bash
capsh --decode=00000000a80425fb
```

```plaintext
0x00000000a80425fb=cap_chown,cap_dac_override,cap_fowner,cap_fsetid,cap_kill,cap_setgid,cap_setuid,cap_setpcap,cap_net_bind_service,cap_net_raw,cap_sys_chroot,cap_mknod,cap_audit_write,cap_setfcap
```

`DAC_OVERRIDE` lets root ignore file permissions. `NET_RAW` lets a process craft raw packets, which is useful for spoofing on a shared network. A Node.js or Java API needs none of these.

---

## 3. Drop Every Capability, Then Add Back Only What Is Needed

The safest pattern is to start from zero with `--cap-drop ALL`. Running as a non-root user matters here too: a non-root process starts with an empty effective set anyway, while the bounding set still limits anything it could gain later.

```bash
docker run --rm --cap-drop ALL alpine:3.22 grep CapEff /proc/self/status
docker run --rm --user 10001:10001 alpine:3.22 grep -E 'CapEff|CapBnd' /proc/self/status
```

```plaintext
CapEff:	0000000000000000
CapEff:	0000000000000000
CapBnd:	00000000a80425fb
```

Most API services work fine with every capability dropped. Some images do not, and the logs tell you which capability is missing. The official nginx image starts as root and switches its workers to the nginx user, so with everything dropped it fails on startup with a line like this:

```plaintext
nginx: [emerg] chown("/var/cache/nginx/client_temp", 101) failed (1: Operation not permitted)
```

You add back one capability at a time until the service starts and passes its tests. For the official nginx image that usually ends at three.

```bash
docker run -d --name web -p 8080:80 \
  --cap-drop ALL \
  --cap-add CHOWN --cap-add SETUID --cap-add SETGID \
  nginx:1.27
```

*Every `--cap-add` should have a reason you can say out loud. Here the master process changes file ownership and switches user.*

An even better fix is an image that never needs root, such as `nginxinc/nginx-unprivileged`, which listens on port 8080 as UID 101 and runs with zero capabilities.

![Decision loop from top to bottom. A yellow node, start strict, cap-drop ALL and a non-root user. Then a white node, run real tests: start, health check and traffic. Then a decision diamond, permission error in the logs? If yes, a yellow node, add one capability, the one the error names, which loops back to run real tests. If no, a black node, ship and document a reason for each capability.](../images/docker-least-privilege-principle/1796028167171-421053748.png)

*The drop all, add back loop. You only stop when the tests pass with the smallest set.*

---

## 4. Close the Side Doors: no-new-privileges and Seccomp

A non-root user with no capabilities can still try to climb back up. The classic route is a **setuid binary** such as `su` or `passwd`, which runs with its owner's rights instead of the caller's. If a base image ships one with a bug, an attacker can use it to become root again.

```bash
docker run --rm --security-opt no-new-privileges=true --user 10001 myorg/invoice-pdf:2.4.1
```

*The kernel flag no_new_privs stops any child process from gaining privileges through setuid or file capabilities.*

**Seccomp** works one level lower. It filters which system calls a process can make at all. Docker's default profile blocks dozens of calls a normal app never needs, such as `reboot`, `mount` and `kexec_load`. It is on by default, so the main rule is simple: never turn it off with `--security-opt seccomp=unconfined` to make an error go away.

```bash
docker info --format '{{.SecurityOptions}}'
```

```plaintext
[name=apparmor name=seccomp,profile=builtin name=cgroupns]
```

That output is from Docker Engine on Ubuntu 24.04 and confirms the built in seccomp profile and AppArmor are active. Red Hat family hosts show SELinux instead.

---

## 5. Flags and Mounts That Break Least Privilege

Some options undo most of the work above in a single line. Treat each one as a design decision that needs a review, never as a quick fix.

| Option | What it really grants | Safer alternative |
|---|---|---|
| --privileged | All capabilities, all host devices, no seccomp or AppArmor | Add the one capability or device the tool needs |
| -v /var/run/docker.sock:/var/run/docker.sock | Full control of the Docker daemon, which equals root on the host | A read only API proxy, or an agent that reads cgroup files |
| --pid=host | See and signal every process on the host | Keep the default private PID namespace |
| --network host | Bind any host port and sniff host traffic | Publish only the ports needed with -p |
| -v /:/host | The entire host filesystem | Mount one specific folder, read only with :ro |
| --cap-add SYS_ADMIN | Mounts, namespaces and much more, nearly root | Find the narrower capability or redesign |
| --security-opt seccomp=unconfined | Every system call the kernel offers | A custom profile that allows the one missing call |

> **Note**
> 
> Mounting the Docker socket was the single worst finding in Vanya's report. Anyone who can talk to that socket can start a new container with the host's root filesystem mounted, so it is root on the host with extra steps.

---

## 6. Least Privilege as Config: Compose and Kubernetes

Flags on a `docker run` line get lost. Writing them into Compose or Kubernetes files puts them in code review and in Git history. Here is the invoice service in Compose.

```yaml
services:
  invoice-pdf:
    image: myorg/invoice-pdf:2.4.1
    user: "10001:10001"
    read_only: true
    tmpfs:
      - /tmp
    cap_drop:
      - ALL
    security_opt:
      - no-new-privileges:true
    mem_limit: 512m
    cpus: 1.0
    pids_limit: 200
    ports:
      - "8085:8085"
```

*Non-root, read only root filesystem with a tmpfs for scratch files, no capabilities, no escalation, and limits on memory, CPU and processes.*

The same ideas map to a pod's `securityContext`. One difference matters: Kubernetes does not apply a seccomp profile unless the kubelet is configured to, so you set `RuntimeDefault` yourself.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: invoice-pdf
spec:
  replicas: 2
  selector:
    matchLabels:
      app: invoice-pdf
  template:
    metadata:
      labels:
        app: invoice-pdf
    spec:
      automountServiceAccountToken: false
      securityContext:
        runAsNonRoot: true
        runAsUser: 10001
        runAsGroup: 10001
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: app
          image: myorg/invoice-pdf:2.4.1
          ports:
            - containerPort: 8085
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop:
                - ALL
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
          volumeMounts:
            - name: tmp
              mountPath: /tmp
      volumes:
        - name: tmp
          emptyDir: {}
```

*This shape passes the Kubernetes Restricted Pod Security Standard. automountServiceAccountToken: false removes an API token the app never uses.*

![Layers an attacker must pass, from top to bottom. A white node, attacker runs code through a bug in the PDF service. A yellow node, non-root user, UID 10001 that owns almost nothing. A yellow node, capabilities dropped, no chown and no raw sockets. A white node, escalation blocked by no-new-privileges and seccomp. A white node, read only root filesystem and limits, nothing to plant and no hogging. At the bottom a black node, host stays safe and the damage stays inside.](../images/docker-least-privilege-principle/1796028166371-862473916.png)

*Each control closes a different gap. Together they turn a break in into a small, contained event.*

---

## 7. Vanya's Fix, Step by Step

Vanya did not try to harden 38 containers in one go. The first job was an honest inventory.

```bash
docker ps --quiet | xargs docker inspect --format '{{.Name}} user={{.Config.User}} privileged={{.HostConfig.Privileged}} capdrop={{.HostConfig.CapDrop}}'
```

*An empty user= means the container runs as root.*

```plaintext
/invoice-pdf user= privileged=false capdrop=[]
/payments-api user= privileged=false capdrop=[]
/node-agent user= privileged=true capdrop=[]
/kyc-worker user=1000 privileged=false capdrop=[]
```

```bash
docker ps --quiet | xargs docker inspect --format '{{.Name}} {{range .Mounts}}{{.Source}} {{end}}' | grep docker.sock
```

```plaintext
/invoice-pdf /var/run/docker.sock /srv/invoices
/node-agent /var/run/docker.sock
```

1. **Remove host level access first:** the socket mounts and `--privileged` went from every app container. Only the monitoring agent kept read only access, through a socket proxy that allows only list and inspect calls.
2. **Add a numeric USER to every Dockerfile:** `USER 10001:10001`, with file ownership fixed at build time using `COPY --chown`.
3. **Drop ALL capabilities:** 33 services worked straight away. The nginx gateways needed three back, as shown earlier.
4. **Add no-new-privileges, read only root and limits:** through one shared Compose snippet every service extended.
5. **Fail the build on regressions:** a CI check rejected any compose file with `privileged: true` or a `docker.sock` mount.

Three weeks later the bank's testers came back. The team deliberately deployed a build of the invoice service with the template bug still in it, so the containment itself could be tested. The tester got a shell again, as UID 10001. `apk add` failed, writing outside `/tmp` failed, there was no socket and no setuid route up. The report listed the bug as contained, and the deal was signed on schedule.

> 💡 **What changed**
> 
> The app bug was still there in that test build. What changed was everything around it. Least privilege does not stop the first break in. It decides that the break in stays a small problem instead of becoming a host takeover.

---

## 8. Common Myths

**✅ Pros**

- Reality: Docker's defaults are a compromise so that most images run. They are a floor, not a target.
- Reality: a non-root user still benefits from dropped capabilities, no-new-privileges and seccomp. Each closes a different gap.
- Reality: most API services run with zero capabilities, and adding them back takes minutes.
- Reality: an internal service is still one dependency bug away from running an attacker's code.

**❌ Cons**

- Myth: containers are isolated, so the defaults are secure enough.
- Myth: once the app runs as non-root, nothing else matters.
- Myth: dropping capabilities breaks everything and wastes days.
- Myth: internal services never see attackers, so hardening them is pointless.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using --privileged to fix a permission error | The container gets every capability and every device | Read the error and add the one capability it names |
| Mounting docker.sock for convenience | Anyone in the container controls the host | Use a filtered socket proxy or a different design |
| Disabling seccomp when one call fails | Every blocked system call opens up at once | Allow that one call in a custom profile |
| Setting USER but leaving app files writable by it | An attacker can rewrite the app code | Keep code owned by root and readable by the app user |
| Hardening by hand on each server | Settings drift and new services start insecure | Put the rules in Compose or Kubernetes files and check them in CI |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is least privilege for a container? | User, capabilities, syscalls, filesystem, devices and host access limited to what the job needs |
| Why is mounting docker.sock dangerous? | It gives control of the daemon, which can start a container with the host root mounted |
| What does --cap-drop ALL do? | Clears the capability sets so even root inside has no special kernel powers |
| What does no-new-privileges prevent? | Gaining privileges through setuid binaries or file capabilities after start |
| How do you enforce this in Kubernetes? | securityContext fields and the Restricted Pod Security Standard on the namespace |

#### A weak answer and a strong one

> Least privilege means we don't run containers as root.

> Least privilege means each container gets only what its job needs. I run it as a numeric non-root user, drop all capabilities and add back only the ones the logs ask for, set no-new-privileges, keep the default seccomp profile, use a read only root filesystem and set limits. I never mount the Docker socket into app containers. In Kubernetes the same rules live in securityContext and we enforce the Restricted profile per namespace.

---

## 11. Try This Today

You need Docker Desktop or Docker Engine and about 20 minutes. Nothing here costs money.

- **See the default set:** run `docker run --rm alpine:3.22 grep Cap /proc/self/status` and note CapEff.
- **Drop everything:** repeat with `--cap-drop ALL` and confirm CapEff is all zeros.
- **Watch nginx fail and recover:** run `docker run --rm --cap-drop ALL nginx:1.27`, read the error, then add capabilities one at a time until it starts.
- **Audit your own machine:** run the `docker inspect` loop from section 7 and list every container that runs as root or mounts the socket.

---

## 12. Key Takeaways

- Least privilege means a container gets only the access its job needs, across user, capabilities, syscalls, files, devices and host access.
- Docker's defaults run as root with 14 capabilities; start from --cap-drop ALL and add back only what the logs name.
- no-new-privileges and the default seccomp profile close the routes a non-root attacker would use to climb back up.
- --privileged, docker.sock mounts and host namespaces undo almost everything, so each one needs a real review.
- Write the rules into Compose and Kubernetes files and check them in CI so new services start safe.
- Next up is **Image Size Optimization**, which shows how to shrink images so they pull faster, cost less to store and carry fewer packages to patch.
