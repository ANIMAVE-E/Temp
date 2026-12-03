# What is AWS Systems Manager and what operational tasks does it help automate

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-aws-systems-manager-and-what-operational-tasks-does-it-help-automate

#### **Interviewer:**

What is AWS Systems Manager and what operational tasks does it help automate?

#### **Himanshu:**

Systems Manager is a suite of tools for managing EC2 and hybrid infrastructure without needing direct SSH access to every instance.

It helps automate patching configuration management and running commands across a fleet without manual per instance work.

#### **Interviewer:**

Why does removing the need for direct SSH access matter for how a team manages instance operations at scale?

#### **Himanshu:**

- SSH access to every instance requires managing keys and open network ports across the whole fleet
- Systems Manager centralizes that access through IAM which is far easier to audit and control consistently
- That centralization scales much better than managing SSH access individually across many instances

#### **Interviewer:**

What kind of routine operational task would Systems Manager automation typically eliminate for a team?

#### **Himanshu:**

Manually SSHing into each instance to apply a patch or run a diagnostic command across a large fleet.

Automating that through Systems Manager turns a tedious per instance task into a single centrally managed operation.

#### **Interviewer:**

Would you say Systems Manager is only useful for large fleets or does it provide value even for a small handful of instances?

#### **Himanshu:**

It provides value even at small scale since centralized IAM based access is safer than SSH regardless of fleet size.

The automation benefits simply grow more valuable as fleet size increases but the security benefit applies from day one.

#### **Interviewer:**

Have you adopted Systems Manager to replace a previously manual SSH based operational workflow?

#### **Himanshu:**

Yes a team used to SSH into each instance individually to apply patches which was slow and inconsistent across the fleet.

Adopting Systems Manager's patch management automated that entirely and eliminated the inconsistency that manual patching had introduced.

That change also removed the need to manage SSH keys and open ports which was its own meaningful security improvement.
