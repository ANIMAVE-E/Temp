# Installer-provisioned infrastructure

*OpenShift › OpenShift Installation & Setup*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-installer-provisioned-infrastructure

Advik was an SRE at an edtech company in Hyderabad. Twice a year, before the big entrance exam mock tests, the team load tested its OpenShift platform with traffic from 2 lakh simulated students. For that they kept a full test cluster on AWS running all year. It sat idle for about 11 months and cost roughly ₹1.5 lakh a month in compute, NAT gateways and load balancers.

Finance asked a fair question: why pay all year for something used for a few weeks? Advik's answer was to build the cluster only when needed and delete it afterwards, with no hand built pieces anywhere. The first attempt failed after 9 minutes with a vCPU limit error, and Advik realised it was time to understand exactly what the installer does in an AWS account. That is what installer-provisioned infrastructure is about.

![Map of this topic. At the top is Installer-provisioned infrastructure. Below it are six parts: what IPI builds, network, DNS and machines. Platforms and credentials, mint, passthrough and manual. Customising the install, config and manifests. Machine API, scaling after day one. When IPI fails, logs, gather and destroy. And interview questions, what they really ask.](../images/openshift-installer-provisioned-infrastructure/1796033270086-370326342.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Installer-Provisioned Infrastructure Is

> 💡 **In one line**
> 
> Installer-provisioned infrastructure (IPI) is the OpenShift install method where openshift-install uses the platform's API to create every piece of infrastructure the cluster needs, from networks and DNS to load balancers and machines, and then keeps managing machines through the Machine API.

In the last topic you saw the general install flow. With IPI you write install-config.yaml, give the installer cloud credentials, and run one command. Everything else is the installer's job. The same installer can also tear it all down, because every resource it creates is tagged with the cluster's **infrastructure ID**, the cluster name plus five random characters, such as `exam-7xk2p`.

IPI is opinionated on purpose. You get a layout that Red Hat tests on every release, which is why it is the fastest and most repeatable way to get a supported cluster.

---

## 2. What IPI Builds in Your Cloud Account

On AWS, a default IPI install in a region with three availability zones creates roughly this. The names all start with the infrastructure ID.

| Resource | What the installer creates | Why the cluster needs it |
|---|---|---|
| VPC and subnets | One VPC, a public and a private subnet in each zone | Nodes live in private subnets, load balancers in public ones |
| Internet and NAT gateways | One internet gateway and a NAT gateway per zone | Private nodes can pull images without public IPs |
| API load balancers | An external and an internal Network Load Balancer | api on 6443 and api-int on 6443 and 22623 |
| Route 53 | A private hosted zone plus records in your public zone | api, api-int and *.apps resolve correctly |
| IAM | Roles and instance profiles for control plane and workers | Nodes can call AWS APIs they need |
| EC2 and EBS | Bootstrap, 3 control plane and the worker instances | The machines that run the cluster |
| S3 | A temporary bucket for the bootstrap Ignition file | Too large for EC2 user data; removed with the bootstrap |

The load balancer for `*.apps` is not made by the installer. The ingress operator creates it later, when the default router Service of type LoadBalancer appears. That detail matters when you clean up by hand, which you should almost never need to do.

![What IPI builds, in three rows. Top row: openshift-install, in black, with the config plus credentials, calls the cloud APIs, AWS in ap-south-1. Second row: the network, a VPC with 6 subnets and NAT gateways, then load balancers and DNS, the API Network Load Balancers and Route 53, highlighted in yellow. Third row: EC2 machines, the bootstrap and 3 control plane nodes, then MachineSets for workers in each zone, highlighted in yellow.](../images/openshift-installer-provisioned-infrastructure/1796033278386-211849113.png)

*The installer works top down: network first, then the way in, then the machines.*

---

## 3. Platforms and Cloud Credentials

IPI works where OpenShift has an API to drive. That includes AWS, Microsoft Azure, Google Cloud, IBM Cloud, Nutanix, Red Hat OpenStack Platform, VMware vSphere and bare metal through each server's BMC. The exact list and versions are in the docs for your release, so check them before you plan.

Inside the cluster, operators like the image registry, ingress and Machine API also need cloud access. The **Cloud Credential Operator** (CCO) decides how they get it.

| CCO mode | How it works | When to use it |
|---|---|---|
| Mint | You give an admin level credential; CCO creates a small credential per component | Default on AWS, quick labs and test clusters |
| Passthrough | Every component shares the credential you provide | When you cannot give create user rights |
| Manual | You create the credentials; with AWS STS they are short lived tokens | Production and security reviewed accounts |

For manual mode with short lived credentials on AWS, you set `credentialsMode: Manual` in install-config.yaml, extract the CredentialsRequest objects from the release image with `oc adm release extract`, and let the `ccoctl` tool create the IAM roles and an OIDC provider.

```bash
ccoctl aws create-all --name=exam --region=ap-south-1 --credentials-requests-dir=./credrequests --output-dir=./ccoctl-output
```

*Creates the IAM roles, the OIDC provider and the secrets manifests for the installer to use.*

---

## 4. Customising an IPI Install

IPI does not mean no choices. Most changes go into install-config.yaml. Here is Advik's file for the load test cluster.

```yaml
apiVersion: v1
baseDomain: example.com
metadata:
  name: exam
controlPlane:
  name: master
  replicas: 3
  platform:
    aws:
      type: m6i.xlarge
      zones:
      - ap-south-1a
      - ap-south-1b
      - ap-south-1c
      rootVolume:
        size: 120
        type: gp3
compute:
- name: worker
  replicas: 3
  platform:
    aws:
      type: m6i.2xlarge
      zones:
      - ap-south-1a
      - ap-south-1b
      - ap-south-1c
      rootVolume:
        size: 150
        type: gp3
networking:
  networkType: OVNKubernetes
platform:
  aws:
    region: ap-south-1
    userTags:
      team: exam-platform
      costcentre: loadtest
pullSecret: '{"auths":{"cloud.openshift.com":{"auth":"b3Blbn..."}}}'
sshKey: ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK3v advik@laptop
```

*Zones, instance types, gp3 root disks and cost tags, all without leaving IPI.*

- **zones:** spreads machines across the three Mumbai zones, one MachineSet per zone for workers.
- **rootVolume:** disk size and type per pool. gp3 is cheaper than gp2 for the same size.
- **userTags:** added to every AWS resource the installer creates, so finance can see the cost per cluster.

For deeper changes, stop one step earlier and edit the generated manifests before the cluster exists.

```bash
openshift-install create manifests --dir exam
ls exam/manifests exam/openshift | head
openshift-install create cluster --dir exam
```

*Add or edit files such as MachineConfigs in the manifests folders, then continue the same install.*

---

## 5. Day Two: the Machine API

The biggest long term gift of IPI is that workers are cattle. The installer leaves behind MachineSets in the `openshift-machine-api` namespace, one per zone. A MachineSet works like a ReplicaSet, but for cloud machines.

```bash
oc get machinesets -n openshift-machine-api
oc scale machineset exam-7xk2p-worker-ap-south-1a -n openshift-machine-api --replicas=2
```

```plaintext
NAME                            DESIRED   CURRENT   READY   AVAILABLE   AGE
exam-7xk2p-worker-ap-south-1a   1         1         1       1           52m
exam-7xk2p-worker-ap-south-1b   1         1         1       1           52m
exam-7xk2p-worker-ap-south-1c   1         1         1       1           52m
machineset.machine.openshift.io/exam-7xk2p-worker-ap-south-1a scaled
```

![Scaling flow in three rows. Top row: you scale a MachineSet from 1 to 2 replicas, in black, and the controller creates a Machine object. Second row: a cloud API call creates a new EC2 instance, highlighted in yellow, then RHCOS boots and fetches Ignition from the machine config server on port 22623. Third row: the node's certificate signing requests are approved and the kubelet joins, then the node is Ready and pods can schedule, in black.](../images/openshift-installer-provisioned-infrastructure/1796033282321-545538292.png)

*No tickets and no hand built VMs. A replica count becomes a Ready node in a few minutes.*

A **MachineHealthCheck** closes the loop. If a worker stays NotReady for too long, the Machine API deletes it and the MachineSet creates a fresh one.

```yaml
apiVersion: machine.openshift.io/v1beta1
kind: MachineHealthCheck
metadata:
  name: workers-ap-south-1
  namespace: openshift-machine-api
spec:
  selector:
    matchLabels:
      machine.openshift.io/cluster-api-machine-role: worker
  unhealthyConditions:
  - type: Ready
    status: "False"
    timeout: 300s
  - type: Ready
    status: Unknown
    timeout: 300s
  maxUnhealthy: 40%
  nodeStartupTimeout: 20m
```

*Replaces a worker that is not Ready for 5 minutes, but stops if more than 40% look unhealthy, which usually means a wider outage.*

---

## 6. When an IPI Install Fails

Advik's first run stopped early. The answer was in the log in the install folder.

```bash
grep -i error exam/.openshift_install.log | tail -3
```

```plaintext
level=error msg=failed to fetch Cluster: failed to generate asset "Cluster": failed to create cluster: ...
level=error msg=... api error VcpuLimitExceeded: You have requested more vCPU capacity than your current vCPU limit of 16 allows for the instance bucket that the specified instance type belongs to.
```

The new AWS account had a 16 vCPU limit for standard instances. This cluster needed 40: 4 for bootstrap, 12 for control plane and 24 for three m6i.2xlarge workers. Advik raised the quota in Service Quotas and tried again.

- **Read the log first:** `.openshift_install.log` has every API error.
- **Bootstrap stuck:** `openshift-install gather bootstrap --dir exam` collects logs from the bootstrap and control plane nodes into one archive.
- **Only the waiting timed out:** `openshift-install wait-for install-complete --dir exam` resumes waiting without recreating anything.
- **Start over cleanly:** `openshift-install destroy cluster --dir exam` deletes everything tagged with the infrastructure ID.

> **Note**
> 
> Never delete IPI resources by hand in the AWS console. You will miss something, and a half deleted cluster keeps billing. Let the destroy command use metadata.json and the tags.

---

## 7. Advik's Cluster on Demand

1. **Once:** quotas raised, a Route 53 zone, and install-config.yaml stored in Git without the pull secret.
2. **Before each test:** run the script below with `up`. The cluster is ready in about 45 minutes.
3. **During the test:** scale worker MachineSets from 1 to 4 per zone for peak load.
4. **After the test:** save reports, then run the script with `down`.
5. **Check the bill:** filter AWS Cost Explorer by the `costcentre: loadtest` tag.

```bash
#!/usr/bin/env bash
set -euo pipefail

ACTION=${1:?usage: cycle.sh up|down}
DIR=exam

case "$ACTION" in
  up)
    mkdir -p "$DIR"
    cp configs/exam-install-config.yaml "$DIR/install-config.yaml"
    openshift-install create cluster --dir "$DIR" --log-level=info
    ;;
  down)
    openshift-install destroy cluster --dir "$DIR" --log-level=info
    ;;
  *)
    echo "usage: cycle.sh up|down"
    exit 1
    ;;
esac
```

*cycle.sh: copies the saved config (the installer consumes it) and creates or destroys the cluster.*

> 💡 **What changed**
> 
> The cluster stopped being a pet that cost money all year. It became a file in Git and a 45 minute command. The test cluster now runs about 3 weeks a year, and the AWS bill for it dropped from roughly ₹18 lakh a year to under ₹1.5 lakh.

---

## 8. Common Myths

**✅ Pros**

- Reality: install-config.yaml and manifests allow many changes inside IPI.
- Reality: IPI clusters keep using the Machine API long after install day.
- Reality: manual mode with short lived credentials works with IPI on AWS.
- Reality: destroy cluster finds everything through tags and metadata.json.

**❌ Cons**

- Myth: IPI gives you no control over the infrastructure.
- Myth: the installer's job ends when the install finishes.
- Myth: IPI always needs a permanent admin access key in the cluster.
- Myth: you must clean up an IPI cluster by hand in the cloud console.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping quota checks | Install fails with vCPU or EIP limit errors | Count vCPUs per pool and raise quotas first |
| Deleting resources by hand | Orphaned NAT gateways and load balancers keep billing | Use openshift-install destroy cluster |
| Losing metadata.json | Destroy cannot find the cluster | Back up the install folder with the cluster |
| Mint mode in production | A powerful credential lives in the cluster | Use manual mode with short lived tokens |
| Editing Machines instead of MachineSets | Changes vanish when machines are replaced | Change the MachineSet, then roll machines |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| IPI or UPI, how do you choose? | IPI for supported platforms and speed; UPI when you must build network, DNS or load balancers yourself |
| What does IPI create on AWS? | VPC, subnets, NAT, API NLBs, Route 53, IAM, EC2, a temporary S3 bucket |
| How do cluster components get cloud credentials? | Cloud Credential Operator in mint, passthrough or manual mode, STS with ccoctl |
| How do you add workers after install? | Scale a MachineSet; the Machine API creates the instance and the node joins |
| An install failed halfway. What now? | Read .openshift_install.log, gather bootstrap if needed, fix, destroy and rerun |

#### A weak answer and a strong one

> IPI is when the installer creates the cluster automatically on the cloud.

> With IPI the installer drives the cloud API to build the VPC, subnets, NAT, API load balancers, Route 53 records and EC2 machines, all tagged with the infrastructure ID so destroy can remove them. After install the Machine API keeps managing workers through MachineSets per zone. We run our load test cluster on demand this way, in manual credentials mode with STS, and it cut that cluster's yearly bill by over 90%.

---

## 11. Try This Today

You can see what IPI asks for without spending money on a cloud cluster.

- **Explore the fields:** download `openshift-install` from the public mirror and run `openshift-install explain installconfig.platform.aws` and `openshift-install explain installconfig.controlPlane.platform.aws.rootVolume`.
- **Do the maths:** for the config above, add up vCPUs and EBS gigabytes per pool and compare with your AWS account's default quotas in Service Quotas.
- **Write a MachineHealthCheck:** save the YAML above and check it with `kubeconform -strict -ignore-missing-schemas`.
- **Compare with a non IPI cluster:** in OpenShift Local, run `oc get machinesets -A` and notice it has none, because a single VM is not installer provisioned.

---

## 12. Key Takeaways

- IPI lets openshift-install build all the infrastructure through the platform API.
- On AWS that means a VPC, subnets, NAT gateways, API load balancers, Route 53 records, IAM and EC2, all tagged with the infrastructure ID.
- The Cloud Credential Operator gives components cloud access in mint, passthrough or manual mode.
- After install, MachineSets and MachineHealthChecks keep workers easy to scale and replace.
- Read the install log, raise quotas first, and always clean up with destroy cluster.
- Next up is **User-provisioned infrastructure**, which shows how to install when you must build the network, DNS, load balancers and machines yourself.
