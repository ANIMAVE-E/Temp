# What is the principle of least privilege in the context of IAM

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-principle-of-least-privilege-in-the-context-of-iam

#### **Interviewer:**

What is the principle of least privilege in the context of IAM?

#### **Himanshu:**

Least privilege means granting only the exact permissions an identity needs to do its job and nothing more.

In IAM that means narrow specific policies rather than broad wildcard permissions granted out of convenience.

#### **Interviewer:**

Why does the convenience of broad wildcard permissions create such a serious long term risk?

#### **Himanshu:**

- A compromised identity with broad permissions can cause far more damage than one tightly scoped
- Wildcard permissions make it far harder to reason about what an identity can truly do
- Over time broad grants accumulate and nobody remembers why they were originally needed

#### **Interviewer:**

How would you determine the actual minimum permissions a new application or service needs?

#### **Himanshu:**

Start narrow and use IAM access analyzer or CloudTrail logs to identify exactly what actions the workload calls.

That evidence based approach avoids guessing at permissions and grants exactly what the workload demonstrably needs.

#### **Interviewer:**

Would you say least privilege is a one time setup task or an ongoing practice?

#### **Himanshu:**

Ongoing since workload behavior changes over time and unused permissions tend to accumulate without anyone noticing.

Periodic access reviews help catch permissions that were once needed but are no longer used at all.

#### **Interviewer:**

Have you tightened an overly broad IAM policy down to least privilege and seen a concrete benefit from it?

#### **Himanshu:**

Yes a Lambda function had full S3 access when it only ever read from one specific bucket prefix.

Narrowing that policy down to the exact bucket and prefix closed a significant blast radius risk with zero functional impact.

That kind of tightening is quiet unglamorous work but it meaningfully reduces what a single compromised credential could do.
