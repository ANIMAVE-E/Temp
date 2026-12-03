# How would you use Ansible alongside Terraform in the same workflow

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-use-ansible-alongside-terraform-in-the-same-workflow

#### **Interviewer:**

How would you use Ansible alongside Terraform in the same real workflow?

#### **Himanshu:**

Terraform provisions the infrastructure first and outputs details like IP addresses. Ansible then takes those outputs and configures the actual software on those newly created resources.

A common pattern has Terraform write its outputs to a dynamic inventory file Ansible then reads to know exactly which hosts to target.

#### **Interviewer:**

What are the actual practical ways Terraform's outputs get handed off to Ansible in a real pipeline?

#### **Himanshu:**

- Terraform outputs written directly to a file Ansible reads as its inventory
- A dynamic inventory plugin querying the cloud provider directly rather than needing an explicit handoff file at all
- A CI pipeline stage explicitly passing Terraform's output values as variables into the Ansible run

#### **Interviewer:**

Why would a team prefer a dynamic inventory plugin over an explicit handoff file for connecting these two tools together?

#### **Himanshu:**

Because a dynamic inventory plugin queries the current real state directly rather than depending on a potentially stale intermediate handoff file.

It removes one more moving part that could fall out of sync between when Terraform ran and when Ansible later reads that handoff.

#### **Interviewer:**

Does combining these two tools require them to share any state or configuration directly with each other?

#### **Himanshu:**

Not directly. They stay cleanly decoupled. Terraform manages its own state. Ansible operates independently against whatever hosts it is told to target.

That clean separation is part of why this combination works so well. Neither tool needs deep awareness of the other's own internal workings.

#### **Interviewer:**

Have you built a real pipeline combining these two tools and what was the actual handoff mechanism you used?

#### **Himanshu:**

Yes our pipeline ran Terraform first to provision infrastructure and then used a dynamic inventory plugin querying our cloud provider directly for the Ansible stage rather than any explicit intermediate handoff file.

That approach meant Ansible always targeted exactly whatever infrastructure existed at that moment rather than depending on a potentially stale snapshot from Terraform's earlier run.

It simplified our pipeline since we did not need any custom glue code to pass information between the two tools' separate stages.
