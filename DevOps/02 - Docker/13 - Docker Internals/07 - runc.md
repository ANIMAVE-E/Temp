# runc

*Docker › Docker Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-runc

In February 2024, Vanya was a DevOps engineer at a payments company in Chennai. The platform ran on 180 EC2 hosts with Docker plus two EKS clusters, about 260 different container images in all. On a Thursday morning the security team forwarded an advisory for CVE-2024-21626, nicknamed Leaky Vessels, a container escape in something called runc. The company's own policy gave critical fixes 72 hours.

The first plan from the team lead was to rebuild and redeploy all 260 images on new base images. That meant two full days of CI, a freeze on feature releases and a lot of nervous deployments. Halfway through the first day Vanya asked a simple question: where does runc actually live? The answer was not inside any image. It was a single binary on each host, and the real fix took about 5 hours. This topic is about that binary.

![Map of this topic. At the top, in black, the header runc. Below it six parts in two rows: what runc is, the runtime at the bottom of the stack. runc by hand, with spec, run, create and start. The OCI bundle, rootfs and config.json. Vanya's CVE patch, because runc lives on the host. What runc does with namespaces and cgroups. And alternatives such as crun, gVisor and Kata.](../images/docker-runc/1796028584259-750033328.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What runc Is

> 💡 **In one line**
> 
> runc is a small command line tool that creates and starts a container from an OCI bundle by setting up Linux namespaces, cgroups and security settings and then executing the container's process, after which runc itself exits.

In the last topic, containerd handed the actual container creation to a shim, and the shim called runc. runc sits at the very bottom of the stack. It knows nothing about Docker, images, registries or Kubernetes. It receives a directory and a JSON file, and turns them into an isolated Linux process.

runc began as libcontainer inside Docker. In 2015 Docker donated it to the newly formed **Open Container Initiative**, and it became the reference implementation of the **OCI Runtime Specification**. It is written in Go and is the default low level runtime for Docker, containerd and CRI-O.

> Everything above runc decides what container to run. runc is the one that actually builds it.

---

## 2. The OCI Bundle: rootfs and config.json

runc never sees an image. containerd unpacks the image into a snapshot and writes a **bundle**, a plain directory with two things inside.

![Diagram of an OCI bundle. A dashed box, the bundle directory, holds two items side by side: config.json, which describes the process, mounts and limits, and rootfs, the container's files. The bundle points down to runc run demo, in yellow, which reads the bundle folder. That leads, in black, to the container process, isolated, limited and running as PID 1.](../images/docker-runc/1796028585129-813559190.png)

*A bundle is just a folder. runc turns it into a running container.*

- **rootfs/:** the container's root file system. Under Docker it is the merged overlay view from the copy on write topic.
- **config.json:** everything else: the command and arguments, environment, user, working directory, hostname, mounts, namespaces, cgroup limits, capabilities and the seccomp profile.

Here is a trimmed part of a real config.json, showing the settings you will recognise from `docker run` flags.

```json
{
  "ociVersion": "1.2.1",
  "process": {
    "terminal": false,
    "user": { "uid": 0, "gid": 0 },
    "args": ["sleep", "3600"],
    "cwd": "/"
  },
  "root": { "path": "rootfs", "readonly": true },
  "hostname": "runc",
  "linux": {
    "namespaces": [
      { "type": "pid" },
      { "type": "network" },
      { "type": "mount" }
    ],
    "resources": {
      "memory": { "limit": 268435456 }
    }
  }
}
```

*A 256 MiB memory limit here is what docker run --memory 256m becomes by the time it reaches runc.*

---

## 3. What runc Does When It Starts a Container

Starting a container takes runc a fraction of a second, but a lot happens in that time.

![Diagram of runc's start sequence in two rows. Top row: read config.json and validate it against the OCI spec. Create new namespaces, in yellow: pid, net, mount, uts and ipc. Start runc init, which runs inside them. Second row: set up mounts and call pivot_root so rootfs becomes the root. Apply cgroups, capabilities and seccomp, in yellow, for limits and lockdown. Finally, in black, execve the app, and runc exits.](../images/docker-runc/1796028585757-248776577.png)

*runc sets up isolation first, then replaces itself with your application.*

1. **Read the spec:** parse config.json and check it is valid.
2. **Create namespaces:** new pid, network, mount, uts and ipc namespaces, plus user and cgroup namespaces when the spec asks for them.
3. **Run runc init:** runc starts a copy of itself inside the new namespaces. You can spot it in `ps` as `runc:[2:INIT]`.
4. **Build the file system:** mount `/proc`, `/dev` and any volumes, then `pivot_root` into rootfs so the host's files disappear from view.
5. **Apply limits and security:** join the cgroup with the memory and CPU limits, drop capabilities, load the seccomp filter and apply the AppArmor or SELinux label.
6. **Exec the app:** call `execve` so runc init is replaced by your process, which keeps the same PID. runc's job is done and it exits.

> **Note**
> 
> This is why there is no long running runc daemon to monitor. After the start, the shim from the previous topic is the parent that waits for the container to exit.

---

## 4. Running a Container With runc Alone

The best way to understand runc is to use it without Docker. You only need Docker to fetch a root file system. The outputs below come from an Ubuntu 24.04 VM with Docker Engine installed; IDs, PIDs and times will differ.

```bash
mkdir -p ~/mycontainer/rootfs && cd ~/mycontainer
docker export "$(docker create alpine:3.20)" | tar -C rootfs -xf -
runc spec
ls
```

*`runc spec` writes a default config.json for the bundle in the current directory.*

```plaintext
config.json  rootfs
```

```bash
sudo runc run demo
```

*The default spec runs sh with a terminal attached.*

```plaintext
/ # ps
PID   USER     TIME  COMMAND
    1 root      0:00 sh
    7 root      0:00 ps
/ # hostname
runc
/ # touch /test
touch: /test: Read-only file system
/ # exit
```

The shell is PID 1 in its own namespace, the hostname comes from config.json, and the root file system is read only because the default spec sets `readonly` to true. No Docker daemon or containerd was involved.

#### The create and start lifecycle

Higher layers do not use `runc run`. They split it into two steps so they can attach networking in between. Switch off the terminal and give it a long running command first.

```bash
jq '.process.terminal = false | .process.args = ["sleep", "3600"]' config.json > c.json && mv c.json config.json
sudo runc create demo2
sudo runc list
sudo runc start demo2
sudo runc state demo2
```

```plaintext
ID          PID         STATUS      BUNDLE                     CREATED                          OWNER
demo2       41873       created     /home/ubuntu/mycontainer   2026-11-30T05:12:44.183920471Z   root
{
  "ociVersion": "1.2.1",
  "id": "demo2",
  "pid": 41873,
  "status": "running",
  "bundle": "/home/ubuntu/mycontainer",
  "rootfs": "/home/ubuntu/mycontainer/rootfs",
  "created": "2026-11-30T05:12:44.183920471Z",
  "owner": ""
}
```

After `create`, PID 41873 is `runc:[2:INIT]`, fully isolated but waiting. After `start`, the same PID becomes `sleep`. Clean up with `sudo runc kill demo2 KILL` and then `sudo runc delete demo2`.

---

## 5. Finding runc Under Docker and containerd

On a Docker host, runc is installed by the `containerd.io` package, and containerd keeps runc's state under its own root directory, one folder per containerd namespace.

```bash
runc --version
docker info --format '{{.DefaultRuntime}}'
sudo runc --root /run/containerd/runc/moby list
```

```plaintext
runc version 1.3.3
commit: v1.3.3-0-gd842d771
spec: 1.2.1
go: go1.24.9
libseccomp: 2.5.5
runc
ID                                                                 PID     STATUS    BUNDLE                                                                                                         CREATED                          OWNER
4b1f9c2e7d3a6b8f0c1e5d9a2b7c4f6e8d0a3b5c7e9f1d2a4c6b8e0f2a4c6e8d   2209    running   /run/containerd/io.containerd.runtime.v2.task/moby/4b1f9c2e7d3a6b8f0c1e5d9a2b7c4f6e8d0a3b5c7e9f1d2a4c6b8e0f2a4c6e8d   2026-11-30T03:41:09.552108733Z   root
```

That BUNDLE path is the directory containerd prepared, with a config.json and a rootfs inside, exactly like the one you made by hand. On a Kubernetes node the same view lives under `/run/containerd/runc/k8s.io`.

---

## 6. Vanya's CVE, Fixed Properly

Leaky Vessels was a bug in runc itself: a file descriptor leaked into the container could let a crafted image or `docker exec` reach the host file system. It was fixed in runc 1.1.12. Rebuilding images would not change the runc binary on a single host, so Vanya replaced the plan.

1. **Inventory:** run a version check on every host through the existing SSM fleet and collect the result.
2. **Patch Docker hosts:** upgrade the `containerd.io` package, which carries runc, in rolling batches of 20 hosts.
3. **Patch EKS nodes:** move the node groups to the patched EKS optimized AMI and let managed node groups replace nodes one at a time.
4. **Verify:** run the check again and confirm every host prints OK.
5. **Report:** send security the before and after list instead of 260 pipeline links.

```bash
#!/usr/bin/env bash
set -euo pipefail
min="1.1.12"
current="$(runc --version | awk 'NR==1 {print $3}')"
if [ "$(printf '%s\n%s\n' "$min" "$current" | sort -V | head -n1)" = "$min" ]; then
  echo "OK runc $current on $(hostname)"
else
  echo "PATCH NEEDED runc $current on $(hostname)"
  exit 1
fi
```

*check-runc.sh compares the installed runc version with the first fixed release.*

```plaintext
PATCH NEEDED runc 1.1.10 on ip-10-0-21-37
OK runc 1.1.12 on ip-10-0-21-37
```

The first line is from before the package upgrade, the second from after. All 180 hosts and both clusters were patched in about 5 hours, with no image rebuilds and no release freeze.

> 💡 **What Vanya learned**
> 
> Images carry your application and its libraries. The runtime that isolates them, runc, belongs to the host. Runtime CVEs are fixed by patching hosts and node images, and image CVEs are fixed by rebuilding images. Mixing the two up wastes days.

---

## 7. runc and Its Alternatives

Because every runtime follows the same OCI spec, containerd and Docker can swap runc for another one per container.

| Runtime | Written in | How it isolates | When teams pick it |
|---|---|---|---|
| runc | Go | Namespaces and cgroups on the shared host kernel | The default almost everywhere |
| crun | C | Same as runc, with a smaller and faster binary | Podman on Fedora and RHEL, dense nodes |
| youki | Rust | Same as runc | Teams wanting a memory safe runtime |
| gVisor (runsc) | Go | A user space kernel that intercepts system calls | Running untrusted code, multi tenant jobs |
| Kata Containers | Go and Rust | Each pod in a lightweight virtual machine | Strong isolation with VM boundaries |

In Kubernetes you choose a runtime per pod with a RuntimeClass, once the node's containerd has that runtime configured.

```yaml
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata:
  name: gvisor
handler: runsc
---
apiVersion: v1
kind: Pod
metadata:
  name: untrusted-job
spec:
  runtimeClassName: gvisor
  containers:
    - name: job
      image: python:3.12-slim
      command: ["python", "-c", "print('hello')"]
```

---

## 8. Common Myths

**✅ Pros**

- Reality: runc exits right after starting the container; the shim stays as its parent.
- Reality: runc ships on the host, so runtime CVEs are fixed by patching hosts, not images.
- Reality: runc works on any OCI bundle and has no idea Docker exists.
- Reality: runc containers share the host kernel; gVisor or Kata add a stronger boundary.

**❌ Cons**

- Myth: runc runs as a daemon for the whole life of every container.
- Myth: rebuilding images on a new base image fixes a runc vulnerability.
- Myth: runc is a part of Docker and cannot be used without it.
- Myth: a runc container is as isolated as a virtual machine.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebuilding images for a runtime CVE | Days of work and the host stays vulnerable | Upgrade containerd.io or the node AMI |
| Running runc list with no --root | Docker's containers do not appear | Use --root /run/containerd/runc/moby |
| Changing containers by hand with runc kill or delete | containerd and Docker lose track of state | Use docker, ctr or crictl; use runc only to inspect |
| Expecting a writable root in runc spec | Writes fail with Read-only file system | Set root.readonly to false or mount a writable path |
| Treating runc isolation as a VM boundary | Untrusted code shares the host kernel | Use gVisor or Kata for untrusted workloads |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is runc? | OCI reference runtime, Go, creates a container from a bundle, then exits |
| What is in an OCI bundle? | A rootfs directory and a config.json with process, mounts, namespaces and limits |
| Walk through how runc starts a container | Namespaces, runc init, mounts and pivot_root, cgroups, capabilities, seccomp, execve |
| Why are create and start separate? | So the caller can set up networking before the app runs |
| How do you fix a runc CVE across a fleet? | Check runc versions on hosts, patch containerd.io or node images, verify |

#### A weak answer and a strong one

> runc is the thing that runs containers inside Docker.

> runc is the OCI reference runtime. containerd gives it a bundle, a rootfs plus config.json, and runc creates namespaces, sets up mounts with pivot_root, applies cgroups, capabilities and seccomp, then execs the app and exits while the shim stays as the parent. Because it lives on the host, when Leaky Vessels came out we patched containerd.io and node AMIs instead of rebuilding images.

---

## 11. Try This Today

Use any Ubuntu VM, a free tier EC2 instance or Multipass. Docker Desktop on a Mac will not work for this, because runc needs a Linux host. It takes about 20 minutes.

- **Step 1:** install Docker Engine, then check `runc --version` and `docker info --format '{{.DefaultRuntime}}'`.
- **Step 2:** build the alpine bundle from section 4 and run `sudo runc run demo`. Try `ps`, `hostname` and `touch /test`.
- **Step 3:** edit config.json to set `"readonly": false`, run it again and confirm the write now works.
- **Step 4:** do the create and start flow, and in another terminal watch `ps -o pid,comm -p PID` change from `runc:[2:INIT]` to `sleep`.
- **Step 5:** start an nginx container with Docker and find it with `sudo runc --root /run/containerd/runc/moby list`.

---

## 12. Key Takeaways

- runc is the OCI reference runtime that turns a bundle, a rootfs and a config.json, into a running container.
- It creates namespaces, sets up mounts, applies cgroups, capabilities and seccomp, then execs the app and exits.
- create and start are separate so higher layers can wire up networking in between.
- runc lives on the host, so runtime CVEs are fixed by patching hosts and node images, not by rebuilding images.
- crun, youki, gVisor and Kata follow the same spec and can replace runc per container or per pod.
- Next up is **Container Logs**, which shows where a container's stdout and stderr go after the shim collects them, and how to read and ship them.
