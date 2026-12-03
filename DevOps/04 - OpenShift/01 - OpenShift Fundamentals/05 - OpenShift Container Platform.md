# OpenShift Container Platform

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-container-platform

Samar was a platform engineer at a stockbroking firm in Mumbai with about 2 lakh active traders. The compliance team had one firm rule: trading data stays in the company's own data centre in Navi Mumbai, not in a public cloud. So when the firm bought OpenShift subscriptions to replace an ageing set of VMs, there was no managed service to lean on. Samar got six bare metal servers, a free weekend and a deadline: the new margin calculation service had to go live on the platform in two weeks.

The first install ran for nine hours on a Saturday and never finished. The bootstrap machine sat printing "waiting for API" while the masters kept rebooting. The second attempt on Sunday failed the same way. By Wednesday, after a third try, the launch had slipped by a week and Samar's manager was asking whether OpenShift was the wrong choice. It was not. Two small things were wrong: a missing `api-int` DNS record and a load balancer that did not forward port 22623. Samar had treated OpenShift Container Platform like an app to install, when it is really a platform you build on infrastructure you prepare first.

![Map of this topic. A black header node labelled OpenShift Container Platform points to a dashed box with six parts. What OCP is: self managed OpenShift. Inside a cluster: nodes and operators. Install methods: IPI, UPI and agent based. The install: DNS, load balancer and ignition. Day two: upgrades and etcd backups. And interview questions: what they really ask.](../images/openshift-openshift-container-platform/1796033447264-866312205.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift Container Platform Is

> 💡 **In one line**
> 
> OpenShift Container Platform, or OCP, is Red Hat's supported, self managed Kubernetes platform that your own team installs and operates on infrastructure you control, from bare metal and vSphere to cloud virtual machines.

OCP is the edition most people mean when they just say OpenShift. It includes the full platform: Kubernetes, the OpenShift API extras such as Routes, Builds and ImageStreams, the web console with administrator and developer views, the internal image registry, cluster monitoring, and add on services like OpenShift Pipelines, GitOps, Serverless and Service Mesh.

The managed services you will meet next, OpenShift Dedicated, ROSA and ARO, run this same platform. The difference with OCP is ownership. Red Hat gives you the software, updates and support. Your team runs the install, the upgrades, the certificates, the etcd backups and the 2 AM pages.

> Support means Red Hat helps you fix it. Management means someone else runs it. OCP gives you the first, not the second.

---

## 2. What Is Inside an OCP Cluster

A standard OCP cluster has three control plane nodes and two or more compute nodes. All control plane nodes run **Red Hat Enterprise Linux CoreOS**, an immutable OS that the cluster itself configures and updates.

![Architecture in three rows. Top row: a black load balancer node listening on ports 6443, 22623, 80 and 443, then a yellow node for 3 control plane nodes running the API server, etcd and scheduler. Middle row: a yellow node for the Cluster Version Operator that owns the release, then white cluster operators for ingress, network and monitoring. Bottom row: white compute nodes running RHCOS, CRI-O and kubelet, then a black node for your workloads: pods, routes and builds.](../images/openshift-openshift-container-platform/1796033448348-225987599.png)

*The Cluster Version Operator is the heart of OCP. It keeps every platform component at the version of the release you chose.*

- **Control plane nodes:** run the API server, etcd, the scheduler and controllers. Three of them keep etcd in quorum if one fails.
- **Compute nodes:** run your pods, on RHCOS by default, and the cluster manages their OS updates too.
- **Cluster Version Operator (CVO):** reads the release image and makes sure each component matches it.
- **Cluster operators:** about 30 of them, one per platform area: ingress, DNS, network, image registry, monitoring, authentication and more.
- **Machine Config Operator:** pushes OS configuration and updates to nodes, so you never SSH in to change files.

---

## 3. Install Methods and Topologies

OCP offers several ways to install, depending on how much of the infrastructure you want the installer to create.

| Method | Who creates the infrastructure | Typical use |
|---|---|---|
| Installer provisioned (IPI) | openshift-install creates VMs, networks and load balancers | AWS, Azure, Google Cloud, vSphere with permissions |
| User provisioned (UPI) | You build machines, DNS and load balancers first | Strict networks, bare metal, custom setups |
| Agent based installer | You boot a generated ISO on your machines, works offline | Bare metal and disconnected data centres |
| Assisted Installer | A web service on the Red Hat Hybrid Cloud Console guides you | First bare metal installs, small sites |

Topology is a separate choice. A **standard** cluster has 3 control plane plus 2 or more compute nodes. A **compact** cluster has 3 nodes that act as both control plane and compute. **Single Node OpenShift** puts everything on one machine for edge sites, with no high availability.

---

## 4. Preparing the Infrastructure for UPI

Samar used UPI on bare metal. Before running a single installer command, three things must be ready: DNS, a load balancer and an install config.

#### DNS records

| Record | Points to | Used for |
|---|---|---|
| api.ocp-prod.tradeco.internal | Load balancer | Kubernetes API for users and tools |
| api-int.ocp-prod.tradeco.internal | Load balancer | API for nodes inside the cluster |
| *.apps.ocp-prod.tradeco.internal | Load balancer, ingress side | Routes for apps and the console |
| master-0 to master-2, worker-0 to worker-2, bootstrap | Each node's IP, with reverse PTR records | Node names and certificates |

```bash
dig +short api.ocp-prod.tradeco.internal
dig +short api-int.ocp-prod.tradeco.internal
dig +short test.apps.ocp-prod.tradeco.internal
dig +short -x 10.20.0.11
```

*Check every record from the bastion host before you start. The last line is a reverse lookup for master-0.*

```plaintext
10.20.0.4
10.20.0.4
10.20.0.4
master-0.ocp-prod.tradeco.internal.
```

#### Load balancer ports

| Port | Backends | Purpose |
|---|---|---|
| 6443 | Bootstrap and control plane | Kubernetes API |
| 22623 | Bootstrap and control plane | Machine Config Server, nodes fetch their config here |
| 443 and 80 | Nodes running the ingress router | HTTPS and HTTP application traffic |

#### install-config.yaml

```yaml
apiVersion: v1
baseDomain: tradeco.internal
metadata:
  name: ocp-prod
compute:
  - name: worker
    hyperthreading: Enabled
    replicas: 0
controlPlane:
  name: master
  hyperthreading: Enabled
  replicas: 3
networking:
  networkType: OVNKubernetes
  clusterNetwork:
    - cidr: 10.128.0.0/14
      hostPrefix: 23
  serviceNetwork:
    - 172.30.0.0/16
  machineNetwork:
    - cidr: 10.20.0.0/24
platform:
  none: {}
pullSecret: '{"auths":{"cloud.openshift.com":{"auth":"REDACTED"}}}'
sshKey: 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExampleKeyOnly samar@bastion'
```

*`platform: none` means UPI with no cloud integration. Compute replicas are 0 because you add workers yourself. The pull secret comes from the Red Hat Hybrid Cloud Console.*

> **Note**
> 
> The cluster and service networks must not overlap with your office or data centre ranges. Samar checked that `10.128.0.0/14` was unused before keeping the default.

---

## 5. Running the Install and Checking It

![Install flow in three rows. Top row: install-config.yaml with domain, networks and pull secret, then in yellow ignition configs for bootstrap, master and worker. Middle row: boot RHCOS on the bootstrap and 3 masters, then in yellow bootstrap complete, remove bootstrap from the load balancer. Bottom row: approve worker CSRs so nodes join the cluster, then a black node: install complete, console and kubeadmin.](../images/openshift-openshift-container-platform/1796033449198-755389469.png)

*The bootstrap machine is temporary. It brings up the control plane, then you remove it.*

```bash
cp install-config.yaml ocp-prod/
openshift-install create manifests --dir ocp-prod
openshift-install create ignition-configs --dir ocp-prod
sha512sum ocp-prod/master.ign
```

*Copy the config into the install folder first, because the installer consumes it. This writes `bootstrap.ign`, `master.ign`, `worker.ign` and an `auth` folder.*

Each machine boots the RHCOS live ISO and installs to disk with its ignition file, served from a web server on the bastion.

```bash
sudo coreos-installer install /dev/sda \
  --ignition-url=http://10.20.0.5:8080/ocp-prod/master.ign \
  --ignition-hash="sha512-${MASTER_IGN_SHA512}"
```

```bash
openshift-install wait-for bootstrap-complete --dir ocp-prod --log-level=info
```

On Samar's fourth attempt the output looked like this; times and versions will differ.

```plaintext
INFO Waiting up to 20m0s (until 11:42AM IST) for the Kubernetes API at https://api.ocp-prod.tradeco.internal:6443...
INFO API v1.33.5 up
INFO Waiting up to 1h0m0s (until 12:24PM IST) for bootstrapping to complete...
INFO It is now safe to remove the bootstrap resources
INFO Time elapsed: 26m14s
```

After removing the bootstrap machine from the load balancer, the workers ask to join. Approve their certificate signing requests, then wait for the install to finish.

```bash
export KUBECONFIG=ocp-prod/auth/kubeconfig
oc get csr -o go-template='{{range .items}}{{if not .status}}{{.metadata.name}}{{"\n"}}{{end}}{{end}}' | xargs --no-run-if-empty oc adm certificate approve
openshift-install wait-for install-complete --dir ocp-prod
```

*Each worker sends two rounds of CSRs, so run the approve line again after a few minutes.*

```bash
oc get nodes
oc get clusteroperators | head -6
```

```plaintext
NAME       STATUS   ROLES                  AGE   VERSION
master-0   Ready    control-plane,master   52m   v1.33.5
master-1   Ready    control-plane,master   52m   v1.33.5
master-2   Ready    control-plane,master   51m   v1.33.5
worker-0   Ready    worker                 31m   v1.33.5
worker-1   Ready    worker                 31m   v1.33.5
worker-2   Ready    worker                 30m   v1.33.5
NAME                       VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication             4.20.4    True        False         False      12m
baremetal                  4.20.4    True        False         False      48m
cloud-controller-manager   4.20.4    True        False         False      51m
cloud-credential           4.20.4    True        False         False      55m
console                    4.20.4    True        False         False      17m
```

Every cluster operator should show `AVAILABLE True` and `DEGRADED False`. Any operator that does not is where you start looking.

---

## 6. Day Two: Upgrades and etcd Backups

With OCP, keeping the cluster current is your job. Upgrades come through **channels**: `candidate`, `fast`, `stable` and, for even numbered minor versions, `eus` with longer support.

```bash
oc adm upgrade channel stable-4.20
oc adm upgrade
```

```plaintext
Cluster version is 4.20.4

Upstream is unset, so the cluster will use an appropriate default.
Channel: stable-4.20 (available channels: candidate-4.20, candidate-4.21, eus-4.20, fast-4.20, fast-4.21, stable-4.20, stable-4.21)

Recommended updates:

  VERSION     IMAGE
  4.20.6      quay.io/openshift-release-dev/ocp-release@sha256:9c2e4b7d1a6f3e8c5b0a2d4f6e8a1c3b5d7f9e0a2c4b6d8f1e3a5c7b9d0f2e4a
  4.20.5      quay.io/openshift-release-dev/ocp-release@sha256:1b3d5f7a9c2e4b6d8f0a1c3e5b7d9f2a4c6e8b0d1f3a5c7e9b2d4f6a8c0e1b3d
```

```bash
oc adm upgrade --to=4.20.6
oc get clusterversion
```

Before every upgrade, back up etcd. The script ships on every control plane node.

```bash
oc debug node/master-0 -- chroot /host /usr/local/bin/cluster-backup.sh /home/core/assets/backup
```

*This saves an etcd snapshot and the static pod resources. Copy them off the node afterwards, because a backup on the node you lose is no backup.*

```plaintext
snapshot db and kube resources are successfully saved to /home/core/assets/backup
```

| Task | Who does it on OCP | Who does it on a managed edition |
|---|---|---|
| Install and size the cluster | Your team | SRE, you pick the size |
| Minor and patch upgrades | Your team, on your schedule | SRE, inside your chosen window |
| etcd backups and restore tests | Your team | SRE |
| Certificates, load balancer, DNS | Your team | SRE and the cloud |
| Apps, projects, RBAC, quotas | Your team | Your team |

---

## 7. Samar's Install, Done Properly

1. **Checklist first:** every DNS record, forward and reverse, tested with `dig` from the bastion.
2. **Load balancer:** ports 6443 and 22623 to bootstrap plus masters, 80 and 443 to workers, verified with `curl -k https://api-int.ocp-prod.tradeco.internal:22623/config/master` once bootstrap was up.
3. **Fresh ignition:** regenerated the same morning, because the certificates inside expire after 24 hours.
4. **Install:** bootstrap complete in 26 minutes, workers approved, install complete in 52 minutes total.
5. **Health:** all cluster operators Available and not Degraded.
6. **Day two plan:** stable channel, monthly patch upgrades, etcd backup before each, copied to a separate backup server.

> 💡 **What changed**
> 
> The fourth install took under an hour, and the margin service went live on the new cluster that Friday. The software was the same on every attempt. What changed was preparing the infrastructure OCP expects before asking it to install itself.

---

## 8. Common Myths

**✅ Pros**

- Reality: Red Hat supports OCP fully, but your team operates it day to day.
- Reality: OCP runs on bare metal, vSphere, OpenStack and every major cloud.
- Reality: RHCOS nodes are managed by the Machine Config Operator, not by SSH and manual edits.
- Reality: upgrades are routine when you follow channels and back up etcd first.

**❌ Cons**

- Myth: a support subscription means Red Hat runs the cluster for you.
- Myth: OCP only works in a cloud.
- Myth: you configure OpenShift nodes by logging in and editing files.
- Myth: OpenShift upgrades are so risky that clusters should stay on one version.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping the api-int record | Nodes cannot reach the API, bootstrap never completes | Test api, api-int and *.apps with dig first |
| Not forwarding port 22623 | Masters cannot fetch their machine config and keep rebooting | Send 6443 and 22623 to bootstrap and masters |
| Reusing day old ignition files | Certificates inside have expired and nodes fail to join | Regenerate ignition configs on install day |
| Forgetting the second round of CSRs | Workers stay NotReady | Approve pending CSRs again after a few minutes |
| Staying on one version for a year | Out of support and a long chain of upgrades later | Patch monthly and plan minor upgrades each release |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is OCP and how is it different from ROSA? | Same platform; OCP is self managed, ROSA has Red Hat SRE run the control plane |
| IPI vs UPI? | IPI creates infrastructure for you; UPI needs your own DNS, load balancer and machines |
| What does the bootstrap node do? | Temporarily hosts the control plane until the masters take over, then is removed |
| What is the Cluster Version Operator? | Reads the release image and keeps all cluster operators at that version |
| How do you back up an OCP cluster? | cluster-backup.sh on a control plane node via oc debug, copied off the node |

#### A weak answer and a strong one

> OCP is the paid version of OpenShift that companies install on their servers.

> OCP is Red Hat's self managed OpenShift. The platform is the same as ROSA or ARO, but my team owned the install, upgrades and etcd backups. We installed with UPI on bare metal, so we prepared DNS for api, api-int and apps and a load balancer on 6443, 22623, 80 and 443. After install we kept to the stable channel and ran cluster-backup.sh before each upgrade.

The strong answer explains ownership, shows real install knowledge and ends with an operating routine, which is what interviewers want to hear for a platform role.

---

## 11. Try This Today

You can practise the OCP admin side for free in about 45 minutes.

- **Get a cluster:** install OpenShift Local on a laptop with 16 GB RAM or more, using a free Red Hat account for the pull secret.
- **Inspect it:** log in as kubeadmin and run `oc get nodes`, `oc get clusteroperators` and `oc get clusterversion`.
- **Read the config:** download `openshift-install` and run `openshift-install explain installconfig.networking` to see every network field.
- **Write one:** draft an install-config.yaml for a pretend 3 master, 3 worker UPI cluster and list the DNS records and load balancer ports it needs.

---

## 12. Key Takeaways

- OCP is the full, supported OpenShift platform that your own team installs and runs.
- A standard cluster has 3 control plane nodes on RHCOS, compute nodes and about 30 cluster operators managed by the CVO.
- IPI builds infrastructure for you; UPI, agent based and Assisted Installer suit bare metal and strict networks.
- Most failed UPI installs come from DNS and load balancer gaps, so check api-int and port 22623 first.
- Upgrades follow channels, and an etcd backup comes before every one.
- Next up is **OpenShift Dedicated**, which shows what changes when Red Hat SRE run this same platform for you.
