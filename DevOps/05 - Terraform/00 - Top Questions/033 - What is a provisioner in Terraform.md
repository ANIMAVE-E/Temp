# What is a provisioner in Terraform

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-provisioner-in-terraform

#### **Interviewer:**

What is a provisioner in Terraform?

#### **Himanshu:**

A mechanism to run scripts or commands as part of creating or destroying a resource.

It can execute something locally on the machine running Terraform or remotely on the resource itself right after it is created.

#### **Interviewer:**

What kinds of tasks might someone reach for a provisioner to handle?

#### **Himanshu:**

- Running a bootstrap script on a freshly created virtual machine
- Copying a file onto a newly created instance
- Triggering an external notification after a resource is created

#### **Interviewer:**

Why does Terraform's own documentation discourage relying on provisioners for most of these tasks?

#### **Himanshu:**

Because provisioners step outside of Terraform's normal declarative model. Terraform has no real visibility into what a provisioner's script does or whether it succeeded correctly.

That makes provisioners harder to reason about and less reliable compared to Terraform's own native resource management.

#### **Interviewer:**

What would be a better alternative to a provisioner for something like bootstrapping a new virtual machine?

#### **Himanshu:**

Baking the bootstrap logic directly into the machine image itself through something like Packer.

Or using cloud init style user data that the platform itself executes natively rather than relying on Terraform to reach into the machine after creation.

#### **Interviewer:**

Have you moved away from a provisioner based approach after running into its limitations?

#### **Himanshu:**

Yes we originally used a remote-exec provisioner to install software on freshly created instances which occasionally failed silently due to SSH connectivity timing issues.

Switching to a pre baked machine image with everything already installed removed that entire class of flaky provisioner failures completely.

It also made our apply times noticeably faster since nothing needed to wait around for a provisioner script to finish running after resource creation.
