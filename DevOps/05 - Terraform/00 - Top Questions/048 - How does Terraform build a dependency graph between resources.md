# How does Terraform build a dependency graph between resources

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-does-terraform-build-a-dependency-graph-between-resources

#### **Interviewer:**

How does Terraform build a dependency graph between resources?

#### **Himanshu:**

By analyzing references between resource blocks in your configuration.

Whenever one resource references an attribute of another Terraform records that as a dependency and uses it to determine the correct order of operations.

#### **Interviewer:**

What does Terraform do with that dependency graph once it has built it?

#### **Himanshu:**

- It determines the correct order to create update or destroy resources
- It identifies resources with no dependency between them that can be processed in parallel
- This parallelism is part of why Terraform applies can be faster than a naive sequential script

#### **Interviewer:**

Can you give a concrete example of how a reference in configuration translates into a graph dependency?

#### **Himanshu:**

If a subnet resource block references a VPC resource's ID attribute Terraform records that the subnet depends on the VPC.

The graph then ensures the VPC is created before Terraform ever attempts to create that subnet since the subnet cannot exist without the VPC already existing.

#### **Interviewer:**

What happens if two resources need to be ordered but there is no natural attribute reference connecting them?

#### **Himanshu:**

This is exactly where an explicit depends_on becomes necessary since Terraform has no implicit reference to infer that ordering from.

Without it Terraform might process both resources in whatever order it chooses. Which could be wrong if there is a hidden dependency that just is not expressed through any attribute reference.

#### **Interviewer:**

Have you seen a real problem caused by a dependency that was not properly expressed in the graph?

#### **Himanshu:**

Yes a resource required an IAM policy to be attached before it could function correctly but there was no direct attribute reference connecting the two.

Terraform occasionally created them in the wrong order which caused intermittent permission errors depending on how the graph happened to resolve that particular run.

Adding an explicit depends_on between them fixed it completely by giving Terraform the ordering information it had no other way of inferring on its own.
