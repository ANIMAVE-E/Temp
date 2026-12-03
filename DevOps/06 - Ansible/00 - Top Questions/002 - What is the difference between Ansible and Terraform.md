# What is the difference between Ansible and Terraform

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-ansible-and-terraform

#### **Interviewer:**

What is the actual difference between Ansible and Terraform?

#### **Himanshu:**

Terraform provisions infrastructure. It creates the actual servers networks and cloud resources.

Ansible configures software on machines that already exist. Installing packages managing files and running services.

#### **Interviewer:**

Why would a team need both tools rather than picking just one for everything?

#### **Himanshu:**

- Provisioning and configuration are different concerns even though related
- Terraform is not built for ongoing software configuration management
- Ansible is not built for cloud resource lifecycle management

#### **Interviewer:**

Can you walk through how these two tools might work together in a real deployment pipeline?

#### **Himanshu:**

Terraform provisions the virtual machines and networking first and outputs details like IP addresses.

Ansible then takes those IPs and installs software and applies configuration on those newly created machines.

#### **Interviewer:**

Does that division of responsibility ever blur between these two tools in practice?

#### **Himanshu:**

Somewhat since Terraform has provisioners that can run scripts and Ansible has modules for provisioning cloud resources too.

Most teams still keep the clean separation though since each tool is strongest at its own primary job rather than trying to do the other's work.

#### **Interviewer:**

Have you built a real pipeline combining Terraform and Ansible and what was the split of responsibility?

#### **Himanshu:**

Yes Terraform handled creating our EC2 instances and networking while Ansible handled installing our application runtime and deploying configuration onto those instances.

Keeping that boundary clean made debugging much easier since infrastructure problems and configuration problems never got tangled together in the same tool's logs.

It also meant each tool's state stayed focused on exactly what it was responsible for rather than one tool trying to track the other's concerns.
