# What is the difference between Terraform and a configuration management tool like Ansible

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-terraform-and-a-configuration-management-tool-like-ansible

#### **Interviewer:**

What is the actual difference between Terraform and a configuration management tool like Ansible?

#### **Himanshu:**

Terraform provisions infrastructure. It creates the actual servers networks and other cloud resources.

Ansible configures software on machines that already exist. Installing packages managing config files and running services.

#### **Interviewer:**

Why would a team need both tools rather than picking just one for everything?

#### **Himanshu:**

Because provisioning and configuration are different concerns even though they are related.

Terraform is not really built to manage ongoing software configuration and Ansible is not really built to manage cloud resource lifecycle. Each tool is strongest at its own specific job.

#### **Interviewer:**

Can you walk through how these two tools might work together in a real deployment pipeline?

#### **Himanshu:**

- Terraform provisions the virtual machines networking and security groups first
- Terraform outputs details like IP addresses needed for the next stage
- Ansible then takes over to install software and apply configuration on those newly created machines

#### **Interviewer:**

Does that division of responsibility ever blur in practice? Can Terraform do any configuration work itself?

#### **Himanshu:**

It can through provisioners but that is discouraged for anything beyond the most minimal bootstrap tasks.

Terraform's own documentation actively recommends against using it as a general configuration management tool. Provisioners exist as a last resort. Not a primary mechanism.

#### **Interviewer:**

Have you built a real pipeline combining Terraform and Ansible and what was the split of responsibility?

#### **Himanshu:**

Yes Terraform handled everything about creating the actual cloud infrastructure. VPCs subnets EC2 instances and load balancers.

Ansible then handled installing our application's runtime dependencies and deploying configuration onto those already provisioned instances.

Keeping that boundary clean made debugging much easier since infrastructure problems and configuration problems never got tangled together in the same tool's logs or state.
