# Installing OpenShift

*OpenShift › OpenShift Installation & Setup*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-installing-openshift

Saanvi was a platform engineer at an insurance company in Chennai. The last OpenShift cluster there had been built by hand on VMware by a contractor, and it took 11 days. The wildcard DNS record for apps was missing, the load balancer pointed at the wrong port, and the first attempt failed so late that its certificates expired and everything had to start again.

Now the head of engineering wanted a development cluster on AWS in Mumbai for 60 developers, and gave Saanvi one week. Saanvi had used `oc` for two years but had never installed a cluster. The plan was simple: understand the install process properly before touching anything, so the 11 days did not repeat. This topic is that understanding.

![Map of this topic. At the top is Installing OpenShift. Below it are six parts: install methods, IPI, UPI, Assisted and Agent. Before you start, pull secret, DNS and sizes. install-config.yaml, the one input file. Bootstrap to cluster, what happens inside. After the install, health checks and kubeadmin. And interview questions, what they really ask.](../images/openshift-installing-openshift/1796033094191-999255838.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Installing OpenShift Means

> 💡 **In one line**
> 
> Installing OpenShift means turning a short description of the cluster you want into running Red Hat Enterprise Linux CoreOS machines with a full control plane and all cluster operators, usually with the openshift-install program and a single file called install-config.yaml.

OpenShift 4 is opinionated about installs. You do not install Kubernetes and then add pieces. The installer for one exact release, such as 4.17.5, knows which operating system image, which operators and which versions belong together. Every control plane node runs **Red Hat Enterprise Linux CoreOS** (RHCOS), an immutable OS that the cluster itself updates later.

What changes between installs is who creates the infrastructure (machines, networks, DNS, load balancers) and how the nodes get their first configuration. That choice gives you the install methods.

---

## 2. The Install Methods

| Method | Who builds the infrastructure | Best for |
|---|---|---|
| Installer-provisioned (IPI) | The installer, through the cloud or vSphere API | AWS, Azure, GCP, vSphere when you want speed and defaults |
| User-provisioned (UPI) | You: VMs, DNS, load balancers, then boot with Ignition | Strict networks, custom tooling, unsupported platforms |
| Assisted Installer | You boot a discovery ISO; a web service guides the rest | Bare metal and first time installs with checks before you start |
| Agent based | You boot an ISO built locally; works fully offline | Disconnected and air gapped data centres |
| Managed services | Red Hat with AWS, Microsoft or IBM | ROSA, Azure Red Hat OpenShift, OpenShift Dedicated |
| OpenShift Local | A single VM on your laptop | Learning and local testing, not production |

Single Node OpenShift is not a separate method. It is a topology, one node doing both control plane and worker jobs, which you install with the Assisted Installer, the Agent based installer or a manual flow. The next topics cover each method in depth.

![Decision flow for choosing a method. Start, in black: you need a cluster. First question, in yellow: should Red Hat run it? If yes, use a managed service such as ROSA, ARO or OpenShift Dedicated. If no, the next yellow question: can the installer create infrastructure through a cloud or vSphere API? If yes, use IPI, where the installer builds everything. If no, the last yellow question: do you want a guided web flow? If yes, use the Assisted Installer from the Hybrid Cloud Console. If no, use UPI or the Agent based installer, where you build the infrastructure or boot an ISO.](../images/openshift-installing-openshift/1796033096385-606704775.png)

*Three questions pick the method for most teams.*

---

## 3. Before You Start

Most failed installs fail on preparation, not on the installer. Saanvi made a checklist.

- **Red Hat account and pull secret:** download it from `console.redhat.com/openshift/install/pull-secret`. It lets the cluster pull images from Red Hat registries.
- **Matching tools:** `openshift-install` and `oc` for the exact release you want.
- **An SSH key:** added to every node for the `core` user, for debugging only.
- **A base domain:** for AWS IPI, a public Route 53 hosted zone such as `example.com`.
- **Cloud quotas and permissions:** enough vCPUs, Elastic IPs and NAT gateways in the region, and an IAM identity the installer can use.

| Machine | Count | Minimum vCPU | Minimum RAM | Disk |
|---|---|---|---|---|
| Bootstrap | 1, deleted after install | 4 | 16 GB | 100 GB |
| Control plane | 3 | 4 | 16 GB | 100 GB |
| Compute (worker) | 2 or more | 2 | 8 GB | 100 GB |

The cluster also needs three DNS names under `<cluster>.<base domain>`: `api` and `api-int` for the API on port 6443 (and the machine config server on 22623), and the wildcard `*.apps` for routes on ports 80 and 443. IPI creates these for you; with UPI, a missing `*.apps` record is exactly the mistake that cost the contractor days.

```bash
#!/usr/bin/env bash
set -euo pipefail

VERSION=4.17.5
BASE=https://mirror.openshift.com/pub/openshift-v4/clients/ocp/${VERSION}

curl -sSLO "${BASE}/openshift-install-linux.tar.gz"
curl -sSLO "${BASE}/openshift-client-linux.tar.gz"
tar -xzf openshift-install-linux.tar.gz openshift-install
tar -xzf openshift-client-linux.tar.gz oc kubectl
sudo mv openshift-install oc kubectl /usr/local/bin/

openshift-install version
oc version --client
```

*get-tools.sh: downloads the installer and client for one exact release from the public mirror.*

```plaintext
openshift-install 4.17.5
built from commit 5e9c3d8a1f0b7c24d6e8a9b31c0f2d4e7a6b5c19
release image quay.io/openshift-release-dev/ocp-release@sha256:8a1f...
release architecture amd64
Client Version: 4.17.5
Kustomize Version: v5.0.4-0.20230601165947-6ce0bf390ce3
```

---

## 4. install-config.yaml: the One Input File

Run `openshift-install create install-config --dir dev` and the installer asks a few questions (platform, region, base domain, cluster name, pull secret) and writes the file. Saanvi then edited it for Mumbai.

```yaml
apiVersion: v1
baseDomain: example.com
metadata:
  name: dev
controlPlane:
  name: master
  replicas: 3
  platform:
    aws:
      type: m6i.xlarge
compute:
- name: worker
  replicas: 3
  platform:
    aws:
      type: m6i.xlarge
networking:
  networkType: OVNKubernetes
  clusterNetwork:
  - cidr: 10.128.0.0/14
    hostPrefix: 23
  machineNetwork:
  - cidr: 10.0.0.0/16
  serviceNetwork:
  - 172.30.0.0/16
platform:
  aws:
    region: ap-south-1
publish: External
pullSecret: '{"auths":{"cloud.openshift.com":{"auth":"b3Blbn...","email":"saanvi@example.com"}}}'
sshKey: ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK3v saanvi@laptop
```

*The cluster will be reachable at api.dev.example.com and *.apps.dev.example.com.*

| Field | What it controls |
|---|---|
| baseDomain + metadata.name | All DNS names: api.dev.example.com, *.apps.dev.example.com |
| controlPlane | 3 control plane nodes; m6i.xlarge gives 4 vCPU and 16 GiB |
| compute | Initial worker count and size; you can scale later with MachineSets |
| networking | Pod, service and node address ranges; must not overlap your VPN or VPC peers |
| platform | Where to build, here AWS ap-south-1 |
| publish | External for public endpoints, Internal for private only clusters |

> **Note**
> 
> The installer consumes install-config.yaml and deletes it from the folder when it runs. Copy it somewhere safe first, ideally into Git with the pull secret removed.

---

## 5. What Happens Inside the Install

`openshift-install create cluster --dir dev` runs a chain of steps that is the same idea on every platform.

![Install flow in three rows. Top row: install-config.yaml, what you want, leads to manifests and Ignition configs made by the installer. Second row: machines are created, a bootstrap node plus 3 control plane nodes, then the bootstrap node runs a temporary API and etcd, highlighted in yellow. Third row: the control plane takes over and the bootstrap is destroyed, highlighted in yellow, then cluster operators such as ingress, console and registry roll out. At the bottom, in black: install complete, with a kubeconfig and the console URL.](../images/openshift-installing-openshift/1796033095287-924578425.png)

*The bootstrap node is scaffolding. It builds the real control plane and then goes away.*

1. The installer turns install-config.yaml into Kubernetes manifests and **Ignition** configs, the first boot instructions for RHCOS.
2. It creates the bootstrap machine and 3 control plane machines (with IPI it also creates the VPC, subnets, load balancers and DNS).
3. The bootstrap node starts a temporary API server and etcd, and serves configuration to the control plane nodes.
4. The control plane nodes form their own etcd cluster and API, then the bootstrap node is destroyed.
5. The Cluster Version Operator rolls out every cluster operator, workers join, and the installer waits for all operators to settle.

Ignition configs carry certificates that are valid for 24 hours, so finish the install within a day of generating them. This is why the contractor's slow, broken first attempt had to be thrown away.

---

## 6. Running the Installer and Checking the Cluster

```bash
openshift-install create cluster --dir dev --log-level=info
```

*Runs every step above. Keep the terminal open or run it inside tmux.*

On Saanvi's run in ap-south-1 the end of the output looked like this, trimmed; times and names on yours will differ, and the real password is printed where it is hidden here.

```plaintext
INFO Creating infrastructure resources...
INFO Waiting up to 20m0s (until 11:42AM IST) for the Kubernetes API at https://api.dev.example.com:6443...
INFO API v1.30.6 up
INFO Waiting up to 45m0s (until 12:07PM IST) for bootstrapping to complete...
INFO Destroying the bootstrap resources...
INFO Waiting up to 40m0s (until 12:21PM IST) for the cluster at https://api.dev.example.com:6443 to initialize...
INFO Install complete!
INFO To access the cluster as the system:admin user when using 'oc', run 'export KUBECONFIG=/home/saanvi/dev/auth/kubeconfig'
INFO Access the OpenShift web-console here: https://console-openshift-console.apps.dev.example.com
INFO Login to the console with user: "kubeadmin", and password: "xxxxx-xxxxx-xxxxx-xxxxx"
INFO Time elapsed: 41m7s
```

```bash
export KUBECONFIG=$HOME/dev/auth/kubeconfig
oc get nodes
oc get clusterversion
oc get co | grep -v 'True        False         False'
```

*Nodes Ready, the version settled, and only the header row left from the filter means a healthy cluster.*

```plaintext
NAME                                         STATUS   ROLES                  AGE   VERSION
ip-10-0-14-201.ap-south-1.compute.internal   Ready    control-plane,master   38m   v1.30.6
ip-10-0-29-87.ap-south-1.compute.internal    Ready    worker                 21m   v1.30.6
...
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.17.5    True        False         6m      Cluster version is 4.17.5
NAME                    VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
```

#### Protect the install folder

- **auth/kubeconfig:** permanent cluster admin access. Treat it like a root password.
- **auth/kubeadmin-password:** the temporary console admin. Remove it with `oc delete secrets kubeadmin -n kube-system` once a real identity provider and a cluster admin user work.
- **metadata.json:** needed by `openshift-install destroy cluster --dir dev` to find and delete everything.
- **.openshift_install.log:** the full debug log, the first thing to read when an install fails.

---

## 7. Saanvi's Install, Start to Finish

1. **Day 1:** pull secret, tools for 4.17.5, a Route 53 hosted zone and an IAM user for the installer.
2. **Day 1:** quota check in ap-south-1 for vCPUs, Elastic IPs and NAT gateways, raised before starting.
3. **Day 2:** install-config.yaml written, reviewed and copied into Git without the pull secret.
4. **Day 2:** `openshift-install create cluster`, done in 41 minutes.
5. **Day 2:** health checks, an identity provider for the 60 developers, then kubeadmin removed.

> 💡 **What changed**
> 
> The installer did the hard parts the contractor had done by hand: DNS, load balancers, certificates and ordering. Saanvi's job was the preparation and the one input file. A week of budget turned into two days of work, and the cluster could be rebuilt the same way from Git.

---

## 8. Common Myths

**✅ Pros**

- Reality: IPI on a supported cloud usually finishes in under an hour.
- Reality: the bootstrap node is temporary and is deleted after install.
- Reality: you can practise for free with OpenShift Local or the Developer Sandbox.
- Reality: the installer version decides the cluster version, so match them.

**❌ Cons**

- Myth: installing OpenShift always takes weeks of manual work.
- Myth: the bootstrap node stays as a fourth control plane node.
- Myth: you need a paid subscription before you can learn OpenShift.
- Myth: any openshift-install binary can install any OpenShift version.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Not keeping a copy of install-config.yaml | The installer deletes it and nobody knows the settings | Copy it first, store it in Git without secrets |
| Losing the install folder | No kubeconfig and no metadata.json to destroy the cluster | Back up auth/ and metadata.json securely |
| Skipping quota checks | Install fails halfway with a limit error | Check vCPU, EIP and NAT quotas in the region first |
| Overlapping network ranges | Pods cannot reach VPN or peered networks | Pick pod and service CIDRs that do not clash |
| Keeping kubeadmin forever | A shared admin password nobody owns | Add an identity provider, then delete kubeadmin |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What install methods does OpenShift offer? | IPI, UPI, Assisted, Agent based, managed services, and when to pick each |
| What is the bootstrap node for? | Temporary API and etcd that build the real control plane, then it is removed |
| What goes into install-config.yaml? | Base domain, name, control plane and compute pools, networking, platform, pull secret, SSH key |
| Which DNS records does a cluster need? | api, api-int and *.apps under the cluster domain, with ports 6443, 22623, 80 and 443 |
| What do you do right after an install? | Check nodes, cluster version and operators, add an identity provider, remove kubeadmin |

#### A weak answer and a strong one

> You download the installer and run it, and it creates the cluster for you.

> You choose a method first: IPI when the installer can drive a cloud API, UPI or Agent based for strict or offline sites, Assisted for guided bare metal. With IPI you prepare the pull secret, a base domain and quotas, write install-config.yaml and run create cluster. A bootstrap node brings up the control plane, then the CVO rolls out operators. Our AWS Mumbai dev cluster took 41 minutes, and we kept install-config in Git so we can rebuild it.

---

## 11. Try This Today

You can learn the install flow without paying for a cloud cluster.

- **Read the schema:** download `openshift-install` with the script above and run `openshift-install explain installconfig.platform.aws` to see every AWS field.
- **Run a real install on your laptop:** install OpenShift Local with a free Red Hat developer account, then `crc setup` and `crc start`. It needs about 10.5 GB of RAM for the VM.
- **Check health:** log in as kubeadmin and run `oc get nodes`, `oc get clusterversion` and `oc get co`.
- **Write your own:** draft an install-config.yaml for a 3 control plane, 2 worker cluster with your own cluster name and region, and compare it with the one above.

---

## 12. Key Takeaways

- OpenShift installs one exact release on RHCOS nodes, driven by openshift-install and install-config.yaml.
- The method depends on who builds the infrastructure: IPI, UPI, Assisted, Agent based or a managed service.
- Preparation wins installs: pull secret, matching tools, DNS for api, api-int and *.apps, and quotas.
- A temporary bootstrap node builds the control plane, then the CVO rolls out every cluster operator.
- Guard the install folder and replace kubeadmin with a real identity provider.
- Next up is **Installer-provisioned infrastructure**, which goes deep into IPI: what it creates in your cloud account and how to customise it.
