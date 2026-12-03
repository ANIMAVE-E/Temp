# Linux Use Cases

*Linux › Linux Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-linux-use-cases

Myra had been a cloud engineer for one year at an edtech company in Jaipur that sold recorded video courses to about 3 lakh students. The AWS bill was ₹9.6 lakh a month. Twenty two of the EC2 instances ran Windows Server, because the first CTO had come from a Windows shop and nobody had questioned it since.

A new CTO joined and asked Myra a simple question in the first week: "What do we actually run, and which of it really needs Windows? I want the answer by month end." Myra knew Linux as "the thing on servers" and nothing more. Where else was it already running in the company? What could move? What must not? There was no list, and guessing wrong could break the payment flow or the course player for lakhs of students.

![Map of this topic. At the top is the black header node Linux Use Cases, pointing to six parts. Servers and web, such as nginx, databases and APIs. Cloud and serverless, covering VMs, Lambda and managed services. Containers and CI, covering Kubernetes and runners. Beyond servers, such as phones, routers and HPC. Myra's inventory of 22 Windows servers. And interview questions, what they really ask.](../images/linux-linux-use-cases/1796021031856-818928949.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Why Use Cases Matter to a DevOps Engineer

> 💡 **In one line**
> 
> Linux use cases are the places Linux actually runs, from web servers, cloud VMs, containers and CI runners to phones, routers and supercomputers, and knowing them tells you where your skills apply and where a workload should live.

Most people picture Linux as a black terminal on a server. That is only one slice. Follow a single request from a student's phone to the video they watch, and Linux shows up at almost every hop.

![Path of one request in two rows. Top row, left to right: the student's phone, running Android on the Linux kernel. The home Wi-Fi router, often embedded Linux. The load balancer, nginx on Linux. Bottom row: the Kubernetes node, highlighted in yellow, where Linux runs the pods. The database server, PostgreSQL on Linux. Finally, in black, the video plays, with Linux at every hop.](../images/linux-linux-use-cases/1796021032596-462213511.png)

*One course video request touches Linux at almost every step.*

For you, this means two things. First, Linux skills transfer across almost every part of the stack. Second, when you design or move a system, the default home for a new workload is usually Linux, and you need a clear reason to choose anything else.

---

## 2. Servers and the Web

This is the classic use case. Web servers (nginx, Apache httpd), application servers (Node.js, Java, Python, Go), databases (PostgreSQL, MySQL, MongoDB), caches and message brokers mostly run on Linux in production.

The first thing to learn on any server is what it is serving. `ss` lists listening sockets. On an Ubuntu 24.04 web server the output looks like this; your PIDs and ports will differ.

```bash
sudo ss -tlnp
```

*`-t` TCP, `-l` listening, `-n` numeric ports, `-p` show the owning process.*

```plaintext
State  Recv-Q Send-Q Local Address:Port  Peer Address:Port Process
LISTEN 0      511          0.0.0.0:80         0.0.0.0:*     users:(("nginx",pid=1204,fd=6),("nginx",pid=1203,fd=6))
LISTEN 0      4096   127.0.0.53%lo:53         0.0.0.0:*     users:(("systemd-resolve",pid=512,fd=15))
LISTEN 0      4096         0.0.0.0:22         0.0.0.0:*     users:(("sshd",pid=880,fd=3),("systemd",pid=1,fd=86))
LISTEN 0      511        127.0.0.1:3000       0.0.0.0:*     users:(("node",pid=1418,fd=21))
```

Read it like a map. nginx takes public traffic on port 80 and passes it to a Node.js app that only listens on localhost port 3000. SSH is on 22, and systemd's DNS resolver is on 53. One command, and you know the server's job.

---

## 3. Cloud: VMs, Serverless and Managed Services

Every major cloud offers Linux first. On AWS you pick images like Amazon Linux 2023, Ubuntu or Red Hat Enterprise Linux. Azure and Google Cloud offer the same distributions, and Google Cloud has Container Optimized OS for container hosts.

- **Virtual machines:** EC2, Azure Virtual Machines and Compute Engine instances. Linux images usually cost less than Windows ones because there is no Windows licence fee in the price.
- **Serverless:** AWS Lambda functions run inside Firecracker microVMs on Linux, and newer Lambda runtimes are built on Amazon Linux 2023.
- **Managed services:** RDS, ElastiCache and many other managed databases run on Linux underneath, even though you never log in to them.

You may never SSH into a Lambda function, but knowing it is Linux explains why your code can read `/tmp`, why file paths are case sensitive, and why a native library built on a Mac can fail there.

---

## 4. Containers, Kubernetes and CI Runners

#### Containers share the host's Linux kernel

A container image packages a user space, such as Alpine or Debian files, but not a kernel. Every container uses the Linux kernel of the machine it runs on. You can see this yourself on any Linux host with Docker.

```bash
uname -r
docker run --rm alpine:3.20 uname -r
docker run --rm alpine:3.20 grep PRETTY_NAME /etc/os-release
```

*The host and the container report the same kernel, but the container has its own distribution files.*

```plaintext
6.8.0-1021-aws
6.8.0-1021-aws
PRETTY_NAME="Alpine Linux v3.20"
```

*On an Ubuntu 24.04 EC2 host. On Docker Desktop for Mac or Windows, the kernel comes from a small Linux VM that Docker runs for you.*

Here is a real container for a static site. The base image is a tiny Alpine Linux with nginx installed.

```dockerfile
FROM nginx:1.27-alpine
COPY site/ /usr/share/nginx/html/
EXPOSE 80
```

*Dockerfile: copy the built site into the default nginx web root of an Alpine based image.*

#### Kubernetes nodes are Linux machines

Kubernetes worker nodes almost always run Linux. Windows nodes exist for Windows containers, but the control plane components run on Linux. The wide view of nodes shows the OS directly.

```bash
kubectl get nodes -o wide
```

```plaintext
NAME                                        STATUS   ROLES    AGE   VERSION               INTERNAL-IP   EXTERNAL-IP   OS-IMAGE                         KERNEL-VERSION                    CONTAINER-RUNTIME
ip-10-0-12-87.ap-south-1.compute.internal   Ready    <none>   9d    v1.31.4-eks-aeac579   10.0.12.87    <none>        Amazon Linux 2023.6.20250115     6.1.119-129.201.amzn2023.x86_64   containerd://1.7.25
ip-10-0-14-12.ap-south-1.compute.internal   Ready    <none>   9d    v1.31.4-eks-aeac579   10.0.14.12    <none>        Amazon Linux 2023.6.20250115     6.1.119-129.201.amzn2023.x86_64   containerd://1.7.25
```

*From an Amazon EKS cluster in Mumbai. Your versions will differ.*

#### CI/CD runners

GitHub Actions, GitLab CI and Jenkins agents mostly run jobs on Linux. This workflow prints what a GitHub hosted runner actually is.

```yaml
name: where-am-i
on: workflow_dispatch
jobs:
  info:
    runs-on: ubuntu-24.04
    steps:
      - run: |
          grep PRETTY_NAME /etc/os-release
          uname -r
          nproc
          free -h | head -2
```

*.github/workflows/where-am-i.yml: run it by hand from the Actions tab.*

```plaintext
PRETTY_NAME="Ubuntu 24.04.1 LTS"
6.8.0-1017-azure
4
               total        used        free      shared  buff/cache   available
Mem:            15Gi       1.0Gi        12Gi        31Mi       2.4Gi        14Gi
```

*On a standard GitHub hosted runner for a public repository. The azure in the kernel name is a clue: these runners are Azure VMs.*

---

## 5. Beyond Servers: Phones, Routers, Cars and Supercomputers

Linux is also the most common kernel in places you rarely log in to.

| Use case | Where Linux shows up | What it means for DevOps |
|---|---|---|
| Web and app servers | nginx, Node.js, Java, PostgreSQL | Your daily work: deploy, monitor, debug |
| Cloud | EC2, Azure VMs, Lambda, managed databases | Linux images are the default and usually cheaper |
| Containers and Kubernetes | Every Linux container, almost every node | Container debugging is Linux debugging |
| CI/CD | GitHub Actions, GitLab and Jenkins runners | Pipeline steps are Linux shell commands |
| Mobile | Android uses the Linux kernel | Device farms and Android build servers |
| Networking | Many home routers (OpenWrt), switches and firewalls | Network appliances can be managed like servers |
| Cars and IoT | Automotive Grade Linux, Raspberry Pi, smart TVs | Fleet updates and edge deployments |
| Supercomputers | All of the TOP500 since November 2017 | HPC clusters use the same Linux skills |

> **Note**
> 
> Android uses the Linux kernel but not the usual GNU user space, so you will not find bash and apt on a normal phone. It is still Linux at the kernel level.

---

## 6. When Linux Is Not the Answer

A good engineer knows the limits too. Some workloads still need Windows: apps built on the classic .NET Framework (not modern .NET, which runs on Linux), Active Directory domain controllers, IIS specific apps, and some vendor software that ships only for Windows. Desktop users in finance or design may also need Windows or macOS for their tools.

![Decision flow from top to bottom. A black node: a workload to place, such as a web app, worker or agent. It leads to a yellow question: does it need Windows only tech, such as .NET Framework, Active Directory or IIS? If yes, keep it on Windows Server 2022 or 2025. If no, run it on Linux, in a VM or container, highlighted in yellow. From there, prefer containers, so the same image runs everywhere.](../images/linux-linux-use-cases/1796021033383-243304443.png)

*Ask one question per workload. Most answers lead to Linux.*

---

## 7. Myra's Inventory, Done Properly

Myra started with facts instead of opinions. A small script asked every reachable host for its OS and kernel over SSH.

```bash
#!/usr/bin/env bash
set -euo pipefail
while read -r host; do
  info=$(ssh -n -o ConnectTimeout=5 "$host" ". /etc/os-release && echo \"\$PRETTY_NAME | \$(uname -r)\"" 2>/dev/null || echo "no ssh, check manually")
  printf '%-22s %s\n' "$host" "$info"
done < hosts.txt
```

*inventory.sh: reads one host name per line from hosts.txt and prints its distribution and kernel.*

```plaintext
web-01.internal        Ubuntu 24.04.1 LTS | 6.8.0-1021-aws
k8s-node-01.internal   Amazon Linux 2023.6.20250115 | 6.1.119-129.201.amzn2023.x86_64
build-01.internal      no ssh, check manually
reports-01.internal    no ssh, check manually
```

*Trimmed output. The hosts without SSH were the Windows servers, checked by hand next.*

1. **List everything:** ran the script on 61 hosts and checked the 22 non SSH ones in the EC2 console.
2. **Spot hidden Linux:** the Kubernetes nodes for video transcoding, the GitHub Actions runners, the Lambda functions and the office router were already Linux.
3. **Ask the one question:** for each Windows server, does it need Windows only tech?
4. **Sort the answers:** 16 ran nginx, Node.js APIs, Python workers and Jenkins agents. 6 ran Active Directory and a legacy .NET Framework 4.8 reporting app.
5. **Move in waves:** containerised the Node.js APIs first, rebuilt the Jenkins agents on Ubuntu, then moved the workers, two services per week.
6. **Verify each wave:** compared error rates and p95 latency for a week before shutting the old Windows instance.

> 💡 **What changed**
> 
> Myra did not argue Linux versus Windows. The inventory showed the company already depended on Linux in places nobody had counted, and one clear question per workload turned a vague debate into a plan everyone could agree with.

Three months later, 16 of the 22 Windows servers were gone. The monthly bill dropped by about ₹85,000, mostly from licence costs, and the CTO had a one page map of what ran where.

---

## 8. Common Myths

**✅ Pros**

- Reality: Linux runs phones, routers, cars, CI runners, serverless functions and every TOP500 supercomputer.
- Reality: modern .NET runs well on Linux; only the classic .NET Framework needs Windows.
- Reality: containers use the host kernel, so a container platform is a Linux platform.
- Reality: managed services hide the OS, but Linux behaviour like case sensitive paths still affects you.

**❌ Cons**

- Myth: Linux is only for web servers.
- Myth: anything written in C# must run on Windows.
- Myth: containers are separate from the operating system.
- Myth: serverless means there is no operating system to think about.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Moving everything to Linux at once | One legacy app breaks and the whole plan stalls | Move in small waves and verify each one |
| Assuming every .NET app needs Windows | Paying for Windows licences you do not need | Check if it is modern .NET or .NET Framework |
| Building native libraries on a Mac for Lambda | Code fails at runtime on Amazon Linux | Build inside a matching Linux container |
| Ignoring case in file paths | Works on Windows, breaks on Linux | Use exact, consistent case everywhere |
| Counting only servers as Linux | Patching misses runners, nodes and appliances | Inventory every place Linux runs |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you understand where systems really run and can make placement decisions.

| Question | What a strong answer includes |
|---|---|
| Where is Linux used in a typical company? | Servers, cloud VMs, containers, Kubernetes nodes, CI runners, managed services, appliances |
| Why do containers need Linux? | They share the host kernel; Windows containers need Windows hosts |
| Linux or Windows for a new service? | Default Linux; Windows only for .NET Framework, AD, IIS or vendor needs |
| Does serverless remove the OS? | No, Lambda runs on Amazon Linux in Firecracker microVMs; paths and libraries still matter |
| How would you find what OS each host runs? | Inventory with os-release and uname over SSH, cloud console or a CMDB |

#### A weak answer and a strong one

> Linux is used on servers because it is free and secure.

> Linux runs most of the stack: web and database servers, cloud VMs, every Linux container and almost every Kubernetes node, CI runners, and even Lambda underneath. Windows is still right for .NET Framework apps and Active Directory. At my last job I inventoried 22 Windows servers, found 16 had no Windows only dependency, and moved them to Linux in waves, which cut about ₹85,000 a month.

The strong answer covers the full range, admits where Windows still fits and ends with a measured result.

---

## 11. Try This Today

Find Linux in your own world in about 20 minutes, all free.

- **Your phone:** on Android, open Settings, then About phone, and find the kernel version.
- **A container:** install Docker or use Play with Docker, then compare `uname -r` on the host and inside `alpine:3.20`.
- **A CI runner:** add the where-am-i workflow to a public GitHub repository and run it from the Actions tab.
- **A server:** on a free tier Ubuntu instance, install nginx and read `sudo ss -tlnp` to see what listens where.

---

## 12. Key Takeaways

- Linux runs servers, cloud VMs, serverless functions, containers, Kubernetes nodes and CI runners.
- It also runs Android phones, many routers, cars, IoT devices and every TOP500 supercomputer.
- Containers share the host's Linux kernel; only the user space comes from the image.
- Windows still fits .NET Framework, Active Directory, IIS and some vendor software.
- Start any migration with an inventory and one clear question per workload.
- Next up is **Filesystem Hierarchy Standard (FHS)**, which explains why Linux puts configs in /etc, logs in /var and programs in /usr, so you always know where to look.
