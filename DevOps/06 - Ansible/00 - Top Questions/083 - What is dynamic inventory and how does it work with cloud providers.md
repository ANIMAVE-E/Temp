# What is dynamic inventory and how does it work with cloud providers

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-dynamic-inventory-and-how-does-it-work-with-cloud-providers

#### **Interviewer:**

What is dynamic inventory and how does it work with cloud providers?

#### **Himanshu:**

A mechanism where Ansible queries a cloud provider's own API directly to build its host list rather than reading from a static file.

It reflects the current real set of running instances at the exact moment a playbook runs. Not a manually maintained snapshot.

#### **Interviewer:**

How does a dynamic inventory plugin authenticate against a cloud provider to perform that query?

#### **Himanshu:**

- Using credentials configured through the provider's own standard authentication mechanism
- Typically the same credentials your other tooling for that provider already uses
- No separate special credential system specific to Ansible itself is required

#### **Interviewer:**

What happens if the dynamic inventory query fails when you try to run a playbook?

#### **Himanshu:**

The playbook simply cannot run at all since it has no valid host list to target without that query succeeding first.

This is why dynamic inventory reliability matters. Its own availability becomes a real dependency for every single playbook run relying on it.

#### **Interviewer:**

Would you recommend having a fallback static inventory available for cases where the dynamic query might fail?

#### **Himanshu:**

For critical automation yes. Having some fallback plan for when the dynamic source is temporarily unavailable is worth considering.

For most routine use though accepting that dependency on the cloud provider's own API availability is a reasonable tradeoff given how much manual maintenance it saves.

#### **Interviewer:**

Have you experienced a dynamic inventory query failure and how did it affect your ability to run playbooks?

#### **Himanshu:**

Yes a brief outage in our cloud provider's own API meant our dynamic inventory query failed and blocked every playbook run relying on it for that entire window.

It was a reminder that dynamic inventory introduces a real dependency on that provider's own API availability. Not something to treat as an entirely free upgrade over a static file.

For our most critical emergency response playbooks we later kept a small static fallback inventory specifically to handle exactly this kind of scenario.
