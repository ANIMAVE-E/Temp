# What is a bastion host's security role and what are its limitations

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-a-bastion-hosts-security-role-and-what-are-its-limitations

#### **Interviewer:**

What is a bastion host's security role and what are its limitations?

#### **Himanshu:**

A bastion host is a hardened entry point through which access to internal systems must pass.

Its limitation is that it becomes a single high value target and a single point of failure if it goes down.

#### **Interviewer:**

Why does a bastion host improve security despite that single point of failure concern?

#### **Himanshu:**

- Consolidating access through one hardened point is easier to monitor than many scattered entry points
- Extra hardening effort can concentrate on defending that one specific system thoroughly
- That concentrated defense outweighs the tradeoff of having a single critical component to protect

#### **Interviewer:**

What would you do to reduce the risk of the bastion host becoming a single point of failure?

#### **Himanshu:**

Running redundant bastion hosts across multiple availability zones so one failure does not block all access.

That redundancy addresses the availability concern while keeping the security benefit of a controlled entry point.

#### **Interviewer:**

Would you consider a bastion host alone sufficient for securing access to sensitive internal systems?

#### **Himanshu:**

No it should combine with strong authentication logging and least privilege access on the systems behind it.

A bastion host narrows the entry point but does not replace the need for real access control beyond it.

#### **Interviewer:**

Have you operated a real bastion host and did its single point of failure risk ever materialize in practice?

#### **Himanshu:**

Yes an early single bastion host once went down blocking every engineer from accessing internal systems entirely.

That incident directly led us to deploy redundant bastion hosts across multiple zones going forward.

It reinforced why the security benefit needed pairing with real availability planning rather than ignoring that tradeoff.
