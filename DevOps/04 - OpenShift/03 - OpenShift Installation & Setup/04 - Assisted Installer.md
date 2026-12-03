# Assisted Installer

*OpenShift › OpenShift Installation & Setup*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-assisted-installer

Shaurya was the only platform engineer at a cold chain logistics company in Pune. The company had bought six Dell servers for a colocation rack in Hinjawadi, and leadership wanted a production OpenShift cluster on them before a new warehouse app went live for 1,200 delivery drivers. Shaurya had read the documentation for a user provisioned install and started the old way: a PXE server, an HAProxy box, DNS records, Ignition files and a temporary bootstrap machine.

Four days later there was still no cluster. The first attempt failed because of a typo in one DNS record. The second failed because the Ignition files had sat around for more than 24 hours and their bootstrap certificates had expired. The colocation provider charged ₹2,500 for every remote hands visit to swap a USB stick, and Shaurya had already paid for three. On the fifth morning a senior engineer from a partner company asked one question on a call: "Why are you not using the Assisted Installer?"

![Map of this topic. A black header node named Assisted Installer points to six parts. What it is, a guided web installer. How it works, discovery ISO and agents. Before you start, hosts, VIPs and DNS. The API, the same flow with curl. Watching the install, status, kubeconfig and oc. Interview questions, what they really ask.](../images/openshift-assisted-installer/1796027324542-421232354.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Assisted Installer Is

> 💡 **In one line**
> 
> The Assisted Installer is a Red Hat hosted service that installs OpenShift on your own machines by booting them from a discovery ISO, checking their hardware and network for you, and then running the whole install from a web console or a REST API.

You open it from the Red Hat Hybrid Cloud Console at `console.redhat.com`, under OpenShift, then *Create cluster*, then the *Datacenter* tab. It is aimed at bare metal servers and on premises virtual machines, but it also works on vSphere, Nutanix and plain KVM guests.

The big idea is simple. Instead of you preparing PXE, a bootstrap node and an external load balancer, the service gives you one ISO. Every machine boots it, an agent reports back what the machine looks like, and the service refuses to start until every check passes. Most install failures are caught before anything is written to disk.

---

## 2. Where It Fits Among OpenShift Install Methods

OpenShift has several ways to install. They all end with the same product. The difference is how much you prepare yourself and whether the machines need internet.

| Method | Who prepares infrastructure | Needs internet during install | Best for |
|---|---|---|---|
| Installer provisioned (IPI) | openshift-install creates VMs, network, load balancers | Usually yes | AWS, Azure, GCP, vSphere with API access |
| User provisioned (UPI) | You build everything by hand | Optional with a mirror | Unusual setups that need full control |
| Assisted Installer | You boot the ISO, the service checks and installs | Yes, the service is SaaS | Bare metal and on premises VMs with internet |
| Agent based installer | You boot an ISO built locally | No, works disconnected | Air gapped and regulated sites |

The Assisted Installer and the agent based installer share the same engine underneath, called the assisted service. The hosted version runs it for you at Red Hat. The agent based installer runs it on one of your own machines, which is the next topic.

---

## 3. How It Works Behind the Scenes

Here is the full path from a form in the browser to a running cluster.

![Flow in three rows of two. First row, left to right: you define the cluster in the console or the REST API, then the discovery ISO is used to boot every host. Second row: an agent on each host sends its hardware inventory, highlighted in yellow, then pre flight checks on CPU, RAM, disk, NTP and DNS, also in yellow. Third row: install, which writes RHCOS to disk and reboots. Finally a running cluster with a kubeconfig and the web console, in black.](../images/openshift-assisted-installer/1796027325940-604721672.png)

*Nothing is installed until every host passes its checks.*

- **Discovery ISO:** a small Red Hat Enterprise Linux CoreOS live image with your SSH key and the agent baked in. You can pick a full image of roughly 1 GB, or a minimal image that is much smaller and downloads the rest at boot.
- **Agent:** a service on each booted host that talks to the Assisted Installer over HTTPS. It reports CPUs, memory, disks, NICs and network reachability.
- **Validations:** host checks such as enough RAM and a large enough disk, and cluster checks such as NTP sync, DNS records resolving and every host reaching every other host.
- **Bootstrap:** there is no separate bootstrap machine. One control plane host temporarily plays that role and then joins the cluster as a normal control plane node.

---

## 4. Before You Start: Hosts, Network and DNS

Most failed installs trace back to one of these. Check them before you even download the ISO. The figures below are the documented minimums for a multi node cluster; production clusters usually need more.

| Item | Control plane hosts | Compute hosts |
|---|---|---|
| Count | 3 for a highly available cluster | 0 or more (3 or more for production) |
| CPU | 4 cores minimum | 2 cores minimum |
| Memory | 16 GB minimum | 8 GB minimum |
| Install disk | 100 GB, fast SSD or NVMe for etcd | 100 GB |
| Network | Same layer 2 network, DHCP or static IPs | Same as control plane |

#### Networking choices

With **cluster managed networking** you give two free IP addresses on the machine network: an API VIP and an Ingress VIP. OpenShift runs keepalived and HAProxy on the nodes to hold them. With **user managed networking** you bring your own load balancer, which suits networks where hosts sit in different subnets.

![Decision diagram. A black header asks who load balances the API and the apps. Left branch, in yellow: cluster managed networking, where you give two VIPs, which leads to keepalived and HAProxy inside the cluster. Right branch, in white: user managed networking, with no VIPs in the form, which leads to your own external load balancer. Both branches end at a yellow node: DNS records, where api and *.apps point.](../images/openshift-assisted-installer/1796027327349-941111088.png)

*Either way, DNS must point api and *.apps at the right place.*

#### DNS records you need

```plaintext
api.wh-prod.dc1.coldchain.in      A   10.20.0.10
*.apps.wh-prod.dc1.coldchain.in   A   10.20.0.11
```

*For cluster wh-prod under base domain dc1.coldchain.in. The first IP is the API VIP and the second is the Ingress VIP.*

You also need a **pull secret** from `console.redhat.com/openshift/install/pull-secret`, an SSH public key so you can log in to hosts as the `core` user, and working NTP so every host agrees on the time.

---

## 5. Creating a Cluster in the Console

This is the path Shaurya took on the fifth morning. Each step is a page in the wizard.

1. **Cluster details:** name `wh-prod`, base domain `dc1.coldchain.in`, OpenShift version, CPU architecture. The pull secret is filled in automatically because you are logged in.
2. **Static network:** choose DHCP, or static IPs, bonds and VLANs written in nmstate YAML or the form view.
3. **Operators:** optionally add operators such as OpenShift Virtualization or Logical Volume Manager Storage so they install with the cluster.
4. **Host discovery:** click *Add hosts*, paste your SSH key, pick the minimal or full ISO and download it.
5. **Boot the hosts:** mount the ISO through the server's BMC virtual media (iDRAC, iLO) or a USB stick and boot each one once.
6. **Assign roles:** hosts appear in the table within a few minutes. Set three as control plane and the rest as workers, or leave auto assign.
7. **Networking:** pick cluster managed networking and type the API and Ingress VIPs.
8. **Review and create:** once every host shows *Ready*, click *Install cluster*.

> **Note**
> 
> After the install writes to disk, each host reboots. The server must boot from its hard disk now, not from the ISO again. If virtual media stays first in the boot order, the host boots back into discovery and the install stalls.

---

## 6. Driving the Same Flow From the API

Everything the wizard does is also available on a REST API at `api.openshift.com`. First get an offline token from `console.redhat.com/openshift/token` and keep it in an environment variable, never in Git.

```bash
#!/usr/bin/env bash
set -euo pipefail

API="https://api.openshift.com/api/assisted-install/v2"
TOKEN=$(curl -s https://sso.redhat.com/auth/realms/redhat-external/protocol/openid-connect/token \
  -d grant_type=refresh_token -d client_id=cloud-services \
  -d refresh_token="${OFFLINE_TOKEN}" | jq -r .access_token)
PULL=$(cat pull-secret.txt)
KEY=$(cat ~/.ssh/id_ed25519.pub)

jq -n --arg ps "$PULL" --arg key "$KEY" '{
  name: "wh-prod", openshift_version: "4.20", cpu_architecture: "x86_64",
  base_dns_domain: "dc1.coldchain.in", high_availability_mode: "Full",
  api_vips: [{ip: "10.20.0.10"}], ingress_vips: [{ip: "10.20.0.11"}],
  pull_secret: $ps, ssh_public_key: $key }' > cluster.json

CLUSTER_ID=$(curl -s -X POST "${API}/clusters" \
  -H "Authorization: Bearer ${TOKEN}" -H "Content-Type: application/json" \
  -d @cluster.json | jq -r .id)
echo "cluster: ${CLUSTER_ID}"

jq -n --arg cid "$CLUSTER_ID" --arg ps "$PULL" --arg key "$KEY" '{
  name: "wh-prod-infra", cluster_id: $cid, openshift_version: "4.20",
  cpu_architecture: "x86_64", image_type: "minimal-iso",
  pull_secret: $ps, ssh_authorized_key: $key }' > infraenv.json

INFRA_ID=$(curl -s -X POST "${API}/infra-envs" \
  -H "Authorization: Bearer ${TOKEN}" -H "Content-Type: application/json" \
  -d @infraenv.json | jq -r .id)
echo "infra-env: ${INFRA_ID}"

curl -s "${API}/infra-envs/${INFRA_ID}/downloads/image-url" \
  -H "Authorization: Bearer ${TOKEN}" | jq -r .url
```

*Swap the long lived offline token for a short lived access token, create the cluster, create an infra env that defines the ISO, then print the ISO download URL.*

```plaintext
cluster: 6f1d2c8a-41b7-4e0f-9a35-0c2e7d4b9a12
infra-env: b83e9f05-7c21-4d6a-8e44-5a91c0f3d7e6
https://api.openshift.com/api/assisted-images/bytoken/eyJhbGciOi.../4.20/x86_64/minimal.iso
```

*Typical output. The IDs and the token in the URL are unique to your run, and the URL expires after a few hours.*

An **infra env** describes how the discovery ISO is built: SSH key, proxy, static networking and image type. One cluster can have more than one infra env, for example when two racks use different VLANs.

#### Checking hosts and starting the install

```bash
curl -s "${API}/infra-envs/${INFRA_ID}/hosts" -H "Authorization: Bearer ${TOKEN}" \
  | jq -r '.[] | [.requested_hostname, .role, .status] | @tsv'
```

*List every discovered host with its role and status.*

```plaintext
wh-cp-1	master	known
wh-cp-2	master	known
wh-cp-3	master	known
wh-w-1	worker	known
wh-w-2	worker	known
wh-w-3	worker	insufficient
```

*Output after all six servers booted. The API still calls control plane hosts master.*

`known` means the host passed every check. `insufficient` means one failed, and the host's `status_info` field says which one. In Shaurya's rack, wh-w-3 had a 64 GB SATA disk left over from an old project. Swapping it for the right 480 GB SSD fixed it. Then the install starts with one call.

```bash
curl -s -X POST "${API}/clusters/${CLUSTER_ID}/actions/install" \
  -H "Authorization: Bearer ${TOKEN}" | jq -r .status
```

```plaintext
preparing-for-installation
```

---

## 7. Watching the Install and Getting Access

The cluster moves through clear states: `ready`, `preparing-for-installation`, `installing`, `finalizing` and `installed`. The console shows a progress bar and per host events. On healthy hardware it usually finishes in about an hour.

```bash
curl -s "${API}/clusters/${CLUSTER_ID}" -H "Authorization: Bearer ${TOKEN}" \
  | jq -r '.status + " " + (.progress.total_percentage | tostring)'
```

```plaintext
installing 46
```

When it reaches `installed`, download the kubeconfig and log in. The console also shows the `kubeadmin` password and the web console URL. Store both somewhere safe, then add a proper identity provider and remove kubeadmin.

```bash
curl -s -o kubeconfig "${API}/clusters/${CLUSTER_ID}/downloads/credentials?file_name=kubeconfig" \
  -H "Authorization: Bearer ${TOKEN}"
export KUBECONFIG=$PWD/kubeconfig
oc get nodes
oc get clusterversion
```

```plaintext
NAME      STATUS   ROLES                  AGE   VERSION
wh-cp-1   Ready    control-plane,master   58m   v1.33.5
wh-cp-2   Ready    control-plane,master   58m   v1.33.5
wh-cp-3   Ready    control-plane,master   41m   v1.33.5
wh-w-1    Ready    worker                 36m   v1.33.5
wh-w-2    Ready    worker                 36m   v1.33.5
wh-w-3    Ready    worker                 35m   v1.33.5
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.20.4    True        False         7m      Cluster version is 4.20.4
```

*Example from an OpenShift 4.20 cluster. wh-cp-3 is younger because it played bootstrap first and joined last.*

> 💡 **What changed for Shaurya**
> 
> The servers, the rack and the DNS server were the same. What changed was that the service checked every host before touching a disk. The bad SSD and a missing *.apps record both showed up as red warnings in the browser, not as a failed bootstrap at 3 AM. The cluster was installed in 82 minutes, with no extra remote hands visit.

---

## 8. Common Myths

**✅ Pros**

- Reality: the result is a normal supported OpenShift cluster, the same as any other install method.
- Reality: the service only orchestrates; your hosts pull images from Red Hat registries directly.
- Reality: for air gapped sites the agent based installer uses the same engine without internet.
- Reality: the REST API exposes every wizard step, so scripted installs are normal.

**❌ Cons**

- Myth: clusters from the Assisted Installer are a lighter, lab only version of OpenShift.
- Myth: all your cluster traffic runs through Red Hat's cloud after the install.
- Myth: if your data centre has no internet you simply cannot use this approach at all.
- Myth: it is only a click through wizard and cannot be automated.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving the ISO first in boot order | Host reboots into discovery and the install stalls | Boot once from ISO, then set disk first |
| Forgetting the *.apps wildcard record | Console and routes do not resolve after install | Create api and *.apps records before booting |
| Picking VIPs that are already in use | IP conflicts and an unreachable API | Reserve both VIPs outside the DHCP range |
| Using slow disks for control plane | etcd latency warnings and an unstable API | Use SSD or NVMe for control plane hosts |
| Clocks out of sync | NTP validation fails and certificates misbehave | Point every host at the same NTP source |
| Committing the offline token to Git | Anyone can create clusters on your account | Keep it in a secret store or env variable |

---

## 10. Interview Questions on This Topic

Interviewers for on premises OpenShift roles like this topic because it shows whether you have actually installed a cluster.

| Question | What a strong answer includes |
|---|---|
| What is the Assisted Installer? | Hosted service, discovery ISO, agent inventory, validations, console and API |
| How is it different from IPI and UPI? | No separate bootstrap host or manual Ignition, but you still provide hosts |
| What do the API and Ingress VIPs do? | Floating IPs for the API and router, held by keepalived on the nodes |
| When would you not use it? | No internet on the hosts, so use the agent based installer |
| A host shows insufficient. What next? | Read the failed validation, fix hardware or network, wait for known |

#### A weak answer and a strong one

> The Assisted Installer is a GUI that installs OpenShift for you.

> It is a Red Hat hosted service for bare metal and on premises installs. You define the cluster, boot every host from a discovery ISO, and an agent reports its hardware. The service runs pre flight checks on CPU, memory, disks, NTP and DNS, and one control plane host acts as bootstrap, so you need no extra machine. Cluster managed networking gives you an API VIP and an Ingress VIP. I used it on six Dell servers, and the checks caught an undersized disk before anything was installed.

---

## 11. Try This Today

You can walk through the whole flow for free with a Red Hat Developer account and an evaluation subscription.

- **Create an account:** sign up at `developers.redhat.com` and log in to `console.redhat.com`.
- **Start a cluster:** choose *Create cluster*, the Datacenter tab, then the Assisted Installer, and pick single node with a test base domain.
- **Boot a VM:** on a machine with at least 8 vCPUs, 16 GB RAM and a 120 GB disk, create a KVM or VirtualBox VM and boot it from the discovery ISO.
- **Read the checks:** watch the host appear, read every validation it passes or fails, and fix one on purpose, for example by adding RAM.

---

## 12. Key Takeaways

- The Assisted Installer is a hosted service that installs OpenShift on your own hosts from one discovery ISO.
- An agent on each host reports inventory, and pre flight checks catch bad disks, RAM, NTP and DNS before install.
- One control plane host plays bootstrap, so no extra machine or hand made Ignition files are needed.
- Cluster managed networking needs an API VIP and an Ingress VIP, plus DNS records for api and *.apps.
- Every step is also available on the REST API, which makes repeatable lab and edge installs easy.
- Next up is **Agent-based installation**, which runs the same engine on your own machine so clusters can be installed with no internet at all.
