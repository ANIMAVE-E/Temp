# What is EKS Fargate profile and how does it differ from EKS on EC2 nodes

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-eks-fargate-profile-and-how-does-it-differ-from-eks-on-ec2-nodes

#### **Interviewer:**

What is EKS Fargate profile and how does it differ from EKS on EC2 nodes?

#### **Himanshu:**

An EKS Fargate profile lets specific pods run on Fargate without any underlying EC2 worker nodes to manage at all.

EKS on EC2 nodes requires provisioning and managing those worker nodes yourself rather than relying on Fargate's fully managed compute.

#### **Interviewer:**

Why would a team choose Fargate profiles for some pods while still running others on traditional EC2 worker nodes?

#### **Himanshu:**

- Fargate removes node management for specific workloads that do not need the finer control EC2 nodes provide
- Some workloads still benefit from EC2 specific features like custom instance types or specialized hardware access
- Mixing both lets each workload use whichever compute model best fits its own specific requirements

#### **Interviewer:**

What operational responsibility does a team give up when running pods through Fargate profiles instead of EC2 nodes?

#### **Himanshu:**

Node patching capacity planning and instance level scaling all become AWS's responsibility rather than the team's own.

That tradeoff suits workloads where the added control of managing nodes directly provides little real additional value.

#### **Interviewer:**

Would you use Fargate profiles for every pod in an EKS cluster or reserve them for specific workloads?

#### **Himanshu:**

It depends on cost and feature needs since Fargate can cost more per unit of compute than efficiently packed EC2 nodes at scale.

Many teams use a mix reserving Fargate for workloads where its operational simplicity clearly outweighs any cost difference.

#### **Interviewer:**

Have you adopted Fargate profiles for specific EKS workloads and seen it remove real node management burden?

#### **Himanshu:**

Yes a batch processing workload moved to a Fargate profile and the team no longer needed to manage node scaling for that specific workload.

Other more steady state workloads on the same cluster stayed on EC2 nodes where their more predictable scale justified the cost efficiency.

That mixed approach let each workload use whichever compute model truly fit its own operational and cost profile best.
