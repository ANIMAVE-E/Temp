# What is an Organizations service control policy and how does it differ from an IAM policy

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-an-organizations-service-control-policy-and-how-does-it-differ-from-an-iam-policy

#### **Interviewer:**

What is an Organizations service control policy and how does it differ from an IAM policy?

#### **Himanshu:**

A service control policy sets the maximum permissions available across an entire AWS account or organizational unit.

Unlike an IAM policy which grants permissions an SCP only restricts what is possible regardless of any IAM policy granted below it.

#### **Interviewer:**

Why does this ceiling versus grant distinction matter so much for how organizations enforce security guardrails?

#### **Himanshu:**

- An SCP sets a hard boundary that no IAM policy inside the account can exceed
- That guarantee holds even if an administrator inside the account accidentally grants overly broad permissions
- It provides centralized enforcement that individual account level IAM policies alone cannot guarantee

#### **Interviewer:**

What would happen if an IAM policy inside an account granted a permission that the account's SCP did not allow?

#### **Himanshu:**

The action would still be denied since the SCP ceiling always overrides any broader permission granted at the IAM level.

That override behavior is exactly what makes SCPs a reliable guardrail regardless of account level IAM mistakes.

#### **Interviewer:**

What kind of restriction would a company typically enforce through an SCP rather than through individual IAM policies?

#### **Himanshu:**

Broad organization wide restrictions like blocking specific regions or preventing root account usage across every account.

Those kinds of universal restrictions are far more reliable enforced centrally than replicated across every individual account.

#### **Interviewer:**

Have you used an SCP to enforce a guardrail that individual account level IAM policies alone could not reliably guarantee?

#### **Himanshu:**

Yes an organization needed to guarantee no account could ever disable CloudTrail logging regardless of who administered it.

An SCP enforced that restriction centrally which individual account IAM policies could never have guaranteed as reliably.

It was a clear example of why organization wide guardrails belong at the SCP layer rather than scattered across accounts.
