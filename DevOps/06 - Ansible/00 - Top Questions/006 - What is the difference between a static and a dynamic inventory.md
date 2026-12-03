# What is the difference between a static and a dynamic inventory

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-a-static-and-a-dynamic-inventory

#### **Interviewer:**

What is the actual difference between a static and a dynamic inventory?

#### **Himanshu:**

A static inventory is a plain file you manually maintain listing your hosts.

A dynamic inventory queries an external source like a cloud provider's API to build that host list automatically at run time.

#### **Interviewer:**

Why would a team need a dynamic inventory rather than just keeping a static file updated manually?

#### **Himanshu:**

- Cloud infrastructure with autoscaling constantly changes which instances exist
- Manually updating a static file to track that constant change is impractical
- A dynamic inventory always reflects the current real set of running instances automatically

#### **Interviewer:**

How does a dynamic inventory determine which hosts belong to which group without a human manually assigning them?

#### **Himanshu:**

Typically through tags or metadata already attached to those cloud resources. Like an environment or role tag on each instance.

The dynamic inventory plugin reads those tags and automatically organizes hosts into matching groups without any manual maintenance needed.

#### **Interviewer:**

Would you recommend dynamic inventory even for a small and stable set of servers?

#### **Himanshu:**

Not necessarily. For a small stable set a static file is simpler and has one less moving part to depend on.

Dynamic inventory earns its complexity once your infrastructure changes often enough that manual maintenance would become a real burden.

#### **Interviewer:**

Have you migrated from a static to a dynamic inventory and what problem did it solve?

#### **Himanshu:**

Yes once we adopted autoscaling for a fleet of application servers our static inventory file constantly fell out of date within hours of any scaling event.

Switching to a dynamic inventory querying our cloud provider directly meant every playbook run always targeted whatever instances existed at that exact moment. Regardless of how much scaling had happened since the last manual update.

That single change eliminated an entire recurring source of playbooks silently missing or incorrectly targeting instances that had come and gone since the inventory was last manually touched.
