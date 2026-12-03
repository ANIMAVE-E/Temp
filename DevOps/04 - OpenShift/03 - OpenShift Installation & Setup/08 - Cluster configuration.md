# Cluster configuration

*OpenShift › OpenShift Installation & Setup*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-configuration

Harsh was the only platform engineer at a logistics company in Hyderabad that runs 1,200 trucks across South India. The team wanted to move 14 Java and Node.js services off a set of ageing VMs and onto OpenShift on AWS in the Mumbai region. Harsh ran `openshift-install create install-config`, answered the prompts, ran `create cluster`, and 48 minutes later had three control plane nodes, three workers and a working console. Everyone celebrated.

Two weeks later the problems came. Pods could not reach the warehouse scanning system, which lived at `10.128.4.20` on the company VPN. The default pod network was `10.128.0.0/14`, so every packet for the warehouse was treated as pod traffic and never left the cluster. The same week, a payments partner sent a security checklist that required FIPS mode. Neither the pod range nor FIPS can be fixed on a running cluster. Harsh spent three days building a new cluster and moving 14 services, all because of five lines in one file that nobody had reviewed.

![Map of this topic. A black header node, Cluster configuration, points to six parts. install-config.yaml, the file that decides a lot. The manifests stage, edit before Ignition. Day 1 or day 2, what can change later. Harsh's rebuild, done properly this time. Networks and FIPS, choices you cannot undo. And interview questions, what they really ask.](../images/openshift-cluster-configuration/1796032787741-397906019.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cluster Configuration Means at Install Time

> 💡 **In one line**
> 
> Install time cluster configuration is the set of choices you write into install-config.yaml and the generated manifests before the cluster exists, such as the domain, platform, machine pools, network ranges and FIPS, many of which cannot be changed once the cluster is running.

OpenShift has two kinds of configuration. **Day 1** configuration is everything the installer needs to build the cluster. **Day 2** configuration is everything you change on a running cluster through objects like `proxy.config.openshift.io` or `oauth.config.openshift.io`. A later module covers day 2 objects in detail.

The important idea is that some day 1 values get baked into certificates, node operating systems, routing tables and etcd data. Changing them later would mean rebuilding everything, so OpenShift simply does not allow it. That is why experienced teams treat install-config.yaml like production code: written carefully, reviewed by the network and security teams, and kept in Git.

> Every value in install-config.yaml is either easy to change later or impossible to change later. Know which is which before you press enter.

---

## 2. install-config.yaml, Section by Section

Here is the file Harsh wrote for the rebuild. It targets AWS in `ap-south-1`, spreads nodes over three availability zones and turns on FIPS.

```yaml
apiVersion: v1
baseDomain: logistics.example.in
metadata:
  name: prod
fips: true
controlPlane:
  name: master
  replicas: 3
  hyperthreading: Enabled
  platform:
    aws:
      type: m6i.2xlarge
      zones:
        - ap-south-1a
        - ap-south-1b
        - ap-south-1c
compute:
  - name: worker
    replicas: 3
    hyperthreading: Enabled
    platform:
      aws:
        type: m6i.2xlarge
        zones:
          - ap-south-1a
          - ap-south-1b
          - ap-south-1c
networking:
  networkType: OVNKubernetes
  machineNetwork:
    - cidr: 10.60.0.0/16
  clusterNetwork:
    - cidr: 10.200.0.0/14
      hostPrefix: 23
  serviceNetwork:
    - 172.30.0.0/16
platform:
  aws:
    region: ap-south-1
pullSecret: '{"auths":{"cloud.openshift.com":{"auth":"b3Blbn...","email":"harsh@example.in"}}}'
sshKey: ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK7q harsh@bastion
```

*The pull secret and SSH key are shortened. Keep the real pull secret out of Git.*

- **baseDomain and metadata.name:** together give `prod.logistics.example.in`. The API becomes `api.prod.logistics.example.in:6443` and apps live under `*.apps.prod.logistics.example.in`.
- **fips:** turns on FIPS validated cryptography on every node. It only works at install time, and the installer must run on a RHEL machine that is itself in FIPS mode.
- **controlPlane:** three masters for etcd quorum, with the instance type and zones. Spreading over three zones means one zone outage does not take down the API.
- **compute:** the first worker pool. The installer turns it into one MachineSet per zone, so three zones with 3 replicas gives one worker in each zone.
- **networking:** the four address ranges and the network plugin. OVNKubernetes is the only supported plugin in current releases.
- **platform:** the cloud or infrastructure type and its settings, here only the region.

You do not need to remember every field. The installer can explain its own schema:

```bash
openshift-install explain installconfig.networking
```

*Works offline. The output below is trimmed; newer versions list more fields.*

```plaintext
KIND:     InstallConfig
VERSION:  v1

RESOURCE: <object>
  Networking is the configuration for the pod network provider in the cluster.

FIELDS:
    clusterNetwork <[]object>
      ClusterNetwork is the list of IP address pools for pods.

    machineNetwork <[]object>
      MachineNetwork is the list of IP address pools for machines.

    networkType <string>
      NetworkType is the type of network to install.

    serviceNetwork <[]string>
      ServiceNetwork is the list of IP address pools for services.
```

---

## 3. The Four Network Ranges You Cannot Get Wrong

This is where Harsh lost three days. Every range must be unique across your cluster, your VPC and every network the pods will ever talk to: offices, VPNs, data centres and partner links.

| Range | Default | What uses it | Can it change later? |
|---|---|---|---|
| machineNetwork | 10.0.0.0/16 | Node IPs, must match the subnets nodes live in | No |
| clusterNetwork | 10.128.0.0/14 | Pod IPs, one slice per node | Can only be expanded |
| hostPrefix | 23 | Size of each node's slice: /23 gives 510 pod IPs | No |
| serviceNetwork | 172.30.0.0/16 | ClusterIP Services | No |
| OVN internal ranges | 100.64.0.0/16 and 100.88.0.0/16 | OVN-Kubernetes join and transit switches | Set them at install to be safe |

Do the maths before you pick sizes. With a `/14` cluster network and `hostPrefix: 23`, you get 2 to the power of (23 minus 14), which is 512 node slices. A `/16` with `/23` gives only 128 nodes.

Harsh asked the network team for every range in use and got this list: `10.0.0.0/16` for the head office, `10.128.0.0/16` for the VPN, and `100.64.0.0/16` on the SD-WAN routers in the warehouses. Two of the three collided with OpenShift defaults.

> **Note**
> 
> Overlapping ranges rarely fail loudly. The install succeeds, the console works, and weeks later one service cannot reach one backend. The packets are routed inside the cluster and silently dropped.

---

## 4. Customising the Install at the Manifests Stage

Some settings do not live in install-config.yaml. For those, you stop the installer halfway, add or edit Kubernetes manifests, and then continue. The flow looks like this:

![Install time customisation in two rows. Row one: install-config.yaml, kept in Git, leads to create manifests, which writes two folders of YAML, which leads to your extra files, the network 03 config, in yellow. Row two: Ignition files for bootstrap, master and worker, then nodes boot with the settings baked in, then the configuration is kept in the cluster in the cluster-config-v1 ConfigMap, shown in black.](../images/openshift-cluster-configuration/1796032788683-128342811.png)

*Anything you drop into the manifests folder is applied while the cluster is being born.*

```bash
cp install-config.yaml prod/
openshift-install create manifests --dir prod
ls prod/manifests prod/openshift
```

*The installer consumes install-config.yaml here and writes Kubernetes manifests in its place.*

```plaintext
INFO Consuming Install Config from target directory
INFO Manifests created in: prod/manifests and prod/openshift
prod/manifests:
cluster-config.yaml
cluster-dns-02-config.yml
cluster-infrastructure-02-config.yml
cluster-ingress-02-config.yml
cluster-network-02-config.yml
cluster-proxy-01-config.yaml
cluster-scheduler-02-config.yml
cvo-overrides.yaml

prod/openshift:
99_openshift-cluster-api_master-machines-0.yaml
99_openshift-cluster-api_worker-machineset-0.yaml
99_openshift-machineconfig_99-master-ssh.yaml
99_openshift-machineconfig_99-worker-ssh.yaml
openshift-install-manifests.yaml
```

The listing is trimmed and varies by platform and version. To move the OVN internal ranges away from the SD-WAN, Harsh created one extra file, `prod/manifests/cluster-network-03-config.yml`:

```yaml
apiVersion: operator.openshift.io/v1
kind: Network
metadata:
  name: cluster
spec:
  defaultNetwork:
    ovnKubernetesConfig:
      ipv4:
        internalJoinSubnet: 100.65.0.0/16
        internalTransitSwitchSubnet: 100.89.0.0/16
```

*This is the Cluster Network Operator config, not the config.openshift.io Network object. Only advanced fields go here.*

Other common edits at this stage are adding MachineConfig files to `openshift/` for chrony time servers or kernel arguments, and setting `mastersSchedulable` in `cluster-scheduler-02-config.yml` for compact three node clusters. When you are done, continue with `openshift-install create cluster --dir prod`, which picks up the edited manifests.

---

## 5. Other Install Time Choices Worth Knowing

| Field | What it does | When teams use it |
|---|---|---|
| publish: Internal | No public API or app endpoints | Private clusters reached over VPN or Direct Connect |
| credentialsMode | Mint, Passthrough or Manual cloud credentials | Manual with short lived tokens when security bans long lived keys |
| proxy | httpProxy, httpsProxy and noProxy for the whole cluster | Corporate networks where all egress goes through a proxy |
| additionalTrustBundle | Extra CA certificates trusted by every node | Internal registries or proxies with a company CA |
| imageDigestSources | Pull release images from a mirror | Disconnected or air gapped installs |
| capabilities | Pick which optional components to install | Small edge clusters that skip the console or samples |

Capabilities have a one way rule: you can enable a capability later, but once enabled it can never be disabled. Proxy and trust bundle settings, on the other hand, are easy to change on day 2.

---

## 6. Day 1 or Day 2: Deciding Where a Setting Belongs

Before every install, walk through each setting with one question: can this change later?

![Decision flow. A black question node asks: network ranges, FIPS, domain or platform? If yes, the yellow answer is day 1 only, review before install. If no, a white node asks: node size or count? If yes, change later through MachineSets and scaling. If no, use day 2 config objects such as proxy, OAuth and image.](../images/openshift-cluster-configuration/1796032789780-539349771.png)

*Spend your review time on the day 1 only settings. Everything else can be fixed on a running cluster.*

| Setting | Fix on a running cluster? |
|---|---|
| baseDomain, cluster name, platform, region | No, reinstall |
| fips | No, reinstall |
| serviceNetwork, machineNetwork, hostPrefix | No, reinstall |
| clusterNetwork | Expand only, never shrink or move |
| Worker count and instance type | Yes, edit or add MachineSets |
| Control plane instance type | Yes on supported clouds, through the ControlPlaneMachineSet |
| SSH key, proxy, trust bundle | Yes, through MachineConfig and config objects |

---

## 7. Harsh's Rebuild, Done Properly

For the second cluster Harsh slowed down for one day before the install and saved weeks later.

1. **Collect ranges:** got every CIDR in use from the network team in writing, including the VPN and SD-WAN.
2. **Write and review:** wrote install-config.yaml in a private Git repo with a placeholder pull secret, and got sign off from network and security.
3. **Pick new ranges:** moved the pod network to `10.200.0.0/14` and the OVN internal ranges to `100.65.0.0/16` and `100.89.0.0/16`.
4. **Prepare the host:** ran the installer from a RHEL 9 bastion in FIPS mode so `fips: true` would be accepted.
5. **Customise:** ran `create manifests`, added the network 03 file, then `create cluster`.
6. **Verify:** checked the ranges and FIPS on the live cluster before moving any service.

A small script ran in the pipeline before every install attempt, so a bad range could never sneak back in:

```bash
#!/usr/bin/env bash
set -euo pipefail

CFG="${1:-install-config.yaml}"
BLOCKED="10.128.0.0/16 100.64.0.0/16"

test -f "$CFG" || { echo "no file: $CFG"; exit 1; }

for key in baseDomain metadata controlPlane compute networking platform pullSecret sshKey; do
  grep -q "^${key}:" "$CFG" || { echo "missing top level key: $key"; exit 1; }
done

grep -q '^fips: true' "$CFG" && echo "fips: on" || echo "fips: off (cannot be turned on later)"

for net in $BLOCKED; do
  prefix="${net%.*.*}"
  if grep -E "cidr: ${prefix//./\\.}\." "$CFG" >/dev/null; then
    echo "overlap risk: a cidr starts with ${prefix}, company network uses ${net}"
    exit 1
  fi
done

mkdir -p backup
cp "$CFG" "backup/install-config.$(date +%Y%m%d%H%M).yaml"
echo "config looks sane, copy saved in backup/"
```

*A simple prefix check, not a full CIDR calculator, but it catches the exact mistake from the first cluster.*

After the install finished in 52 minutes, Harsh confirmed the settings on the live cluster. The outputs below are from an OpenShift 4.x cluster on AWS; node names will differ.

```bash
oc get network.config cluster -o jsonpath='{.status.clusterNetwork}{"\n"}{.status.serviceNetwork}{"\n"}'
oc get configmap cluster-config-v1 -n kube-system -o jsonpath='{.data.install-config}' | grep -E 'fips|cidr'
oc debug node/ip-10-60-1-23.ap-south-1.compute.internal -- chroot /host cat /proc/sys/crypto/fips_enabled
```

```plaintext
[{"cidr":"10.200.0.0/14","hostPrefix":23}]
["172.30.0.0/16"]
fips: true
  - cidr: 10.200.0.0/14
  - cidr: 10.60.0.0/16
Starting pod/ip-10-60-1-23ap-south-1computeinternal-debug-7x2kq ...
To use host binaries, run `chroot /host`
1

Removing debug pod ...
```

The warehouse scanner answered from a test pod on the first try. The payments partner's checklist got a tick next to FIPS.

> 💡 **What changed**
> 
> The installer and the cloud were the same. What changed was treating install-config.yaml as a reviewed design document, and knowing which of its lines are permanent.

---

## 8. Common Myths

**✅ Pros**

- Reality: network ranges, hostPrefix, FIPS and the domain are fixed for the life of the cluster.
- Reality: the installer prompts create a minimal file; production clusters need a reviewed, hand edited one.
- Reality: the manifests stage is a supported way to customise the install before nodes boot.
- Reality: the cluster keeps a copy of the install config in the cluster-config-v1 ConfigMap.

**❌ Cons**

- Myth: you can change anything later with oc edit.
- Myth: the interactive prompts are all you need for production.
- Myth: editing generated manifests is a hack that breaks support.
- Myth: once install-config.yaml is consumed, the settings are lost forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping default pod and service ranges blindly | Pods cannot reach an office or VPN network that overlaps | Get every company CIDR in writing before choosing ranges |
| Forgetting FIPS until an audit asks | The only fix is a new cluster | Ask security about FIPS before day 1 |
| Not keeping a copy of install-config.yaml | The installer deletes it and you cannot repeat the install | Copy it to a private Git repo before running the installer |
| Committing the real pull secret | Anyone with repo access can pull Red Hat images on your account | Use a placeholder and inject the secret at install time |
| Picking hostPrefix 24 to save addresses | Each node gets only 254 pod IPs | Keep 23 unless you have done the maths |
| Editing manifests after create cluster has started | Changes are ignored or half applied | Edit between create manifests and create cluster |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What goes in install-config.yaml? | Domain, name, platform, machine pools, networking, pull secret, SSH key, optional FIPS, proxy, publish |
| Which settings cannot change after install? | Service and machine networks, hostPrefix, FIPS, base domain, platform |
| How do you customise beyond install-config? | create manifests, add files such as cluster-network-03-config.yml or MachineConfigs, then create cluster |
| How do you choose the pod network? | Avoid overlaps with every company range, size it with hostPrefix maths for node count |
| Where can you see the original install config on a cluster? | The cluster-config-v1 ConfigMap in kube-system |

#### A weak answer and a strong one

> I run openshift-install create install-config, answer the questions and then create the cluster.

> I write install-config.yaml by hand and review it with network and security, because the network ranges, hostPrefix, FIPS and domain are permanent. I pick CIDRs that avoid every office and VPN range, keep a copy in Git without the pull secret, and use create manifests for extras like the OVN internal subnets. On our last cluster a default pod range collided with the VPN and cost us a rebuild, so I now run a small check script before every install.

The strong answer separates permanent settings from changeable ones, mentions the manifests stage and tells a short real story with a lesson learned.

---

## 11. Try This Today

You can practise all of this for free without creating a single cloud resource.

- **Download:** the `openshift-install` binary for Linux or macOS from the Red Hat Hybrid Cloud Console with a free Red Hat developer account.
- **Explore:** run `openshift-install explain installconfig` and then drill into `networking`, `compute` and `platform.aws`.
- **Write:** an install-config.yaml for an imaginary company whose VPN uses `10.128.0.0/16`, and pick safe ranges.
- **Generate:** use `platform: none: {}` with a fake pull secret and run `openshift-install create manifests --dir lab` to see the generated files without any cloud. Open `cluster-network-02-config.yml` and find your ranges.

---

## 12. Key Takeaways

- Day 1 configuration lives in install-config.yaml and the generated manifests; day 2 configuration lives in objects on the running cluster.
- Network ranges, hostPrefix, FIPS, base domain and platform are permanent, so review them with network and security first.
- The cluster network can only be expanded, and the service network cannot change at all.
- Use create manifests to add files like cluster-network-03-config.yml before the nodes boot.
- Keep install-config.yaml in Git without the pull secret, because the installer consumes the original.
- Next up is **DNS requirements**, which shows the exact records an OpenShift cluster needs and how missing ones break an install.
