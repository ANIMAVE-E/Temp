# What is Azure Bastion and what problem does it solve

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-bastion-and-what-problem-does-it-solve

#### **Interviewer:**

What is Azure Bastion and what problem does it solve?

#### **Himanshu:**

Azure Bastion provides secure browser based RDP and SSH access to VMs without exposing them directly to the public internet.

It solves the problem of needing to open inbound RDP or SSH ports on VMs which creates a significant network attack surface.

#### **Interviewer:**

Why does removing that need for open inbound ports matter so much for overall network security posture?

#### **Himanshu:**

- Open RDP and SSH ports are frequently targeted by automated scanning and brute force attack attempts
- Bastion eliminates that attack surface entirely by routing access through a managed service instead
- That elimination happens without sacrificing the interactive access engineers still truly need for administration

#### **Interviewer:**

How does Bastion's browser based access model compare to a traditional jump box approach for solving this same problem?

#### **Himanshu:**

Bastion is fully managed removing the need to patch and maintain a jump box VM that itself would need careful security hardening.

A traditional jump box still requires its own ongoing security maintenance that Bastion as a managed service eliminates entirely.

#### **Interviewer:**

Would you recommend Bastion for every VM in an environment or only ones needing occasional administrative access?

#### **Himanshu:**

Bastion makes sense for any VM needing interactive administrative access regardless of how frequently that access is used.

The security benefit of removing open ports applies just as much to rarely accessed VMs as to frequently accessed ones.

#### **Interviewer:**

Have you deployed Azure Bastion to close open RDP or SSH ports across an environment and seen a real security improvement?

#### **Himanshu:**

Yes an environment with open RDP ports across dozens of VMs migrated fully to Bastion based access over a couple of sprints.

Closing those ports afterward removed a long standing attack surface that had existed since those VMs were first provisioned.

That migration closed a real and previously overlooked security gap across the entire environment at once.
