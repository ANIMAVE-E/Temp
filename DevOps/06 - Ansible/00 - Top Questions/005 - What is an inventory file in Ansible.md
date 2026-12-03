# What is an inventory file in Ansible

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-an-inventory-file-in-ansible

#### **Interviewer:**

What is an inventory file in Ansible?

#### **Himanshu:**

A list of the hosts Ansible manages. Organized optionally into groups.

It is the source of truth for which machines a given playbook run should target.

#### **Interviewer:**

What does a basic inventory file look like in its simplest form?

#### **Himanshu:**

- A plain list of hostnames or IP addresses
- Optionally organized under group headers in square brackets
- Each host can also carry its own specific connection variables inline

#### **Interviewer:**

Why would you want to organize hosts into groups rather than just listing every host flatly?

#### **Himanshu:**

Because playbooks and roles are usually targeted at a specific group rather than every single host in your entire inventory.

Grouping also lets you apply group level variables consistently to every host that group without repeating them individually for each one.

#### **Interviewer:**

Does the inventory file need to be a static plain text file or can it be something more dynamic?

#### **Himanshu:**

It can be either. A static file works fine for a small stable set of hosts. A dynamic inventory queries an external source like a cloud provider for the current list instead.

Which one makes sense depends on how often your actual set of managed hosts changes over time.

#### **Interviewer:**

Have you had to reorganize a real inventory file as your managed infrastructure grew?

#### **Himanshu:**

Yes an early flat inventory listing every host individually became unwieldy once we had dozens of servers across different roles.

Reorganizing it into proper groups for web servers database servers and load balancers made our playbooks dramatically cleaner since each one could just target its relevant group by name.

It also made onboarding a new engineer easier since the inventory's own structure now documented how our infrastructure was logically organized.
