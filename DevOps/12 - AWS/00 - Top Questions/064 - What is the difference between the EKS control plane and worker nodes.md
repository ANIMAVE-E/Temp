# What is the difference between the EKS control plane and worker nodes

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-the-eks-control-plane-and-worker-nodes

#### **Interviewer:**

What is the difference between the EKS control plane and worker nodes?

#### **Himanshu:**

The control plane runs Kubernetes's core management components and is fully managed and maintained by AWS.

Worker nodes are the actual compute running your containerized workloads and remain your responsibility to provision and manage.

#### **Interviewer:**

Why did AWS choose to manage only the control plane while leaving worker node management to the customer?

#### **Himanshu:**

- The control plane is complex and largely uniform across clusters making it a natural target for full management
- Worker node needs vary significantly by workload making customer control valuable for that specific layer
- That split balances operational simplicity for the complex uniform piece against flexibility for the variable piece

#### **Interviewer:**

What options exist for managing worker nodes to reduce that remaining operational responsibility on the customer side?

#### **Himanshu:**

Managed node groups and Fargate profiles both reduce worker node management burden compared to fully self managed EC2 instances.

Those options trade some flexibility for meaningfully less operational overhead on the worker node side.

#### **Interviewer:**

Would you say EKS is fully serverless given that AWS manages the control plane?

#### **Himanshu:**

Not entirely since worker nodes still typically require real management unless specifically using Fargate profiles for that layer.

True end to end serverless EKS requires deliberately choosing Fargate for the compute layer rather than standard managed nodes.

#### **Interviewer:**

Have you had to explain this control plane versus worker node distinction to a team new to EKS?

#### **Himanshu:**

Yes a team assumed EKS meant they had nothing to manage at all which was not accurate for their chosen worker node setup.

Clarifying that distinction helped them properly plan for the worker node capacity and patching work still on their plate.

That conversation prevented a gap in operational planning that would have surfaced later as an unpleasant surprise.
