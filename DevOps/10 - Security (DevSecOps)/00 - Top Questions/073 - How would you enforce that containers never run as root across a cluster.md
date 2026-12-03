# How would you enforce that containers never run as root across a cluster

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-enforce-that-containers-never-run-as-root-across-a-cluster

#### **Interviewer:**

How would you enforce that containers never run as root across a cluster?

#### **Himanshu:**

Applying an admission control policy rejecting any Pod specification requesting to run as the root user.

That enforcement happens automatically at creation time rather than relying on developers remembering the rule themselves.

#### **Interviewer:**

Why would relying purely on developer discipline fail to reliably prevent root containers across a large team?

#### **Himanshu:**

- A large team means many people each capable of forgetting this one specific rule
- A base image someone copied from an old example might default to running as root
- Automated enforcement catches every case regardless of who wrote the original manifest

#### **Interviewer:**

What would you do if an existing application truly required root privileges to function correctly?

#### **Himanshu:**

Investigating whether that requirement is truly necessary or a fixable artifact of how the application was originally built.

Most applications can be adjusted to run without root once someone takes the time to identify the actual dependency.

#### **Interviewer:**

Would you allow any exceptions to this no root policy at all?

#### **Himanshu:**

Rare documented exceptions might be justified but should require explicit review rather than a silent bypass.

Keeping exceptions visible and reviewed prevents the policy from quietly eroding over time.

#### **Interviewer:**

Have you enforced this no root policy on a real cluster and did it catch a real violation?

#### **Himanshu:**

Yes an admission control policy blocked a deployment attempt using a base image that defaulted to running as root.

The developer had not realized the image's default and fixed it once the policy flagged the issue clearly.

That automated catch prevented a real unnecessary privilege escalation risk from ever reaching the cluster.
