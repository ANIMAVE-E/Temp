# Docker Engine

*Docker › Docker Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-engine

Siya was a platform engineer at an edtech company in Hyderabad. The company had 40 CI build servers on AWS, set up over three years by six different people. Some had Ubuntu's own `docker.io` package, some had Docker's `docker-ce`, two had Podman pretending to be Docker, and between them they ran four different versions.

Then the mobile team moved to a new pipeline that ran `docker buildx build` for both Intel and ARM images. It passed on 29 servers and failed on 11 with *docker: 'buildx' is not a docker command*. Over three days, 90 builds failed at random, depending on which server picked up the job. In the same week, finance forwarded a quote for Docker subscriptions and asked whether all 40 servers needed paid seats too. Siya was asked to answer both questions by Friday, and both answers started with understanding what Docker Engine actually is.

![Map of this topic. At the top is a black header node, Docker Engine. Below it, inside a dashed box, are six parts. What the Engine is, one name for the whole stack. The parts inside, the CLI, dockerd, containerd and runc. Engine versus Desktop, and the licence question. Installing it right, from the official apt repository. One docker run, through every layer. Interview questions, what they really ask.](../images/docker-docker-engine/1796022611576-859119997.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Docker Engine Actually Is

> 💡 **In one line**
> 
> Docker Engine is the open source client and server stack that builds and runs containers on a host: the `docker` CLI with its plugins, the `dockerd` daemon and its Engine API, and the containerd and runc runtimes underneath.

In the last topic you met the daemon on its own. Docker Engine is the name for the whole set working together. When a job description says "Docker on Linux servers", it means Docker Engine. When a teammate says "install Docker on the build box", they mean these packages, not the desktop app.

Docker Engine is built from the open source Moby project and released under the Apache 2.0 licence. It runs natively on Linux. On a Mac or Windows laptop, Docker Desktop runs the same Engine inside a small Linux virtual machine, because containers need a Linux kernel.

---

## 2. The Parts Inside the Engine

![Docker Engine stack from top to bottom. The docker CLI and its plugins, buildx and compose. Then dockerd in yellow, which serves the Engine API and manages images and networks. Then containerd, which handles the container lifecycle and image store. Then containerd-shim-runc-v2, one per container. Then runc in yellow, which creates the process and then exits. At the bottom, in black, the Linux kernel with namespaces and cgroups.](../images/docker-docker-engine/1796022612467-866270916.png)

*Each layer does one job and talks only to the layer below it.*

| Part | Ubuntu package | Job |
|---|---|---|
| docker CLI | docker-ce-cli | Turns your commands into Engine API calls |
| Buildx plugin | docker-buildx-plugin | BuildKit builds, multi platform images, docker buildx |
| Compose plugin | docker-compose-plugin | docker compose for multi container apps |
| dockerd | docker-ce | Serves the API, manages images, networks, volumes |
| containerd and runc | containerd.io | Run and supervise containers; runc creates each one |

This table explains Siya's first problem. `buildx` is a separate plugin package. The servers built from the old `docker.io` package never had it installed, so `docker buildx` did not exist there.

---

## 3. Docker Engine, Docker Desktop and the Rest

| Product | What it is | Where it runs | Cost |
|---|---|---|---|
| Docker Engine | CLI, dockerd, containerd, runc | Linux servers and VMs | Free, Apache 2.0 |
| Docker Desktop | GUI app with Engine inside a Linux VM | Mac, Windows, Linux laptops | Paid for larger companies |
| docker.io (Ubuntu) | Engine packaged by Ubuntu | Ubuntu servers | Free, often older |
| Podman | Separate daemonless engine from Red Hat | Linux, RHEL, laptops | Free, open source |
| containerd alone | Runtime without dockerd | Kubernetes nodes | Free, open source |

The licence answer for finance was simple. Docker Desktop needs a paid subscription for commercial use at companies with more than 250 employees or more than 10 million US dollars in yearly revenue. Docker Engine on a Linux server is open source and needs no subscription. So the 60 developer laptops running Desktop needed seats, and the 40 build servers did not.

> **Note**
> 
> Kubernetes removed its built in Docker support, called dockershim, in version 1.24. Nodes now run containerd or CRI-O directly. Images built with Docker Engine still run there unchanged, because they follow the OCI image format.

---

## 4. Installing Docker Engine on Ubuntu the Right Way

Use Docker's own apt repository, not the distribution package, so every server gets the same versions and the plugins. This is the official method for Ubuntu, written as one script.

```bash
#!/bin/bash
set -euo pipefail

for pkg in docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc; do
  sudo apt-get remove -y "$pkg" || true
done

sudo apt-get update
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

codename=$(. /etc/os-release && echo "$VERSION_CODENAME")
arch=$(dpkg --print-architecture)
echo "deb [arch=$arch signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $codename stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
```

*install-docker.sh: remove conflicting packages, add Docker's signed repository, then install the five Engine packages.*

- **The remove loop:** clears old or conflicting packages like docker.io and podman-docker. Images and volumes in /var/lib/docker are not deleted by this.
- **The key and signed-by:** make apt trust only packages signed by Docker for this repository.
- **Five packages:** the daemon, the CLI, containerd with runc, and the buildx and compose plugins.
- **enable --now:** starts Docker immediately and on every boot.

---

## 5. Checking What a Server Really Has

`docker version` shows both halves of the Engine, so it is the fastest way to compare servers. This trimmed output is from an Ubuntu 24.04 server; your version numbers will differ.

```bash
docker version
```

```plaintext
Client: Docker Engine - Community
 Version:           29.1.2
 API version:       1.52
 OS/Arch:           linux/amd64
 Context:           default

Server: Docker Engine - Community
 Engine:
  Version:          29.1.2
  API version:      1.52 (minimum version 1.44)
  OS/Arch:          linux/amd64
 containerd:
  Version:          v2.2.0
 runc:
  Version:          1.3.4
 docker-init:
  Version:          0.19.0
```

*Docker Engine - Community* tells you the packages came from Docker's repository. Then check the plugins, which `docker version` does not list:

```bash
docker buildx version
docker compose version
```

```plaintext
github.com/docker/buildx v0.30.1 9e66234
Docker Compose version v2.40.3
```

On one of Siya's 11 broken servers the first line printed *docker: 'buildx' is not a docker command.* instead, which confirmed the missing plugin in seconds.

---

## 6. One docker run Through the Whole Engine

![Flow of docker run in two rows. Top row from left to right: step 1, the CLI sends POST /containers/create. Step 2, dockerd pulls the image if it is missing. Step 3, in yellow, dockerd prepares the network, volumes and config. An arrow goes down to the second row: step 4, containerd starts a shim. Step 5, in yellow, runc creates the process. Step 6, in black, nginx runs; the shim stays and runc exits.](../images/docker-docker-engine/1796022613199-520500959.png)

*Every docker run touches every layer of the Engine, and only the shim stays behind.*

You can see the result on the host. Start a container and list the Engine processes as a tree. This output is from the same Ubuntu 24.04 server; your PIDs and container ID will differ.

```bash
docker run -d --name web nginx:1.27
ps -eo pid,ppid,cmd --forest | grep -E 'containerd|dockerd|nginx' | grep -v grep
```

```plaintext
    688       1 /usr/bin/containerd
    912       1 /usr/bin/dockerd -H fd:// --containerd=/run/containerd/containerd.sock
   5120       1 /usr/bin/containerd-shim-runc-v2 -namespace moby -id 3f9c2a7d41be8c06e5a9d2f1b47c3e8a90d6f5b2c1e4a7d3f8b09c6e2a5d1f47 -address /run/containerd/containerd.sock
   5141    5120  \_ nginx: master process nginx -g daemon off;
   5190    5141      \_ nginx: worker process
```

- **containerd and dockerd:** are two separate long running services. Docker keeps its containers in the containerd namespace called `moby`.
- **The shim:** is the parent of nginx, not dockerd. That is why containers can survive a daemon restart when live-restore is on.
- **runc:** is missing from the list. It created the process and exited, exactly as designed.

---

## 7. Keeping Every Server on the Same Engine

A fleet of build servers should run one tested version. List the versions in the repository, install one exact version and hold it so a routine `apt upgrade` cannot move it.

```bash
apt-cache madison docker-ce | head -2
VERSION_STRING=5:29.1.2-1~ubuntu.24.04~noble
sudo apt-get install -y docker-ce="$VERSION_STRING" docker-ce-cli="$VERSION_STRING" containerd.io docker-buildx-plugin docker-compose-plugin
sudo apt-mark hold docker-ce docker-ce-cli
```

```plaintext
 docker-ce | 5:29.1.2-1~ubuntu.24.04~noble | https://download.docker.com/linux/ubuntu noble/stable amd64 Packages
 docker-ce | 5:29.1.1-1~ubuntu.24.04~noble | https://download.docker.com/linux/ubuntu noble/stable amd64 Packages
docker-ce set on hold.
docker-ce-cli set on hold.
```

For 40 servers, put the same thing in Ansible so it is repeatable. This playbook assumes the repository from the install script is already added.

```yaml
- name: Install a pinned Docker Engine
  hosts: build_servers
  become: true
  vars:
    docker_version: "5:29.1.2-1~ubuntu.24.04~noble"
  tasks:
    - name: Install Engine packages
      ansible.builtin.apt:
        name:
          - "docker-ce={{ docker_version }}"
          - "docker-ce-cli={{ docker_version }}"
          - containerd.io
          - docker-buildx-plugin
          - docker-compose-plugin
        state: present
        update_cache: true

    - name: Hold the Engine version
      ansible.builtin.dpkg_selections:
        name: "{{ item }}"
        selection: hold
      loop:
        - docker-ce
        - docker-ce-cli

    - name: Make sure Docker is running
      ansible.builtin.systemd_service:
        name: docker
        state: started
        enabled: true
```

*docker-engine.yml: the same pinned install on every server in the build_servers group.*

---

## 8. Siya's Fix, Step by Step

1. **Measure first:** run `docker version --format '{{.Server.Version}}'` and `docker buildx version` on all 40 servers with Ansible and save the results.
2. **Answer finance:** Engine on Linux servers needs no subscription; only Desktop users on laptops count.
3. **Pick one version:** test the chosen Engine version on two servers with the full pipeline.
4. **Roll out in batches:** drain 10 servers at a time from CI, run the playbook, put them back.
5. **Verify:** every server reports the same Engine, containerd and buildx versions.
6. **Keep it that way:** new servers are built only from the playbook, never by hand.

> 💡 **What changed**
> 
> Siya did not touch the pipeline at all. The failures came from servers that each had a different idea of what Docker was. Once all 40 ran the same five packages at the same version, the multi platform build passed everywhere, and finance bought seats only for the 60 laptops.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Docker Engine on Linux servers is open source and free to use.
- Reality: the Engine is several programs, and plugins like buildx are separate packages.
- Reality: images built with Docker run on containerd based Kubernetes nodes unchanged.
- Reality: Docker Desktop runs the same Engine inside a Linux VM.

**❌ Cons**

- Myth: every machine running Docker needs a paid Docker subscription.
- Myth: installing any docker package gives you the full Engine with every feature.
- Myth: Kubernetes dropped dockershim, so Docker images no longer work there.
- Myth: Docker Desktop and Docker Engine are two unrelated products.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mixing docker.io and docker-ce | Package conflicts and different versions per server | Remove old packages, use Docker's repository |
| Installing without the buildx plugin | docker buildx is not a docker command | Install all five Engine packages |
| Leaving versions unpinned | apt upgrade changes Docker mid release | Pin the version and apt-mark hold it |
| Building servers by hand | Every server drifts in its own way | Use one script or playbook for every server |
| Using curl get.docker.com in production | The convenience script is meant for testing | Use the apt repository steps |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Docker Engine? | Open source client and server stack: CLI, dockerd, containerd, runc |
| Engine vs Desktop? | Engine runs natively on Linux; Desktop is a GUI app running Engine in a VM, paid at larger companies |
| What happens on docker run? | API call, image pull, network setup, containerd, shim, runc, process starts |
| Why does a container survive a daemon restart? | Its parent is the shim, not dockerd, with live-restore on |
| Does Kubernetes still use Docker? | Not as a runtime since 1.24; nodes use containerd or CRI-O, OCI images still work |
| How do you keep a fleet consistent? | Official repository, pinned version, apt-mark hold, Ansible |

#### A weak answer and a strong one

> Docker Engine is Docker. You install it and then you can run containers.

> Docker Engine is the open source stack behind Docker on Linux: the CLI and plugins, the dockerd daemon with its API, and containerd and runc underneath. On docker run, dockerd prepares the image and network, containerd starts a shim and runc creates the process. Desktop wraps the same Engine in a VM for laptops. At my last job I standardised 40 CI servers on one pinned Engine version with an Ansible playbook, which fixed random buildx failures.

The strong answer names every layer, separates Engine from Desktop and ends with a real fleet problem the candidate solved.

---

## 11. Try This Today

Use a free tier Ubuntu 24.04 instance on AWS or a local Multipass VM. It takes about 25 minutes.

- **Install:** run the install script above, then `sudo usermod -aG docker $USER` and log in again.
- **Inspect:** run `docker version`, `docker buildx version` and `docker compose version`, and note each part's version.
- **Watch the layers:** start `docker run -d --name web nginx:1.27` and run the `ps --forest` command to find the shim and nginx.
- **Pin it:** run `apt-cache madison docker-ce`, then `sudo apt-mark hold docker-ce docker-ce-cli` and check with `apt-mark showhold`.

---

## 12. Key Takeaways

- Docker Engine is the open source stack of the CLI, plugins, dockerd, containerd and runc.
- It runs natively on Linux; Docker Desktop runs the same Engine inside a VM on laptops.
- Engine on Linux servers needs no subscription; Desktop is paid at larger companies.
- Install from Docker's apt repository with all five packages, including buildx and compose.
- On docker run, runc creates the process and exits, and the shim stays as its parent.
- Pin and hold one tested version across a fleet, and install it with a script or playbook.
- Next up is **Docker Registry**, which explains where images live between a build and a run, and how to push and pull them safely.
