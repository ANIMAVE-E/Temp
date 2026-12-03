# ROSA

*OpenShift › OpenShift on Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-rosa

Samar ran the platform team at an insurance tech company in Pune. The claims portal served about 40,000 policyholders, and it lived on a self managed OpenShift cluster on EC2 in the Mumbai region: three control plane machines, three infra nodes and nine workers. Samar and one colleague owned all of it. Every minor upgrade ate a full weekend, and the three control plane machines alone cost about ₹75,000 a month while running nothing the business could see.

Then a Saturday upgrade got stuck at 61% for nine hours because one etcd member had a full disk. The claims portal was slow for most of Sunday, and on Monday the CTO asked a simple question: why are two engineers babysitting the control plane of a product Red Hat sells as a managed service on AWS? Samar did not have a good answer. Two months later the team was on ROSA, and this lesson walks through exactly how that move worked.

![Map of this topic. A black header node labelled ROSA points to six parts. What ROSA is, managed OpenShift on AWS. Classic versus HCP, the control plane location. Roles and STS, short lived credentials. Creating a cluster with rosa create cluster. Day two work, pools, identity providers and upgrades. And interview questions, what they really ask.](../images/openshift-rosa/1796028183895-716890096.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ROSA Actually Is

> 💡 **In one line**
> 
> ROSA, Red Hat OpenShift Service on AWS, is a fully managed OpenShift offering that Red Hat and AWS run together, where Red Hat site reliability engineers operate the cluster, AWS bills you for it, and your applications run on EC2 worker nodes inside your own AWS account.

With self managed OpenShift you install the cluster with `openshift-install`, and from that point every certificate, etcd backup and upgrade is yours. With ROSA you ask for a cluster with the `rosa` CLI or the Red Hat Hybrid Cloud Console, and a team of Red Hat SREs keeps it healthy around the clock. You still get the full OpenShift experience: the web console, `oc`, Routes, Operators, builds and the same API.

ROSA is a native AWS service. You enable it from the AWS console, it shows up on your AWS bill, it can count towards AWS spending commitments, and support cases are handled jointly by Red Hat and AWS. The cluster comes with a 99.95% uptime SLA.

> ROSA does not take OpenShift away from you. It takes the control plane chores away from you.

---

## 2. Two Architectures: Classic and Hosted Control Planes

ROSA comes in two shapes, and interviewers love asking about the difference. **ROSA classic** puts everything in your AWS account: three control plane nodes, two or three infra nodes and your workers. **ROSA with hosted control planes**, usually written ROSA HCP, moves the control plane into an AWS account owned by Red Hat. Your account only holds worker nodes. HCP is now the recommended choice for new clusters, and Red Hat docs increasingly call it simply ROSA, with the older one called the classic architecture.

![Architecture of ROSA with hosted control planes, top to bottom. A grey node, Red Hat SRE, who watch, patch and upgrade. It points to the yellow node Red Hat service account, which runs the hosted control plane and etcd. That connects through AWS PrivateLink, a private path to the workers. Below is your AWS account with worker nodes in your VPC. At the bottom, in black, your applications: pods, routes and EBS volumes.](../images/openshift-rosa/1796028184879-151295816.png)

*With HCP, the control plane runs in Red Hat's account and reaches your workers over PrivateLink.*

|  | ROSA classic | ROSA with HCP |
|---|---|---|
| Control plane location | Your AWS account, 3 EC2 nodes | Red Hat's AWS account |
| Infra nodes you pay for | 2 or 3 | None |
| Time to create | About 30 to 40 minutes | About 10 to 15 minutes |
| Minimum workers | 2 (single AZ) or 3 (multi AZ) | 2 |
| Upgrades | Whole cluster together | Control plane and each machine pool separately |
| AWS credentials model | STS recommended | STS only |

For Samar, HCP meant the three control plane machines and three infra nodes simply disappeared from the AWS bill. Red Hat charges a per cluster hourly fee plus a per vCPU fee on worker nodes, and you still pay normal EC2, EBS and networking costs.

---

## 3. Who Does What

Managed does not mean you do nothing. ROSA follows a shared responsibility model, and knowing the line saves you from waiting on a support ticket that was really your job.

| Area | Red Hat and AWS | You |
|---|---|---|
| Control plane, etcd, API server | Run, back up, patch, scale | Nothing |
| Cluster upgrades | Test and provide versions, run the upgrade | Choose the version and schedule |
| Worker capacity | Provide machine pools and autoscaling | Pick sizes, counts and limits |
| Identity and access | OAuth server and cluster RBAC system | Configure IdPs, users and groups |
| VPC, subnets, security groups | Validate during install | Design and own them |
| Applications and data | Nothing | Deploy, secure, back up |

Compared with the other ways of running containers on AWS, ROSA sits in a clear place.

|  | Self managed OpenShift on EC2 | ROSA | Amazon EKS |
|---|---|---|---|
| Who runs the control plane | You | Red Hat SRE | AWS |
| Who runs add ons like ingress and monitoring | You | Red Hat SRE | Mostly you |
| Developer console, builds, Routes | Yes | Yes | No, bring your own tools |
| Billing | EC2 plus Red Hat subscription | Single AWS bill | AWS bill plus your add ons |
| Best fit | Full control, air gapped needs | OpenShift teams that want less ops | Teams happy with plain Kubernetes |

---

## 4. Account Setup and the STS Roles

Before the first cluster there is a one time setup. First, enable ROSA in the AWS console and link your AWS account to a Red Hat account. Then install the `rosa` CLI on your laptop and log in.

```bash
rosa login --use-auth-code
rosa whoami
rosa verify quota --region ap-south-1
```

*`--use-auth-code` opens a browser to sign in to your Red Hat account. `verify quota` checks EC2 and other service quotas in the region.*

```plaintext
I: Validating AWS quota...
I: AWS quota ok. If cluster installation fails, validate actual AWS resource usage against the ROSA quota documentation
```

ROSA never asks for long lived AWS access keys. It uses **AWS STS**, the Security Token Service, with three kinds of IAM roles. **Account roles** are shared by all clusters in the account: an installer role, a support role for Red Hat SREs and a worker role. An **OIDC configuration** lets AWS trust tokens signed by your cluster. **Operator roles** give each cluster operator, such as the storage or ingress operator, exactly the AWS permissions it needs.

```bash
rosa create account-roles --hosted-cp --mode auto --yes
rosa create oidc-config --mode auto --yes
OIDC_ID="$(rosa list oidc-config -o json | jq -r '.[0].id')"
rosa create operator-roles --hosted-cp --prefix claims \
  --oidc-config-id "$OIDC_ID" \
  --installer-role-arn arn:aws:iam::123456789012:role/ManagedOpenShift-HCP-ROSA-Installer-Role \
  --mode auto --yes
```

*`--mode auto` lets the CLI create the IAM roles directly. `--mode manual` prints the AWS CLI commands instead, which is handy when a security team must review them.*

Here is how an operator gets AWS access without any stored keys. The cluster signs a token for the operator's service account, AWS STS checks that token against the trust policy of the operator role, and hands back credentials that expire within an hour.

![STS flow in three rows. Top row: an operator pod that needs an EBS volume, then a signed token for its service account. Middle row, both in yellow: AWS STS with the AssumeRoleWithWebIdentity call, then the IAM role whose trust policy checks the OIDC provider. Bottom row: temporary keys that expire within an hour, then in black the AWS API call where the volume gets created.](../images/openshift-rosa/1796028185713-765241780.png)

*No access keys live in the cluster. Every AWS call uses short lived credentials.*

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::123456789012:oidc-provider/oidc.op1.openshiftapps.com/2k8q1v0example"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "oidc.op1.openshiftapps.com/2k8q1v0example:sub": [
            "system:serviceaccount:openshift-cluster-csi-drivers:aws-ebs-csi-driver-operator",
            "system:serviceaccount:openshift-cluster-csi-drivers:aws-ebs-csi-driver-controller-sa"
          ]
        }
      }
    }
  ]
}
```

*Trust policy of the EBS CSI operator role. Only these two service accounts, with tokens from this OIDC provider, can assume it.*

---

## 5. Creating the Cluster

An HCP cluster needs an existing VPC. Samar reused the Terraform module the team already had: a VPC with three private subnets and three public subnets across three Availability Zones in ap-south-1. Then one command creates the cluster.

```bash
rosa create cluster --cluster-name claims-prod --sts --mode auto --hosted-cp \
  --region ap-south-1 \
  --operator-roles-prefix claims --oidc-config-id "$OIDC_ID" \
  --subnet-ids "$PRIVATE_SUBNETS,$PUBLIC_SUBNETS" \
  --compute-machine-type m5.xlarge --replicas 3
rosa logs install -c claims-prod --watch
```

*With HCP the worker count must be a multiple of the private subnets, so 3 subnets means 3, 6 or 9 workers.*

Around 12 minutes later the cluster is ready. On a fresh cluster in late 2026 the description looks like this; IDs, version and URLs will differ for you.

```bash
rosa describe cluster -c claims-prod
```

```plaintext
Name:                       claims-prod
ID:                         2k8q1v0abcd5ef6gh7ij8kl9mn0op1qr
Control Plane:              ROSA Service Hosted
OpenShift Version:          4.20.4
Channel Group:              stable
API URL:                    https://api.claims-prod.x8k2.p3.openshiftapps.com:443
Console URL:                https://console-openshift-console.apps.rosa.claims-prod.x8k2.p3.openshiftapps.com
Region:                     ap-south-1
Availability:
 - Control Plane:           MultiAZ
 - Data Plane:              MultiAZ
Nodes:
 - Compute (desired):       3
 - Compute (current):       3
Network:
 - Type:                    OVNKubernetes
 - Service CIDR:            172.30.0.0/16
 - Machine CIDR:            10.0.0.0/16
 - Pod CIDR:                10.128.0.0/14
 - Host Prefix:             /23
State:                      ready
```

To get in quickly, create a temporary admin user. Replace it with a real identity provider as soon as possible.

```bash
rosa create admin -c claims-prod
```

```plaintext
I: Admin account has been added to cluster 'claims-prod'.
I: Please securely store this generated password. If you lose this password you can delete and recreate the cluster admin user.
I: To login, run the following command:

   oc login https://api.claims-prod.x8k2.p3.openshiftapps.com:443 --username cluster-admin --password Xk2Pq-9vLmR-a7TzE-wQ4Nb

I: It may take several minutes for this access to become active.
```

---

## 6. Day Two: Machine Pools, Identity and Upgrades

#### Machine pools

Workers live in **machine pools**, groups of identical EC2 instances. Samar added a separate autoscaling pool for the nightly claims batch job, with a taint so normal pods stay off it.

```bash
rosa create machinepool -c claims-prod --name batch \
  --instance-type m5.2xlarge --enable-autoscaling \
  --min-replicas 1 --max-replicas 4 \
  --labels workload=batch --taints workload=batch:NoSchedule
rosa list machinepools -c claims-prod
```

```plaintext
ID        AUTOSCALING  REPLICAS  INSTANCE TYPE  LABELS          TAINTS                     AVAILABILITY ZONE  SUBNET                    VERSION  AUTOREPAIR
workers-0 No           1/1       m5.xlarge                                                ap-south-1a        subnet-0a1b2c3d4e5f60718  4.20.4   Yes
workers-1 No           1/1       m5.xlarge                                                ap-south-1b        subnet-0b2c3d4e5f6071829  4.20.4   Yes
workers-2 No           1/1       m5.xlarge                                                ap-south-1c        subnet-0c3d4e5f60718293a  4.20.4   Yes
batch     Yes          1-4       m5.2xlarge     workload=batch  workload=batch:NoSchedule  ap-south-1a        subnet-0a1b2c3d4e5f60718  4.20.4   Yes
```

#### Identity providers

```bash
rosa create idp -c claims-prod --type github --name github \
  --client-id "$GH_CLIENT_ID" --client-secret "$GH_CLIENT_SECRET" \
  --organizations claims-platform
```

*Only members of the claims-platform GitHub organisation can log in. Group RBAC then decides what they can do.*

#### Letting pods use AWS safely

Your own apps can use the same STS pattern. Annotate a service account with an IAM role ARN, and the pod receives short lived credentials for that role.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: claims-docs
  namespace: claims
  annotations:
    eks.amazonaws.com/role-arn: arn:aws:iam::123456789012:role/claims-docs-s3-reader
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-docs
  namespace: claims
spec:
  replicas: 2
  selector:
    matchLabels:
      app: claims-docs
  template:
    metadata:
      labels:
        app: claims-docs
    spec:
      serviceAccountName: claims-docs
      containers:
        - name: api
          image: quay.io/example/claims-docs:1.8.2
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 200m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*The annotation name comes from the upstream pod identity webhook that OpenShift reuses in STS mode.*

#### Upgrades

On HCP the control plane and each machine pool upgrade separately, so you can move the control plane first and roll workers later in a quiet window.

```bash
rosa list upgrades -c claims-prod
rosa upgrade cluster -c claims-prod --control-plane --version 4.20.6 --yes
rosa upgrade machinepool -c claims-prod batch --version 4.20.6
```

---

## 7. Samar's Move to ROSA, Step by Step

1. **Enable and link:** turn on ROSA in the AWS console and link the AWS account to the company's Red Hat organisation.
2. **Prepare roles:** create account roles, a managed OIDC config and operator roles with the `claims` prefix.
3. **Create the cluster:** one HCP cluster across three AZs in ap-south-1, three m5.xlarge workers.
4. **Wire up access:** GitHub identity provider, group RBAC, then delete the temporary cluster-admin user.
5. **Move workloads:** apply the same manifests and Helm charts from Git, switch DNS for the claims portal in a 15 minute window.
6. **Retire the old cluster:** keep it read only for two weeks, then delete it and its control plane machines.

> 💡 **What changed**
> 
> The next minor upgrade happened on a Tuesday afternoon. Samar picked the version, the control plane upgraded in about 20 minutes with no impact on the claims portal, and the worker pools rolled one node at a time that evening. Nobody gave up a weekend, and the ₹75,000 a month of control plane machines was gone from the bill.

---

## 8. Common Myths

**✅ Pros**

- Reality: you keep full OpenShift with Routes, Operators, builds and the web console.
- Reality: workers, data and VPC stay in your own AWS account.
- Reality: you still own apps, identity, network design and when upgrades happen.
- Reality: ROSA uses STS with short lived credentials, not stored access keys.

**❌ Cons**

- Myth: ROSA is a cut down OpenShift with missing features.
- Myth: ROSA runs your apps in Red Hat's account, out of your control.
- Myth: managed means the platform team has nothing left to do.
- Myth: you must hand Red Hat an admin access key for your AWS account.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping rosa verify quota | Install fails halfway on an EC2 vCPU limit | Check quota and raise limits before creating |
| Tiny private subnets | Autoscaling stops when IPs run out | Size subnets for the maximum node count |
| Keeping the cluster-admin user forever | Shared password with full power | Add an IdP and delete it after setup |
| Deleting operator roles while the cluster lives | Storage and ingress operators lose AWS access | Delete roles only after the cluster is gone |
| Worker count not a multiple of subnets on HCP | Create command is rejected | Use 3, 6 or 9 workers for 3 subnets |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is ROSA? | Managed OpenShift on AWS, run by Red Hat SRE, billed by AWS, workers in your account |
| Classic versus HCP? | Control plane location, cost, install time, separate upgrades |
| How does ROSA access AWS? | STS, account roles, OIDC config, per operator roles, no long lived keys |
| What do you still own? | Apps, IdP, RBAC, VPC design, upgrade timing, data backups |
| ROSA or EKS? | Team skills, need for OpenShift features, who runs add ons, billing |

#### A weak answer and a strong one

> ROSA is OpenShift on AWS, it is managed so you do not need to do anything.

> ROSA is Red Hat OpenShift Service on AWS, run jointly by Red Hat and AWS. With hosted control planes the control plane sits in Red Hat's account and only workers run in our VPC, which cut our bill and made upgrades a 20 minute control plane step plus rolling machine pools. AWS access goes through STS with per operator IAM roles, and we still own IdP setup, RBAC, networking and our app data.

The second answer names both architectures, explains the security model and shows the candidate knows where the managed part stops.

---

## 11. Try This Today

A real ROSA cluster costs money from the first hour, so practise the parts that are free.

- **Install the CLI:** download `rosa` from the Red Hat console mirror and run `rosa version`.
- **Log in:** create a free Red Hat account, then run `rosa login --use-auth-code` and `rosa whoami`.
- **Explore:** run `rosa list versions --hosted-cp` and `rosa create cluster --help`, and note every flag from this lesson.
- **Practise OpenShift itself:** sign up for the free Developer Sandbox for Red Hat OpenShift and deploy the YAML from section 6 without the annotation.

---

## 12. Key Takeaways

- ROSA is managed OpenShift on AWS, run by Red Hat SRE and billed through AWS.
- HCP puts the control plane in Red Hat's account, so you pay only for workers and upgrades split into control plane and machine pools.
- ROSA uses STS with account roles, an OIDC config and operator roles instead of access keys.
- You still own applications, identity, network design and upgrade timing.
- Machine pools with autoscaling, labels and taints shape where workloads run.
- Next up is **ARO**, which shows how Microsoft and Red Hat run the same idea on Azure.
