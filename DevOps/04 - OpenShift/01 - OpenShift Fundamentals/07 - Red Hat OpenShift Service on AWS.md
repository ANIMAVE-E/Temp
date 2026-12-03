# Red Hat OpenShift Service on AWS

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-red-hat-openshift-service-on-aws

Kartik was one of two platform engineers at an online pharmacy in Bengaluru that handles about 25,000 orders a day. The company ran a self managed OpenShift cluster on 9 EC2 instances in the Mumbai region: 3 control plane nodes, 3 infra nodes and 3 workers. Every quarter, an OpenShift upgrade ate two full weekends. The Red Hat subscription arrived as a separate dollar invoice, while finance had a large committed spend agreement with AWS that this cost did not count towards.

Then one Tuesday at 3 AM, etcd on one control plane node ran short of disk IOPS, the API server became slow, and deployments failed for 50 minutes. Kartik fixed it alone, half asleep, by resizing an EBS volume. In the review the CTO asked a fair question: "We sell medicines. Why are two of our best engineers babysitting etcd?" Kartik spent the next month evaluating Red Hat OpenShift Service on AWS, and this lesson follows that evaluation.

![Map of this topic. A black header node reads Red Hat OpenShift Service on AWS and points to six parts. What ROSA is, managed OpenShift. HCP and classic, where control runs. Who does what, Red Hat and you. STS and IAM, short lived keys. The rosa CLI, Kartik's migration. Interview questions, what they ask.](../images/openshift-red-hat-openshift-service-on-aws/1796033696899-795314993.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ROSA Actually Is

> 💡 **In one line**
> 
> Red Hat OpenShift Service on AWS (ROSA) is a fully managed OpenShift service, run by Red Hat site reliability engineers, supported jointly by Red Hat and AWS, with worker nodes in your own AWS account and every charge on your AWS bill.

You still get the same OpenShift you learnt about in the earlier topics: the same `oc` commands, the same web console, Routes, Operators and builds. What changes is who runs the platform. Red Hat SREs install it, monitor the control plane, apply security patches and help with upgrades. You look after your applications, your data and how the cluster connects to the rest of your AWS setup.

Three things make ROSA different from installing OpenShift yourself on EC2:

- **Managed operations:** Red Hat SREs watch the cluster around the clock, and ROSA comes with a 99.95% uptime SLA.
- **AWS native billing:** you enable ROSA from the AWS console, and its fees appear on the AWS bill, so they can count towards an AWS commitment.
- **Joint support:** you can open a case with either AWS or Red Hat, and the two support teams work together on it.

---

## 2. Two Architectures: Hosted Control Planes and Classic

ROSA comes in two shapes. The difference is where the control plane, meaning the API server, etcd and controllers, actually runs.

![ROSA with hosted control planes in two rows. Top row: the Red Hat AWS account runs the hosted control plane, shown in black, connected through AWS PrivateLink, a private API path, to your VPC with worker machine pools, highlighted in yellow. Bottom row: your apps run as pods on the worker nodes, they use AWS services such as EBS, ELB and S3, and everything ends on one AWS bill with EC2 plus ROSA fees, shown in black.](../images/openshift-red-hat-openshift-service-on-aws/1796033700055-225925762.png)

*With hosted control planes, only worker nodes live in your account. The control plane runs in an AWS account that Red Hat manages.*

|  | ROSA with hosted control planes (HCP) | ROSA classic |
|---|---|---|
| Where the control plane runs | Red Hat's AWS account, spread across zones | Your AWS account, on EC2 instances you pay for |
| Nodes you see with oc get nodes | Only workers | Control plane, infra and workers |
| Time to create a cluster | Typically around 10 to 15 minutes | Noticeably longer |
| Upgrades | Control plane and each machine pool upgrade separately | Whole cluster upgrades together |
| IAM style | AWS managed policies for the ROSA roles | Customer managed policies for the ROSA roles |
| Red Hat's advice for new clusters | The recommended choice | Still supported for existing setups |

For Kartik this was the deciding detail. With HCP, the 3 control plane EC2 instances and the 3 infra instances simply disappear from the company's account. Nothing to patch, nothing to resize at 3 AM.

---

## 3. Who Does What: The Shared Responsibility Model

Managed does not mean you are off the hook. ROSA splits the work clearly, and interviewers love asking about it.

| Area | Red Hat SRE | You |
|---|---|---|
| Control plane and etcd | Run, monitor, back up, scale | Nothing |
| OpenShift upgrades | Ship and validate releases, run the upgrade | Choose the version and schedule, test your apps |
| Worker capacity | Replace unhealthy nodes | Size machine pools and set autoscaling limits |
| Networking | Cluster networking and default router | VPC, subnets, security groups, DNS, firewalls |
| Identity | The OAuth service itself | Configure your identity provider and RBAC |
| Applications and data | Nothing | Deployments, images, backups, secrets, compliance |

> **Note**
> 
> A good rule: Red Hat owns the platform, you own everything you put on it and everything it connects to. If your app has no backups, ROSA will not save you.

---

## 4. How ROSA Uses AWS STS Instead of Long Lived Keys

ROSA clusters use **AWS Security Token Service (STS)**. No component holds a permanent access key. Instead, each piece gets a narrow IAM role and swaps a signed token for temporary credentials when it needs AWS.

- **Account roles:** created once per AWS account. For HCP they are the Installer, Support and Worker roles.
- **OIDC configuration:** an OpenID Connect issuer that signs service account tokens, registered in IAM as an identity provider.
- **Operator roles:** one per cluster operator that talks to AWS, such as ingress, storage and the image registry, each with only the permissions it needs.

![How STS works on ROSA, in two rows. Top row: a pod or operator sends its service account token, AWS STS receives the assume role call, AssumeRoleWithWebIdentity, highlighted in yellow, and the IAM OIDC provider checks the token issuer. Bottom row: the role's trust policy checks the sub claim, temporary keys that expire in hours are issued, highlighted in yellow, and finally the AWS API call happens against services such as ELB or S3, shown in black.](../images/openshift-red-hat-openshift-service-on-aws/1796033728488-924260273.png)

*The same mechanism serves the cluster's own operators and your application pods.*

Your own apps can use it too. Kartik's prescription service needed to read scanned prescriptions from S3. The IAM role trusts one service account in one project through the cluster's OIDC provider.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::123456789012:oidc-provider/oidc.op1.openshiftapps.com/2k8q1v0abcd5ef6gh7ij8kl9mn0op1qr"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "oidc.op1.openshiftapps.com/2k8q1v0abcd5ef6gh7ij8kl9mn0op1qr:sub": "system:serviceaccount:rx:prescription-reader"
        }
      }
    }
  ]
}
```

*trust-policy.json: only the prescription-reader service account in the rx project can assume this role.*

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: prescription-reader
  namespace: rx
  annotations:
    eks.amazonaws.com/role-arn: arn:aws:iam::123456789012:role/rx-prescription-s3-read
```

*serviceaccount.yaml: the annotation name comes from the AWS pod identity webhook, which ROSA also runs. Pods using this service account get temporary AWS credentials automatically.*

---

## 5. Creating a Cluster With the rosa CLI

Before the CLI, two one time steps happen in the browser: enable ROSA on the ROSA page of the AWS console, and link that AWS account to a Red Hat account. Then install the `rosa` CLI and run these commands from a machine with AWS credentials for that account.

```bash
rosa login --use-auth-code
rosa whoami
rosa verify quota --region ap-south-1
aws iam create-service-linked-role --aws-service-name elasticloadbalancing.amazonaws.com
```

*Log in to Red Hat through the browser, confirm both identities, check EC2 quotas in Mumbai, and create the ELB service linked role if the account has never used a load balancer.*

```plaintext
I: Validating AWS quota...
I: AWS quota ok. If cluster installation fails, validate actual AWS resource usage against the ROSA quota documentation
```

```bash
rosa create account-roles --hosted-cp --mode auto --yes
rosa create oidc-config --mode auto --yes
rosa create operator-roles --hosted-cp --prefix pharma-prod \
  --oidc-config-id "$OIDC_ID" \
  --installer-role-arn "arn:aws:iam::123456789012:role/ManagedOpenShift-HCP-ROSA-Installer-Role" \
  --mode auto --yes
```

*The three STS pieces from section 4. OIDC_ID is the ID printed by the oidc-config step.*

```bash
rosa create cluster --cluster-name pharma-prod --sts --mode auto --hosted-cp \
  --region ap-south-1 \
  --subnet-ids "$PRIVATE_SUBNETS,$PUBLIC_SUBNETS" \
  --oidc-config-id "$OIDC_ID" --operator-roles-prefix pharma-prod \
  --compute-machine-type m6i.xlarge --replicas 3
rosa logs install -c pharma-prod --watch
```

*HCP clusters go into subnets you already created. Watch the install log until the cluster is ready.*

Once it is ready, a cluster admin and a login are one command away, and `oc get nodes` shows the HCP difference immediately. The output below is from an HCP cluster in ap-south-1; node names and versions will differ on yours.

```bash
rosa create admin -c pharma-prod
oc get nodes
```

```plaintext
NAME                                         STATUS   ROLES    AGE   VERSION
ip-10-0-1-25.ap-south-1.compute.internal     Ready    worker   2d    v1.33.5
ip-10-0-2-147.ap-south-1.compute.internal    Ready    worker   2d    v1.33.5
ip-10-0-3-88.ap-south-1.compute.internal     Ready    worker   2d    v1.33.5
```

Only workers. The control plane exists, it just is not in your account. For real users, connect your company identity provider with `rosa create idp`, and add capacity with `rosa create machinepool`. Teams that prefer infrastructure as code can create the same pieces with the Red Hat `rhcs` Terraform provider.

---

## 6. Kartik's Migration, Replayed Properly

1. **Prepare AWS:** enable ROSA in the console, link accounts, create a VPC with private subnets in three zones.
2. **Create STS roles:** account roles, OIDC config and operator roles with `--mode auto`.
3. **Create the cluster:** a private HCP cluster in ap-south-1 with 3 m6i.xlarge workers.
4. **Connect identity:** add the company identity provider and map groups to RBAC roles.
5. **Move apps:** apply the same Deployments, Services and Routes, switch S3 access to service account roles, then move DNS.
6. **Decommission:** after two weeks of parallel running, delete the 9 old EC2 instances.

> 💡 **What changed**
> 
> The 6 control plane and infra instances vanished from the company's EC2 bill, and the ROSA fees now count towards the AWS commitment. Upgrades became a scheduled change: Kartik picks a version and a window, Red Hat runs the control plane upgrade, and machine pools follow. In the next six months nobody on Kartik's team was woken up by etcd.

---

## 7. Common Myths

**✅ Pros**

- Reality: ROSA runs the same OpenShift, so apps and oc skills move across unchanged.
- Reality: you still own apps, data, backups, VPC design and RBAC.
- Reality: with HCP the control plane is in Red Hat's account, not yours.
- Reality: ROSA is billed through AWS, and support comes from both AWS and Red Hat.

**❌ Cons**

- Myth: ROSA is a stripped down OpenShift that needs different skills.
- Myth: managed means the provider handles everything, including backups of your data.
- Myth: every ROSA cluster puts master nodes on your EC2 bill.
- Myth: you need a separate Red Hat contract and invoice to use ROSA.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping rosa verify quota | Install fails halfway on EC2 or vCPU limits | Check quotas first and raise them early |
| Using one broad IAM user for apps | A leaked key exposes the whole account | Use service account roles through STS |
| Tiny subnets for worker nodes | No IP space to scale machine pools later | Plan VPC CIDRs for growth before creating the cluster |
| Treating managed as backed up | App data lost after a bad change | Back up volumes and databases yourself |
| Leaving the cluster-admin user from rosa create admin in use | Shared password, no audit trail | Add an identity provider and remove the temporary admin |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is ROSA? | Managed OpenShift, Red Hat SREs, joint support, AWS billing, 99.95% SLA |
| HCP versus classic? | Where the control plane runs, what you pay for, how upgrades work |
| How does ROSA avoid static AWS keys? | STS, account roles, OIDC config, operator roles |
| What stays your responsibility? | Apps, data, backups, VPC, identity provider, RBAC |
| How would a pod read S3 on ROSA? | IAM role trusting a service account, annotation, temporary credentials |

#### A weak answer and a strong one

> ROSA is OpenShift on AWS that Red Hat manages, so we do not have to do anything.

> ROSA is managed OpenShift that Red Hat SREs run, supported jointly with AWS and billed on the AWS bill. With hosted control planes the control plane lives in Red Hat's account and only workers run in our VPC. It uses STS, so operators and our pods get short lived credentials through IAM roles. We still own apps, data, backups, networking and RBAC, which is why we kept our own Velero backups after migrating.

The strong answer explains the model, the architecture, the security mechanism and the limits of what is managed.

---

## 10. Try This Today

A real ROSA cluster costs money by the hour, so practise the free parts first. This takes about 30 minutes.

- **Install and log in:** install the `rosa` CLI, create a free Red Hat account and run `rosa login --use-auth-code` and `rosa whoami`.
- **Check readiness:** with your own AWS account, run `rosa verify quota --region ap-south-1`. Reading quotas is free.
- **Rehearse the create:** run the `rosa create cluster` command from section 5 with `--dry-run` added, which checks the inputs without creating a cluster.
- **Practise the platform:** use the free Red Hat Developer Sandbox to run `oc` commands against a real OpenShift cluster.

---

## 11. Key Takeaways

- ROSA is managed OpenShift on AWS: Red Hat SREs run it, AWS and Red Hat support it, AWS bills it.
- With hosted control planes, only worker nodes live in your account.
- STS with account roles, OIDC config and operator roles replaces long lived keys.
- Red Hat owns the platform; you own apps, data, networking, identity and backups.
- The rosa CLI creates roles, clusters, admins, identity providers and machine pools.
- Next up is **Kubernetes concepts used by OpenShift**, which covers the Pods, Deployments, Services and Secrets that run on every ROSA cluster.
