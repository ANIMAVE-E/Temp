# What is a Service Control Policy at the Organizations level and how does it differ from IAM

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-service-control-policy-at-the-organizations-level-and-how-does-it-differ-from-iam

#### **Interviewer:**

What is a Service Control Policy at the Organizations level and how does it differ from IAM?

#### **Himanshu:**

A Service Control Policy sets the maximum available permissions across an entire account or organizational unit.

Unlike IAM which grants specific permissions an SCP only restricts the outer boundary of what is possible regardless of any IAM grant.

#### **Interviewer:**

Why does this ceiling based restriction model provide guarantees IAM policies alone could never reliably deliver?

#### **Himanshu:**

- An SCP applies centrally across an entire organizational unit rather than depending on every account's IAM configuration being correct
- It guarantees a restriction holds even if an account administrator accidentally grants overly broad IAM permissions
- That centralized enforcement is exactly what makes SCPs valuable as an organization wide security guardrail

#### **Interviewer:**

What would a typical SCP restrict that individual account IAM policies alone would struggle to guarantee consistently?

#### **Himanshu:**

Blocking usage of specific unsupported regions or preventing any account from disabling its own CloudTrail logging.

Those kinds of universal guardrails are far more reliable enforced centrally than replicated correctly across every individual account.

#### **Interviewer:**

Would you say SCPs replace the need for careful IAM policy design within each account?

#### **Himanshu:**

No SCPs set the outer boundary but IAM policies still need careful design for the day to day permissions within that boundary.

Both layers work together rather than one making the other layer's careful design unnecessary.

#### **Interviewer:**

Have you used an SCP to enforce an organization wide guardrail that would have been unreliable to enforce through IAM alone?

#### **Himanshu:**

Yes an organization needed to guarantee no account could ever launch resources outside two approved regions regardless of who administered it.

An SCP enforced that restriction centrally which individual account IAM policies could never have guaranteed as consistently across every account.

It reinforced why organization wide guardrails belong at the SCP layer rather than being scattered across many separate accounts.
