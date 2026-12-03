# How would you write a dynamic inventory script for AWS EC2 instances

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-write-a-dynamic-inventory-script-for-aws-ec2-instances

#### **Interviewer:**

How would you write a dynamic inventory script for AWS EC2 instances?

#### **Himanshu:**

Rather than writing one from scratch you would generally use Ansible's own official aws_ec2 inventory plugin already built for exactly this purpose.

It queries the EC2 API directly and lets you configure filters and grouping rules through a simple YAML configuration file rather than needing custom script code.

#### **Interviewer:**

What does the actual configuration for this built in plugin typically specify?

#### **Himanshu:**

- Which AWS regions to query for instances
- Filters narrowing down which instances count as part of your inventory
- Rules for grouping instances based on their tags automatically

#### **Interviewer:**

Why would you reach for this official built in plugin rather than writing your own custom script?

#### **Himanshu:**

Because it is already well tested and maintained. Handling authentication pagination and error cases that a custom script would need to reimplement from scratch.

Writing your own would only make sense for something the official plugin cannot express. Which is rarely the case for standard EC2 inventory needs.

#### **Interviewer:**

How would you verify the plugin is correctly picking up exactly the instances you expect before relying on it for a real playbook run?

#### **Himanshu:**

Running ansible-inventory with the graph or list option shows exactly what hosts and groups the plugin resolved.

Reviewing that output before trusting it for a real playbook run is a important verification step rather than assuming the configuration is correct without ever checking.

#### **Interviewer:**

Have you configured this official EC2 inventory plugin for a real fleet and what grouping rules did you set up?

#### **Himanshu:**

Yes we configured it to group instances automatically based on their environment and role tags. Which meant our playbooks could target dev staging or production without any manual inventory maintenance at all.

As new instances were launched through autoscaling they automatically appeared in the correct groups the very next time any playbook ran. Without anyone needing to touch the inventory configuration itself.

That automatic grouping based purely on tags we already maintained for other purposes meant our inventory stayed accurate with zero ongoing manual effort required.
