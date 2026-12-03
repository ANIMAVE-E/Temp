# What is IAM and why is it central to cloud security

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-iam-and-why-is-it-central-to-cloud-security

#### **Interviewer:**

What is IAM and why is it central to cloud security?

#### **Himanshu:**

Identity and access management controls who can do what across every resource in a cloud environment.

It sits at the center because nearly every other security control ultimately depends on IAM being configured correctly.

#### **Interviewer:**

Why would other security controls depend so heavily on IAM being correct?

#### **Himanshu:**

- Encryption network policy and every other safeguard assume the right identity has the right access already
- A misconfigured IAM policy can bypass or undermine controls built on top of it
- That foundational role is why IAM mistakes tend to have outsized consequences

#### **Interviewer:**

What would a common IAM mistake look like in a real cloud environment?

#### **Himanshu:**

Granting a broad wildcard permission for convenience rather than the specific narrow actions truly needed.

That convenience shortcut quietly expands what a compromised credential could do far beyond its intended purpose.

#### **Interviewer:**

Would you audit IAM policies once at setup or treat it as an ongoing practice?

#### **Himanshu:**

Ongoing. Policies drift as people and systems change and unused broad permissions tend to accumulate silently.

Periodic review catches that drift before it becomes a real exploitable gap.

#### **Interviewer:**

Have you audited real IAM policies and found something that needed tightening?

#### **Himanshu:**

Yes an audit revealed several roles with wildcard permissions nobody could explain the original reason for.

Scoping those roles down to their actual required actions closed a real gap that had existed unnoticed for months.

That audit became a recurring quarterly practice rather than a one time cleanup effort.
