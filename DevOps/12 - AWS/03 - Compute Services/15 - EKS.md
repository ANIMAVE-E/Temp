# EKS

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-eks

Vanya was the platform lead at a health insurance claims startup in Hyderabad. The company ran its own Kubernetes cluster built with kubeadm on EC2: three control plane nodes, fourteen worker nodes and about 60 microservices. It worked, and Vanya was quietly proud of it.

Then one Monday at 9:20 AM every `kubectl` command failed with *x509: certificate has expired or is not yet valid*. The certificates kubeadm had created exactly one year earlier had run out. CI could not deploy, controllers could not reach the API server and new pods stopped scheduling. More than 11,000 claims piled up in the queue. It took 3 hours and 40 minutes to renew the certificates and restart the control plane by hand. In the review someone asked a simple question: is running etcd and the API server really what this team should spend its time on? The cluster was also three Kubernetes versions behind. That afternoon Vanya started the plan to move to Amazon EKS.

![Map of this topic. EKS points to six parts: managed Kubernetes where AWS runs the control plane. Who runs what, control plane versus nodes. Creating a cluster with eksctl and kubectl. Access and pod IAM with access entries and Pod Identity. Networking, upgrades: VPC CNI, ALB and versions. And interview questions, what they really ask.](../images/aws-eks/1796033573477-564854694.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What EKS Actually Is

> 💡 **In one line**
> 
> Amazon Elastic Kubernetes Service (EKS) is a managed Kubernetes service: AWS runs, scales, patches and backs up the Kubernetes control plane, and you run your workloads on nodes in your own VPC using the normal Kubernetes API and kubectl.

EKS runs upstream Kubernetes. The same Deployments, Services, Helm charts and operators you use anywhere else work on EKS. What changes is who owns the hard parts: the API server, etcd, the scheduler and the controller manager live in an AWS managed account, spread across three Availability Zones, with certificates and etcd backups handled for you.

You pay a flat fee per cluster for the control plane, **$0.10 per hour** while a Kubernetes version is in standard support, which is about $73 a month. Worker nodes, load balancers and storage are billed on top, like any other AWS resource.

> EKS does not make Kubernetes simple. It takes away the part of Kubernetes that wakes you up for the wrong reasons.

---

## 2. What AWS Runs and What You Run

![kubectl or a CI pipeline, signed in with IAM, talks to the EKS control plane, which runs the API server and etcd across 3 AZs and is highlighted in yellow. The control plane reaches your VPC through EKS managed ENIs placed in your subnets. These connect to a node in AZ a and a node in AZ b, each running the kubelet and the VPC CNI. Both nodes run pods that get real VPC IP addresses, shown in black.](../images/aws-eks/1796033575100-579052324.png)

*The control plane lives in an AWS account. Nodes and pods live in yours.*

How much of the data plane you manage depends on the compute option you pick. Most clusters mix two of these.

| Compute option | Who manages the nodes | Good fit |
|---|---|---|
| Managed node groups | AWS creates and drains EC2 nodes; you choose instance types and trigger upgrades | The common default for steady workloads |
| Self managed nodes | You own the Auto Scaling group, AMI and upgrades | Custom AMIs or unusual setups |
| Fargate profiles | AWS runs each pod in its own micro VM | Small or spiky workloads that need no DaemonSets |
| EKS Auto Mode | AWS picks, scales, patches and replaces nodes, and runs core add-ons | Teams who want the least node work |

Many teams also install **Karpenter**, an open source node autoscaler, which launches right sized EC2 instances for pending pods within about a minute. EKS Auto Mode uses Karpenter style provisioning under the hood.

---

## 3. Creating a Cluster with eksctl

You can create clusters in the console, with Terraform or with **eksctl**, the official command line tool for EKS. Vanya kept the cluster definition in Git as an eksctl config file.

```yaml
apiVersion: eksctl.io/v1alpha5
kind: ClusterConfig

metadata:
  name: claims-prod
  region: ap-south-1
  version: "1.34"

accessConfig:
  authenticationMode: API

iam:
  withOIDC: true

addons:
  - name: vpc-cni
  - name: coredns
  - name: kube-proxy
  - name: eks-pod-identity-agent

managedNodeGroups:
  - name: general
    instanceTypes: ["m7g.large"]
    amiFamily: AmazonLinux2023
    minSize: 3
    maxSize: 9
    desiredCapacity: 3
    privateNetworking: true
    volumeSize: 50
```

*cluster.yaml: the API authentication mode turns on access entries, the add-ons are managed by EKS, and the Graviton nodes sit in private subnets.*

```bash
eksctl create cluster -f cluster.yaml
aws eks update-kubeconfig --region ap-south-1 --name claims-prod
kubectl get nodes
```

*Cluster creation takes roughly 15 to 20 minutes. update-kubeconfig writes a context that uses your IAM identity.*

After the cluster is up, the last two commands print something like this; node names, ages and the exact build suffix will differ for you.

```plaintext
Added new context arn:aws:eks:ap-south-1:123456789012:cluster/claims-prod to /home/vanya/.kube/config
NAME                                          STATUS   ROLES    AGE   VERSION
ip-10-20-41-12.ap-south-1.compute.internal    Ready    <none>   6m    v1.34.1-eks-113cf36
ip-10-20-72-205.ap-south-1.compute.internal   Ready    <none>   6m    v1.34.1-eks-113cf36
ip-10-20-98-31.ap-south-1.compute.internal    Ready    <none>   6m    v1.34.1-eks-113cf36
```

> **Note**
> 
> Notice that `kubectl get nodes` lists only worker nodes. There are no control plane nodes to see, patch or back up, because they are not in your account.

---

## 4. Who Can Talk to the Cluster: Access Entries and Pod Identity

EKS uses IAM to answer *who are you* and Kubernetes permissions to answer *what can you do*. Every kubectl call carries a short lived token signed with your IAM credentials.

![Authentication flow. Top row: kubectl get pods runs aws eks get-token, which creates a signed STS token that proves the IAM identity, then the API server verifies it with IAM, highlighted in yellow. Bottom row: an access entry, also yellow, maps the IAM role to an access policy, and the request is authorized and the pods are listed, shown in black.](../images/aws-eks/1796033576425-294955767.png)

*IAM proves who you are. Access entries and RBAC decide what you may do.*

**Access entries** are the modern way to grant access. They replace hand editing the old `aws-auth` ConfigMap, where one bad indent could lock everyone out.

```bash
aws eks create-access-entry --cluster-name claims-prod \
  --principal-arn arn:aws:iam::123456789012:role/platform-admins

aws eks associate-access-policy --cluster-name claims-prod \
  --principal-arn arn:aws:iam::123456789012:role/platform-admins \
  --policy-arn arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy \
  --access-scope type=cluster
```

*Give the platform admins role full cluster access. For developers, use AmazonEKSEditPolicy or AmazonEKSViewPolicy scoped to their namespaces.*

#### AWS permissions for pods

Pods that call AWS, for example to read claim documents from S3, should never use node credentials or static keys. **EKS Pod Identity** links a Kubernetes service account to an IAM role. The older option, IAM Roles for Service Accounts (IRSA), uses the cluster's OIDC provider and is still widely used.

```bash
aws eks create-pod-identity-association --cluster-name claims-prod \
  --namespace claims --service-account claims-api \
  --role-arn arn:aws:iam::123456789012:role/claims-api-s3-read
```

*Every pod using the claims-api service account now gets temporary credentials for that role, and nothing else on the node does.*

---

## 5. Networking and Load Balancers

EKS uses the **Amazon VPC CNI** plugin by default. Every pod gets a real IP address from your subnet, so security groups, VPC flow logs and peered networks see pods directly. The catch is that pods use up subnet IPs fast, and each instance type supports a limited number of ENIs and addresses. Plan large subnets, such as a /19 per Availability Zone, and turn on prefix delegation for dense nodes.

To expose services, install the **AWS Load Balancer Controller**. It watches Ingress objects and creates Application Load Balancers, and it creates Network Load Balancers for Services of type LoadBalancer.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: claims-api
  namespace: claims
---
apiVersion: v1
kind: Service
metadata:
  name: claims-api
  namespace: claims
spec:
  selector:
    app: claims-api
  ports:
    - port: 80
      targetPort: 8080
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: claims-api
  namespace: claims
  annotations:
    alb.ingress.kubernetes.io/scheme: internet-facing
    alb.ingress.kubernetes.io/target-type: ip
    alb.ingress.kubernetes.io/healthcheck-path: /healthz
spec:
  ingressClassName: alb
  rules:
    - http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: claims-api
                port:
                  number: 80
```

*target-type ip sends ALB traffic straight to pod IPs, which works because of the VPC CNI.*

---

## 6. Upgrades and Cost

Each Kubernetes version gets **14 months of standard support** on EKS, then 12 months of **extended support** at $0.60 per cluster hour, six times the normal control plane price. Clusters that drift behind get expensive, which is a useful push to keep upgrading.

| Upgrade step | Command or action | Watch out for |
|---|---|---|
| 1. Check readiness | aws eks list-insights --cluster-name claims-prod | Deprecated APIs still in use |
| 2. Control plane | aws eks update-cluster-version --name claims-prod --kubernetes-version 1.35 | One minor version at a time, no skipping |
| 3. Add-ons | aws eks update-addon for vpc-cni, coredns, kube-proxy | Versions compatible with the new release |
| 4. Nodes | eksctl upgrade nodegroup --cluster claims-prod --name general --kubernetes-version 1.35 | PodDisruptionBudgets that block draining |

The control plane upgrade itself is handled by AWS with the API staying available. Nodes are replaced with a rolling drain, so apps with at least two replicas and sensible PodDisruptionBudgets see no downtime.

---

## 7. Vanya's Migration and the First Upgrade

1. **Build:** create `claims-prod` on EKS from the eksctl file, with access entries for the platform and developer roles.
2. **Move workloads:** apply the same Helm charts, swap node IAM credentials for Pod Identity, and install the AWS Load Balancer Controller.
3. **Shift traffic:** move 10%, then 50%, then 100% of traffic with weighted Route 53 records over two weeks.
4. **Retire:** shut down the three kubeadm control plane nodes and the old workers.
5. **Upgrade:** eight months later, run list-insights, upgrade the control plane, the add-ons and the node group in one afternoon.
6. **Measure:** zero certificate incidents, no control plane pages and upgrades done inside standard support.

> 💡 **What changed**
> 
> Vanya's team still owns Kubernetes: workloads, RBAC, node sizing and upgrades they start. What they stopped owning is etcd, API server certificates and control plane high availability. The $73 a month control plane fee was less than the three EC2 instances that used to run it, and far less than one more Monday like the last one.

---

## 8. Common Myths

**✅ Pros**

- Reality: EKS runs upstream Kubernetes, so standard manifests, Helm charts and kubectl work unchanged.
- Reality: you still own workloads, RBAC, node choices, add-on versions and starting upgrades.
- Reality: an outdated version moves to extended support at a much higher hourly price.
- Reality: ECS is often simpler on AWS; pick EKS when you need the Kubernetes API or ecosystem.

**❌ Cons**

- Myth: EKS is a special AWS flavour of Kubernetes that needs different YAML.
- Myth: once you use EKS, AWS manages everything in the cluster.
- Myth: you can stay on one Kubernetes version forever at no extra cost.
- Myth: every container workload on AWS should run on EKS.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Small subnets with the VPC CNI | Pods stay Pending because the subnet runs out of IPs | Use large subnets and prefix delegation |
| Giving pods the node IAM role | Every pod on the node gets the same AWS power | Use Pod Identity or IRSA per service account |
| Only the creator has admin access | If that person or role is gone, nobody can manage the cluster | Add access entries for a shared admin role on day one |
| Skipping upgrades for a year | Extended support fees and multi step catch up upgrades | Upgrade one minor version at a time on a schedule |
| No PodDisruptionBudgets or single replicas | Node upgrades take apps offline | Run two or more replicas with a PDB |

---

## 10. Interview Questions on This Topic

EKS questions usually test whether you know the line between what AWS manages and what you manage.

| Question | What a strong answer includes |
|---|---|
| What does EKS manage for you? | API server, etcd, control plane HA across 3 AZs, certificates; you own nodes and workloads |
| How do pods get AWS permissions? | Pod Identity or IRSA mapped to a service account, never node roles or static keys |
| How does kubectl authenticate to EKS? | IAM signed token, access entries or aws-auth, then Kubernetes RBAC |
| Why do pods stay Pending on EKS? | Subnet IP exhaustion with the VPC CNI, no node capacity, taints or resource requests |
| EKS or ECS? | Kubernetes API and portability vs simpler AWS native service with a free control plane |

#### A weak answer and a strong one

> EKS is Kubernetes on AWS, so AWS manages the cluster for you.

> EKS runs the control plane, API server and etcd across three AZs, for a flat hourly fee, while we run nodes with managed node groups and Karpenter. Humans get access through access entries, pods get AWS access through Pod Identity, and pods take VPC IPs through the VPC CNI, so we size subnets for that. We moved off a kubeadm cluster after expired certificates stopped it for almost four hours, and since then upgrades are a planned afternoon.

The strong answer draws the responsibility line clearly, names the real components and ends with a measurable outcome.

---

## 11. Try This Today

Practise the EKS workflow for free, then try a real cluster only if you are ready to delete it within the hour.

- **Local practice:** install kind, run `kind create cluster`, and apply the ServiceAccount and Service from this lesson with `kubectl apply -f`.
- **Validate:** check the full manifest with `kubeconform -strict -ignore-missing-schemas claims.yaml`.
- **Read the plan:** write the cluster.yaml from section 3 and run `eksctl create cluster -f cluster.yaml --dry-run` to see the full generated config without creating anything.
- **Optional real cluster:** an EKS control plane costs about ₹9 an hour plus nodes, so create it, run `kubectl get nodes`, then run `eksctl delete cluster -f cluster.yaml`.

---

## 12. Key Takeaways

- EKS runs upstream Kubernetes with an AWS managed control plane across three Availability Zones, for a flat hourly fee.
- You still choose and manage the data plane: managed node groups, Fargate, Auto Mode or self managed nodes.
- IAM proves identity; access entries and RBAC grant permissions; Pod Identity or IRSA give pods AWS access.
- The VPC CNI gives pods real VPC IPs, so plan subnet sizes and use the AWS Load Balancer Controller for ALBs.
- Upgrade one minor version at a time inside standard support to avoid extended support fees.
- Next up is **Fargate**, which goes deeper into serverless containers for both ECS tasks and EKS pods, with no nodes to manage.
