# OpenShift on AWS

*OpenShift › OpenShift on Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-on-aws

Yuvan was a platform engineer at a logistics company in Chennai that tracked about 40,000 trucks a day. Their OpenShift cluster ran in a rented data centre in Ambattur, and the lease ended in 90 days. Management had signed with AWS, so Yuvan had to rebuild the platform in the Mumbai region and move 60 microservices before the deadline. On the whiteboard it looked like one command.

The first run failed after 22 minutes with `AddressLimitExceeded`. The AWS account already had 4 Elastic IPs from an old VPN project, the default limit was 5, and the installer needed one per availability zone for NAT gateways. The second run worked, but the team had sized nine large workers for Diwali peak traffic and left them running all month. The first AWS bill came to ₹7.4 lakh, almost double the estimate. Yuvan had installed OpenShift on AWS without really understanding what it had built.

![Map of this topic. At the top is OpenShift on AWS. Below it, six parts in two rows. First row: what it means, self managed versus ROSA. Before you install, DNS, IAM and quotas. install-config.yaml and the installer run. Second row: what it builds, VPC, NLBs, EC2 and Route 53. Machines and storage, MachineSets and gp3-csi. Interview questions, what they really ask.](../images/openshift-openshift-on-aws/1796028272319-298962513.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift on AWS Really Means

> 💡 **In one line**
> 
> OpenShift on AWS means running Red Hat OpenShift Container Platform on EC2 instances in your own AWS account, where the installer creates the VPC, load balancers, DNS records and machines, and OpenShift then manages those AWS resources through operators.

There are three common ways to get OpenShift on AWS, and interviewers like to check that you can tell them apart.

| Option | Who builds the infrastructure | Who runs the cluster | Good fit |
|---|---|---|---|
| Installer provisioned (IPI) | openshift-install creates everything | Your team | Most self managed clusters |
| User provisioned (UPI) | You, often with CloudFormation templates from Red Hat docs | Your team | Strict networking or approval rules |
| ROSA | Red Hat and AWS tooling | Red Hat SRE team, shared with you | Teams that do not want to run the control plane |

This lesson covers self managed IPI, because it shows exactly which AWS pieces sit under a cluster. ROSA gets its own lesson soon, and the same concepts apply there.

The key idea is that OpenShift is **cloud aware** on AWS. The Machine API creates EC2 instances, the Ingress Operator asks AWS for load balancers, the AWS EBS CSI driver creates volumes, and the image registry stores images in S3. You manage YAML; operators make the AWS calls.

---

## 2. Before You Install: Accounts, DNS and Quotas

Most failed installs on AWS fail before OpenShift even starts. Check these first.

- **An IAM identity:** an IAM user or role with the permissions listed in the OpenShift docs.
- **A public Route 53 hosted zone:** for your base domain, for example `example.com`. The installer adds `api.prod.example.com` and `*.apps.prod.example.com` records to it.
- **Service quotas:** vCPUs for On Demand standard instances, Elastic IPs, VPCs, NAT gateways and load balancers in your region.
- **A pull secret:** downloaded from console.redhat.com, which lets the cluster pull Red Hat images.
- **An SSH key:** so you can reach nodes when debugging.

Yuvan now runs a small read only check before every install. It changes nothing in the account.

```bash
#!/usr/bin/env bash
set -euo pipefail
REGION=ap-south-1
aws sts get-caller-identity --query Arn --output text
aws route53 list-hosted-zones-by-name --dns-name example.com --query 'HostedZones[0].[Name,Config.PrivateZone]' --output text
aws service-quotas get-service-quota --region "$REGION" --service-code ec2 --quota-code L-1216C47A --query 'Quota.Value' --output text
aws service-quotas get-service-quota --region "$REGION" --service-code ec2 --quota-code L-0263D0A3 --query 'Quota.Value' --output text
aws ec2 describe-addresses --region "$REGION" --query 'length(Addresses)' --output text
```

*Who am I, is the public zone there, how many standard vCPUs and Elastic IPs am I allowed, and how many Elastic IPs are already used.*

```plaintext
arn:aws:iam::123456789012:user/ocp-installer
example.com.	False
256.0
5.0
4
```

This is the output from Yuvan's account before the first install; your values will differ. The last two lines tell the story: a limit of 5 Elastic IPs with 4 in use, while three zones need three NAT gateways with an Elastic IP each. Yuvan raised the limit through Service Quotas and the error never came back.

---

## 3. Writing install-config.yaml and Running the Installer

`openshift-install create install-config --dir prod` asks a few questions and writes a starting file. Real teams edit it by hand and keep it in Git. This is Yuvan's production file.

```yaml
apiVersion: v1
baseDomain: example.com
metadata:
  name: prod
credentialsMode: Mint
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
compute:
  - name: worker
    replicas: 3
    platform:
      aws:
        type: m6i.2xlarge
        rootVolume:
          type: gp3
          size: 120
        zones:
          - ap-south-1a
          - ap-south-1b
          - ap-south-1c
networking:
  networkType: OVNKubernetes
  machineNetwork:
    - cidr: 10.0.0.0/16
  clusterNetwork:
    - cidr: 10.128.0.0/14
      hostPrefix: 23
  serviceNetwork:
    - 172.30.0.0/16
platform:
  aws:
    region: ap-south-1
    lbType: NLB
    userTags:
      team: platform
      costcentre: logistics-prod
publish: External
pullSecret: '{"auths":{"cloud.openshift.com":{"auth":"REDACTED"}}}'
sshKey: ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExample yuvan@laptop
```

*install-config.yaml for a three zone cluster in the Mumbai region.*

- **baseDomain and metadata.name:** together give the cluster its DNS names: `api.prod.example.com` for the API and `*.apps.prod.example.com` for routes.
- **credentialsMode:** `Mint` lets the Cloud Credential Operator create a separate IAM user for each component. `Manual` with AWS STS gives components short lived tokens instead, which security teams usually prefer.
- **controlPlane and compute:** instance types, disk and zones. Spreading across `ap-south-1a`, `1b` and `1c` means one zone failing does not take etcd down.
- **networking:** the VPC, pod and service ranges. They must not overlap with your VPN or peered VPCs.
- **lbType and userTags:** an NLB instead of a Classic Load Balancer for ingress, and tags on every resource so Cost Explorer can split the bill.
- **publish:** `External` for public endpoints, `Internal` for a private cluster.

Then run the installer. It *consumes* install-config.yaml, which means the file disappears from the directory, so always copy it in from Git.

```bash
mkdir -p prod
cp install-config.yaml prod/
openshift-install create cluster --dir prod --log-level info
```

![Install flow in two rows. First row: openshift-install reads the config, then builds the AWS network: VPC, NAT gateways and NLBs, then starts a bootstrap node that serves Ignition, shown in yellow. Second row: the control plane, with etcd and the API up, in yellow. Then the bootstrap node is deleted and workers join. Finally, install complete, with a kubeconfig and the console, shown in black.](../images/openshift-openshift-on-aws/1796028274247-165089973.png)

*The bootstrap node is temporary. It only helps the control plane form, then the installer removes it.*

```plaintext
INFO Credentials loaded from the "default" profile in file "/home/yuvan/.aws/credentials"
INFO Consuming Install Config from target directory
INFO Creating infrastructure resources...
INFO Waiting up to 20m0s (until 11:42AM IST) for the Kubernetes API at https://api.prod.example.com:6443...
INFO API v1.33.5 up
INFO Waiting up to 45m0s (until 12:15PM IST) for bootstrapping to complete...
INFO Destroying the bootstrap resources...
INFO Waiting up to 40m0s (until 12:25PM IST) for the cluster at https://api.prod.example.com:6443 to initialize...
INFO Waiting up to 30m0s (until 12:27PM IST) to ensure each cluster operator has finished progressing...
INFO All cluster operators have completed progressing
INFO Install complete!
INFO To access the cluster as the system:admin user when using 'oc', run
INFO     export KUBECONFIG=/home/yuvan/prod/auth/kubeconfig
INFO Access the OpenShift web-console here: https://console-openshift-console.apps.prod.example.com
INFO Login to the console with user: "kubeadmin", and password: "Xk3pQ-7hRtz-mN2wB-aYc9L"
INFO Time elapsed: 38m14s
```

This is a trimmed log from an OpenShift 4.20 install; timings and versions will differ for you. Keep the whole `prod` directory safe. It holds the kubeconfig, the kubeadmin password and `metadata.json`, which `openshift-install destroy cluster --dir prod` needs later to find and delete every resource.

---

## 4. What the Installer Builds on AWS

![Architecture from top to bottom. Route 53 holds the api and *.apps records and points to two load balancers: the API load balancer, an NLB on port 6443, and the ingress load balancer on ports 80 and 443. The API load balancer feeds 3 control plane nodes, one per zone with etcd inside, in yellow. The ingress load balancer feeds worker nodes, one MachineSet per zone, in yellow. Both use AWS services at the bottom, in black: EBS volumes, the S3 registry bucket and IAM.](../images/openshift-openshift-on-aws/1796028273244-453830933.png)

*API traffic goes to the control plane. App traffic goes to the router pods on the workers.*

| AWS resource | What OpenShift uses it for |
|---|---|
| VPC with public and private subnets in each zone | Nodes live in private subnets; load balancers and NAT gateways in public ones |
| NAT gateways with Elastic IPs | Outbound internet for nodes to pull images and updates |
| Network Load Balancers for the API | External and internal access to port 6443, plus 22623 for the Machine Config Server |
| Load balancer for ingress | Created by the Ingress Operator for the router pods on ports 80 and 443 |
| Route 53 public and private zones | api, api-int and *.apps records |
| EC2 instances and EBS root volumes | Control plane and worker nodes |
| S3 bucket | Storage for the internal image registry |
| IAM users or roles | Credentials for the operators that call AWS APIs |

The infrastructure name, here `prod-7xk2p`, prefixes every AWS resource the cluster owns, which is how you find them in the console.

```bash
oc get infrastructure cluster -o jsonpath='{.status.platformStatus.type}{"\n"}{.status.infrastructureName}{"\n"}'
oc get machines -n openshift-machine-api
```

```plaintext
AWS
prod-7xk2p
NAME                                  PHASE     TYPE          REGION       ZONE          AGE
prod-7xk2p-master-0                   Running   m6i.xlarge    ap-south-1   ap-south-1a   41m
prod-7xk2p-master-1                   Running   m6i.xlarge    ap-south-1   ap-south-1b   41m
prod-7xk2p-master-2                   Running   m6i.xlarge    ap-south-1   ap-south-1c   41m
prod-7xk2p-worker-ap-south-1a-9xq4d   Running   m6i.2xlarge   ap-south-1   ap-south-1a   33m
prod-7xk2p-worker-ap-south-1b-k2l8v   Running   m6i.2xlarge   ap-south-1   ap-south-1b   33m
prod-7xk2p-worker-ap-south-1c-p7r3n   Running   m6i.2xlarge   ap-south-1   ap-south-1c   33m
```

---

## 5. Machines and Autoscaling: Paying for What You Use

Every worker belongs to a **MachineSet**, one per zone. A MachineSet is like a Deployment for EC2 instances: set the replica count and the Machine API launches or terminates instances to match. You never create worker EC2 instances by hand.

```bash
oc get machinesets -n openshift-machine-api
oc scale machineset prod-7xk2p-worker-ap-south-1a --replicas=2 -n openshift-machine-api
```

```plaintext
NAME                            DESIRED   CURRENT   READY   AVAILABLE   AGE
prod-7xk2p-worker-ap-south-1a   1         1         1       1           3d
prod-7xk2p-worker-ap-south-1b   1         1         1       1           3d
prod-7xk2p-worker-ap-south-1c   1         1         1       1           3d
machineset.machine.openshift.io/prod-7xk2p-worker-ap-south-1a scaled
```

Manual scaling is how Yuvan kept nine big workers all month. The fix: one `ClusterAutoscaler` for the cluster and one `MachineAutoscaler` per MachineSet.

```yaml
apiVersion: autoscaling.openshift.io/v1
kind: ClusterAutoscaler
metadata:
  name: default
spec:
  resourceLimits:
    maxNodesTotal: 15
  scaleDown:
    enabled: true
    delayAfterAdd: 10m
    unneededTime: 5m
---
apiVersion: autoscaling.openshift.io/v1beta1
kind: MachineAutoscaler
metadata:
  name: worker-ap-south-1a
  namespace: openshift-machine-api
spec:
  minReplicas: 1
  maxReplicas: 4
  scaleTargetRef:
    apiVersion: machine.openshift.io/v1beta1
    kind: MachineSet
    name: prod-7xk2p-worker-ap-south-1a
```

*Repeat the MachineAutoscaler for the 1b and 1c MachineSets.*

When pods sit in Pending because no node has room, the autoscaler raises the MachineSet replicas and a new EC2 instance joins in a few minutes. When nodes stay underused for `unneededTime`, it drains and removes them. `maxNodesTotal` counts every node, control plane included, so it also works as a spending cap.

---

## 6. Storage and the Registry on AWS

OpenShift on AWS ships with the AWS EBS CSI driver and a default storage class, so a PersistentVolumeClaim just works.

```bash
oc get storageclass
```

```plaintext
NAME                PROVISIONER       RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp2-csi             ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   3d
gp3-csi (default)   ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   3d
```

For databases Yuvan added a faster, encrypted class. gp3 lets you set IOPS and throughput separately from size.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3-fast
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
  iops: "6000"
  throughput: "250"
  encrypted: "true"
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
reclaimPolicy: Delete
```

The catch: an EBS volume lives in **one availability zone**. On day three, during a cost test, a teammate scaled the 1a MachineSet to zero. The PostgreSQL pod whose volume was in 1a could not move anywhere.

```plaintext
0/5 nodes are available: 2 node(s) had volume node affinity conflict, 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }. preemption: 0/5 nodes are available: 5 Preemption is not helpful for scheduling.
```

That is the event from `oc describe pod`. The remaining workers were in 1b and 1c, and control plane nodes do not take app pods. The rules that came out of it: keep at least one worker per zone, replicate databases across zones, and use Amazon EFS through the AWS EFS CSI Driver Operator when pods in many zones share files.

> **Note**
> 
> The internal image registry on AWS stores its data in an S3 bucket that the installer creates. Check it with `oc get configs.imageregistry.operator.openshift.io cluster -o jsonpath='{.spec.storage.s3.bucket}'` before you write a bucket lifecycle rule.

---

## 7. Yuvan's Migration, Done Properly

Here is Yuvan's plan after the first month. The staging cluster went up in one attempt.

1. **Check the account:** run the quota and DNS script, raise limits a week ahead.
2. **Write install-config.yaml in Git:** three zones, safe CIDRs, cost tags.
3. **Pick the credentials mode:** Manual with AWS STS for production.
4. **Install and store the directory:** `auth/` and `metadata.json` go into a vault.
5. **Add autoscaling on day one:** min 1 and max 4 workers per zone.
6. **Set up storage per workload:** gp3-csi, gp3-fast for databases, EFS for shared files.
7. **Replace kubeadmin:** add an identity provider, then remove the kubeadmin secret.

> 💡 **What changed**
> 
> Same installer, same AWS account. Yuvan now treated the cluster as AWS infrastructure too: quotas, zones, tags and autoscaling were planned before the install, not discovered from errors and the bill. The next month's bill dropped to ₹4.6 lakh with the same traffic.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift on AWS uses real AWS services under the hood, so VPC, IAM and quota knowledge is part of the job.
- Reality: with MachineSets and the autoscaler, worker count follows load like any cloud native system.
- Reality: ROSA is one option; self managed IPI and UPI clusters are common in banks and large enterprises.
- Reality: EBS volumes are zonal, so storage planning must follow your zones.

**❌ Cons**

- Myth: the installer hides AWS completely, so you never need to learn it.
- Myth: OpenShift on AWS is just a data centre cluster on rented servers with fixed size.
- Myth: the only way to run OpenShift on AWS is the managed ROSA service.
- Myth: a persistent volume can follow its pod to any node in the region.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping the quota check | Install fails midway with AddressLimitExceeded or vCPU limits | Check Elastic IP and vCPU quotas before every install |
| Deleting the install directory | destroy cluster cannot find resources; orphans keep billing | Store metadata.json and auth/ in a secure vault |
| Creating workers by hand in EC2 | Nodes are not managed and never replaced | Scale MachineSets or use MachineAutoscaler |
| Scaling a zone to zero | Pods with EBS volumes in that zone stay Pending | Keep min 1 worker per zone |
| Using kubeadmin forever | Shared password, no audit of who did what | Add an identity provider, then remove kubeadmin |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| IPI vs UPI vs ROSA? | Who builds infrastructure and who runs the cluster in each |
| What does the installer create on AWS? | VPC, subnets, NAT, NLBs, Route 53 records, EC2, S3 registry bucket, IAM |
| How do worker nodes scale? | MachineSets per zone, MachineAutoscaler, ClusterAutoscaler with limits |
| Why is a pod stuck Pending with volume node affinity conflict? | EBS is zonal; no schedulable worker in the volume's zone |
| How do you avoid long lived AWS keys in the cluster? | Manual credentials mode with AWS STS and short term tokens |

#### A weak answer and a strong one

> OpenShift on AWS is when you run OpenShift on EC2 machines. You run the installer and it creates the cluster for you.

> With IPI, openshift-install builds a VPC across three zones, NAT gateways, NLBs for the API and ingress, Route 53 records and EC2 nodes, and the registry uses S3. Workers come from one MachineSet per zone, so I scale with MachineAutoscaler. On our Mumbai cluster an install failed on the Elastic IP quota, so now we check quotas first, and we keep a worker in every zone because EBS volumes are zonal.

The strong answer names real AWS pieces and ends with a lesson from a real install.

---

## 11. Try This Today

A full cluster costs real money, but the planning is free and takes about 30 minutes.

- **Get the tools:** create a free Red Hat account, download `openshift-install` and `oc` for your OS from console.redhat.com, and run `openshift-install version`.
- **Read the schema:** run `openshift-install explain installconfig.platform.aws` and find the fields for zones, lbType and userTags.
- **Write the file:** write an install-config.yaml for three zones in ap-south-1 and lint it with yamllint.
- **Check quotas:** on an AWS free tier account, open Service Quotas and note the Elastic IP and On Demand standard vCPU limits for Mumbai.
- **Practise oc:** use the free Red Hat Developer Sandbox to try `oc get storageclass` and create a PVC.

---

## 12. Key Takeaways

- OpenShift on AWS can be self managed (IPI or UPI) or managed (ROSA); IPI lets the installer build all the AWS infrastructure.
- Check Route 53, IAM and quotas, especially Elastic IPs and vCPUs, before every install.
- install-config.yaml decides zones, instance types, CIDRs, credentials mode and tags; keep it in Git because the installer consumes it.
- Workers come from MachineSets per zone; MachineAutoscaler and ClusterAutoscaler make the bill follow the load.
- EBS volumes are zonal; keep a worker in every zone and use EFS for shared files.
- Next up is **OpenShift on Azure**, which shows how the same installer builds a cluster on Azure with resource groups, Azure DNS and Azure Disk storage.
