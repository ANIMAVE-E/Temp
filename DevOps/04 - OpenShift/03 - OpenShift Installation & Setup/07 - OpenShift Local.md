# OpenShift Local

*OpenShift › OpenShift Installation & Setup*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-local

Pari was a backend engineer at a health insurance company in Pune. The team was moving 40 Spring Boot services from virtual machines to OpenShift, and every developer shared one dev cluster on AWS that cost the company about ₹1.8 lakh a month. Getting a new project on that cluster meant raising a ticket and waiting three days. Testing a small change to a Route or a ConfigMap meant waiting in line behind eleven other developers, and twice that month someone's broken deployment had filled the shared quota and blocked everyone.

Pari read about OpenShift Local and tried it on a 16 GB laptop the same evening. With IntelliJ, Docker Desktop and forty Chrome tabs open, `crc start` ran for 25 minutes, the fan screamed, and the laptop froze so hard it needed a hard reboot. Pari almost gave up and went back to the ticket queue. The tool was fine. Pari simply did not know how it used memory, CPU and DNS, and that is exactly what this topic covers.

![Map of this topic. A black header node, OpenShift Local, points to six parts. What it is, a cluster in one VM. How it runs, hypervisor, VM and DNS names. Presets and limits, OpenShift, MicroShift and OKD. Setup and first start, crc setup and crc start. Deploy and tune, oc login and crc config. And interview questions, what they really ask.](../images/openshift-openshift-local/1796027263470-192375874.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift Local Actually Is

> 💡 **In one line**
> 
> OpenShift Local is Red Hat's free tool that runs a minimal, single node OpenShift cluster inside a virtual machine on your own laptop or workstation, so you can build and test against real OpenShift without a shared or paid cluster.

The tool used to be called **CodeReady Containers**, which is why its command is still `crc` and its files still live in `~/.crc`. Red Hat renamed it OpenShift Local, but you will see both names in blog posts, Stack Overflow answers and older company wikis.

Inside the VM is a real OpenShift 4 cluster: the same API server, web console, Routes, Security Context Constraints, image streams, builds and OperatorHub that production uses. What it is not is a production cluster. It has one node, it cannot be upgraded in place, and it is meant for one person on one machine.

> If it works on OpenShift Local, it will usually work on the real cluster too. If it works only on minikube, you still have homework to do.

---

## 2. How It Runs on Your Laptop

OpenShift Local is a small stack of pieces. Knowing them makes most problems easy to place.

![Top to bottom: your laptop running Windows, macOS or Linux. Then the crc CLI and daemon, which start and watch the VM. Then the hypervisor, which is Hyper-V, vfkit or libvirt. Then the CRC virtual machine, highlighted in yellow, a single node acting as both control plane and worker. At the bottom, in black, the local DNS names api.crc.testing and *.apps-crc.testing.](../images/openshift-openshift-local/1796027264823-120952909.png)

*One VM holds the whole cluster. DNS names on your machine point your browser and oc at it.*

- **crc CLI:** the command you type. It checks your host, downloads the cluster bundle and drives the VM.
- **Bundle:** a prebuilt disk image of an installed OpenShift cluster, several GB in size, cached under `~/.crc/cache`. That is why the first start is slow and later starts are faster.
- **Hypervisor:** Hyper-V on Windows, vfkit (built on Apple's Virtualization framework) on macOS, and libvirt with KVM on Linux.
- **The VM:** one node that is both control plane and worker. Run `oc get nodes` and you will see exactly one.
- **DNS:** the API is at `api.crc.testing:6443` and every Route lands under `*.apps-crc.testing`, for example the console at `console-openshift-console.apps-crc.testing`.

---

## 3. What You Need Before You Start: Presets and Hardware

OpenShift Local can run three different flavours, called **presets**. Pick the preset first, because it decides how much hardware you need.

| Preset | What you get | Minimum host resources | Pull secret needed? |
|---|---|---|---|
| openshift (default) | Full single node OpenShift Container Platform | 4 physical CPU cores, 10.5 GB free RAM, 35 GB disk | Yes, from your free Red Hat account |
| microshift | MicroShift, a very small OpenShift for edge devices | 2 CPU cores, 4 GB free RAM, 35 GB disk | Yes |
| okd | OKD, the community distribution of OpenShift | Similar to the openshift preset | No |

Those are minimums, not comfortable numbers. The default VM takes 4 vCPUs and 10,752 MiB of memory, which leaves a 16 GB laptop very little for your IDE and browser. For daily use of the openshift preset, 32 GB is the honest recommendation.

You also need the **pull secret**. Log in with a free Red Hat account at `console.redhat.com/openshift/create/local`, download the `crc` installer for your OS, and download or copy the pull secret from the same page. The pull secret lets the cluster pull Red Hat images.

> **Note**
> 
> OpenShift Local is for development and testing only. It is not supported for production, and you cannot upgrade it to a newer OpenShift version in place. To move to a newer version, install the newer crc release, run `crc delete` and start fresh.

---

## 4. Installing and Starting the Cluster

After installing the `crc` binary, the flow is always the same three steps.

![First row, left to right: crc setup checks the host. Then crc start, highlighted in yellow, boots the VM. Then oc login as developer. Second row: build and test with projects and routes. Then, in black, crc stop or crc delete to free RAM or reset.](../images/openshift-openshift-local/1796027266092-846452351.png)

*Setup once, start each working day, stop when you need your RAM back.*

#### Step 1: prepare the host

```bash
crc version
crc config set consent-telemetry no
crc setup
```

*`crc setup` checks virtualization support, installs what the hypervisor needs and downloads the bundle. Run it once per preset.*

#### Step 2: size the VM before the first start

```bash
crc config set cpus 6
crc config set memory 16384
crc config set disk-size 60
crc config view
```

*Memory is in MiB and disk size in GiB. Set these before `crc start`; CPU and memory changes on a running cluster apply after a stop and start.*

On Pari's new 32 GB laptop the output looked like this; your list may show more keys.

```plaintext
- consent-telemetry                     : no
- cpus                                  : 6
- disk-size                             : 60
- memory                                : 16384
```

#### Step 3: start the cluster

```bash
crc start -p ~/Downloads/pull-secret.txt
```

*The `-p` flag points to the pull secret file. Without it, crc asks you to paste the secret.*

The first start takes roughly 10 to 20 minutes depending on disk and CPU. When it finishes, the end of the output looks like this. The kubeadmin password is generated for each new cluster.

```plaintext
Started the OpenShift cluster.

The server is accessible via web console at:
  https://console-openshift-console.apps-crc.testing

Log in as administrator:
  Username: kubeadmin
  Password: 7zXkq-PbS3m-Ar4Lw-Qe9Tn

Log in as user:
  Username: developer
  Password: developer

Use the 'oc' command line interface:
  $ eval $(crc oc-env)
  $ oc login -u developer https://api.crc.testing:6443
```

---

## 5. Logging In and Deploying Your First App

crc ships a matching `oc` binary. `crc oc-env` prints the line that puts it on your PATH, and `eval` runs that line in your current shell.

```bash
eval "$(crc oc-env)"
oc login -u developer -p developer https://api.crc.testing:6443
oc get nodes
```

*Log in as the normal developer user first. Use kubeadmin only for cluster admin tasks such as installing operators.*

The `oc get nodes` call needs cluster admin rights, so a developer will see a Forbidden error. Logged in as kubeadmin on an OpenShift Local cluster, it looks like this; the version depends on your crc release.

```plaintext
NAME   STATUS   ROLES                         AGE   VERSION
crc    Ready    control-plane,master,worker   23d   v1.33.5
```

Notice the AGE. The bundle was installed by Red Hat weeks before you downloaded it, so the node always looks older than your cluster. Now deploy something real as the developer user.

```bash
oc new-project claims-dev
oc new-app https://github.com/sclorg/nodejs-ex --name claims-api
oc expose service/claims-api
oc get route claims-api
```

*`oc new-app` detects the Node.js code and starts a Source to Image build. `oc expose` creates a Route for the service.*

```plaintext
NAME         HOST/PORT                                  PATH   SERVICES     PORT       TERMINATION   WILDCARD
claims-api   claims-api-claims-dev.apps-crc.testing            claims-api   8080-tcp                 None
```

Open `http://claims-api-claims-dev.apps-crc.testing` in your browser and the sample app answers. That host name only resolves on your machine, because crc set up local DNS for the `apps-crc.testing` domain.

#### Commands you will use every day

| Command | What it does |
|---|---|
| crc status | Shows whether the VM and OpenShift are running, plus RAM and disk usage |
| crc console | Opens the web console in your browser |
| crc console --credentials | Prints the oc login commands for developer and kubeadmin |
| crc stop | Shuts the VM down and keeps the cluster, so your projects survive |
| crc delete | Deletes the VM and everything in the cluster; the cached bundle stays |
| crc cleanup | Undoes what crc setup changed on the host |

```bash
crc status
```

```plaintext
CRC VM:          Running
OpenShift:       Running (v4.20.5)
RAM Usage:       11.2GB of 16.4GB
Disk Usage:      24.6GB of 64.4GB (Inside the CRC VM)
Cache Usage:     27.8GB
Cache Directory: /Users/pari/.crc/cache
```

---

## 6. OpenShift Local Compared With Other Ways to Practise

| Option | Where it runs | Real OpenShift? | Cost | Best for |
|---|---|---|---|---|
| OpenShift Local | VM on your laptop | Yes, single node | Free | Daily dev and offline testing |
| Developer Sandbox for Red Hat OpenShift | Shared cluster hosted by Red Hat | Yes, but you get limited projects | Free, time limited | Quick tries with no hardware |
| Single Node OpenShift | One server or cloud VM | Yes, supported for production | Needs a subscription | Edge sites and small production |
| Full multi node cluster | Cloud or data centre | Yes | Highest | Real production |
| minikube or kind | Your laptop | No, plain Kubernetes | Free | Generic Kubernetes learning |

The big difference from minikube or kind is security and APIs. OpenShift runs containers with a random user ID under the restricted SCC by default, and it has Routes, BuildConfigs and ImageStreams. An image that runs as root on kind can fail on OpenShift with a permission error, and OpenShift Local lets you catch that on day one instead of in the shared cluster.

---

## 7. Pari's Week, Replayed Properly

After the frozen laptop, Pari learned the resource story and tried again. Here is the routine that stuck.

1. **Free memory first:** quit Docker Desktop, which runs its own VM, before starting crc.
2. **Size the VM:** `crc config set memory 16384` and `crc config set cpus 6` on the new 32 GB laptop, set once.
3. **Start in the morning:** `crc start` takes about 6 minutes once the bundle is cached.
4. **Test what OpenShift adds:** Routes, the restricted SCC and an image stream for the claims service.
5. **Stop at the end of the day:** `crc stop` gives the RAM back and keeps the project.
6. **Reset when it gets messy:** `crc delete` and `crc start` gives a clean cluster in under 15 minutes.

Within a week Pari caught two problems before they reached the shared cluster: a Dockerfile that wrote to `/app` as root, and a Route with the wrong target port. Neither needed a ticket. The team lead asked Pari to write the setup steps on the wiki, and four other developers moved their daily testing off the shared cluster.

> 💡 **What changed**
> 
> Nothing about the cluster. Pari used the same crc binary and the same bundle. What changed was treating OpenShift Local as a real VM with a real memory budget: size it on purpose, stop it when you are done, and delete it when you need a clean slate.

---

## 8. Common Myths

**✅ Pros**

- Reality: it runs the real OpenShift APIs, SCCs, Routes and console, just on one node.
- Reality: it is free with a Red Hat account; only production OpenShift needs a subscription.
- Reality: after the first start the bundle is cached and starts take a few minutes.
- Reality: newer releases mean a new crc version and a fresh cluster, not an in place upgrade.

**❌ Cons**

- Myth: OpenShift Local is a cut down simulator, not real OpenShift.
- Myth: you need a paid subscription to run OpenShift on your laptop.
- Myth: every start downloads gigabytes again.
- Myth: you can run oc adm upgrade on it like a normal cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Starting on a 16 GB laptop with everything open | Swapping, timeouts, a frozen machine | Close other VMs and heavy apps, or use the microshift preset |
| Changing memory on a running cluster and expecting it to apply | Nothing changes until the next start | Run crc stop, then crc start after crc config set |
| Doing all work as kubeadmin | Things work locally that fail for real developers | Use the developer user and switch only for admin tasks |
| Using a corporate VPN that overrides DNS | api.crc.testing and apps-crc.testing stop resolving | Check DNS first, or disconnect the VPN while testing |
| Treating crc delete like crc stop | All projects and data in the cluster are gone | Use crc stop to pause; keep manifests in Git |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to check for hands on OpenShift experience. The strong answer below names the mechanism, a real reason to use it and its limits.

| Question | What a strong answer includes |
|---|---|
| What is OpenShift Local? | Single node OpenShift in a VM for dev and test, formerly CodeReady Containers, crc CLI |
| How is it different from minikube? | Real OpenShift APIs, Routes, SCCs and console versus plain Kubernetes |
| What do you need to run it? | Hypervisor, enough cores and RAM, a pull secret from a free Red Hat account |
| Can you run production on it? | No; one node, no in place upgrades, not supported; use SNO or a full cluster |
| The console URL does not open. What do you check? | crc status, DNS for apps-crc.testing, VPN, then the VM resources |

#### A weak answer and a strong one

> OpenShift Local is like minikube for OpenShift. You install it and it gives you a cluster.

> OpenShift Local, which used to be CodeReady Containers, runs a single node OpenShift cluster in a VM using Hyper-V, vfkit or libvirt. You run crc setup, then crc start with the pull secret from a free Red Hat account. It gives real Routes, SCCs and the console, so I test that images run as a random non root user before they reach the shared cluster. It is not for production and cannot be upgraded in place. I give it 16 GB of RAM and stop it when I am done.

---

## 11. Try This Today

This exercise is free and takes about an hour on a machine with at least 16 GB of RAM.

- **Get the tool:** log in at `console.redhat.com/openshift/create/local`, download crc for your OS and the pull secret.
- **Low memory machine:** run `crc config set preset microshift` before `crc setup` to use far less RAM.
- **Start it:** run `crc setup`, then `crc start -p pull-secret.txt`, and note how long the first start takes.
- **Deploy:** log in as developer, create a project, run `oc new-app` on the nodejs-ex sample and open its Route.
- **Break and learn:** run `crc stop` and `crc start` and confirm your project survived, then try `crc delete` and see that it did not.

---

## 12. Key Takeaways

- OpenShift Local, formerly CodeReady Containers, runs a single node OpenShift cluster in a VM on your laptop.
- It uses Hyper-V, vfkit or libvirt, and its names are api.crc.testing and *.apps-crc.testing.
- Presets choose between OpenShift, MicroShift and OKD; the openshift preset needs real RAM, and 32 GB hosts are comfortable.
- The daily loop is crc start, oc login as developer, test, then crc stop; crc delete wipes the cluster.
- It is for development only: no production use and no in place upgrades.
- Next up is **Cluster configuration**, which shows how install-config.yaml and the cluster wide config resources shape a real OpenShift cluster.
