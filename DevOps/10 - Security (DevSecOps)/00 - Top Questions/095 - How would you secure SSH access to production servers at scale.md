# How would you secure SSH access to production servers at scale

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-secure-ssh-access-to-production-servers-at-scale

#### **Interviewer:**

How would you secure SSH access to production servers at scale?

#### **Himanshu:**

Using certificate based authentication rather than long lived keys combined with centralized access management.

That combination avoids the sprawl of managing individual keys across every server and every engineer separately.

#### **Interviewer:**

Why does managing individual SSH keys across many servers become a real problem at scale?

#### **Himanshu:**

- Revoking one engineer's access means finding and removing their key from every server they could reach
- That manual process is slow and error prone especially across a large growing fleet
- Certificate based access with a central authority solves both the revocation and consistency problem

#### **Interviewer:**

How would certificate based SSH access solve the revocation problem more cleanly than key management does?

#### **Himanshu:**

A short certificate lifetime naturally expires access without needing anyone to manually remove anything from any server.

Revocation becomes as simple as not issuing a new certificate rather than hunting down and removing an old key everywhere.

#### **Interviewer:**

Would you still log every SSH session even with strong certificate based access control in place?

#### **Himanshu:**

Yes strong access control does not replace the need for an audit trail showing who accessed what and when.

Logging matters for investigation regardless of how strong the access control mechanism itself happens to be.

#### **Interviewer:**

Have you migrated a real fleet from static SSH keys to certificate based access and what improved as a result?

#### **Himanshu:**

Yes migrating away from static keys removed the painful manual process of revoking access across dozens of servers.

Offboarding an engineer became instant rather than requiring someone to track down every server they had ever touched.

That change alone justified the migration effort well beyond the added security benefit it also brought.
