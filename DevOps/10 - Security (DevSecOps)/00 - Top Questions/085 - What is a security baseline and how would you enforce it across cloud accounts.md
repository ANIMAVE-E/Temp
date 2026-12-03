# What is a security baseline and how would you enforce it across cloud accounts

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-a-security-baseline-and-how-would-you-enforce-it-across-cloud-accounts

#### **Interviewer:**

What is a security baseline and how would you enforce it across cloud accounts?

#### **Himanshu:**

A security baseline defines the minimum required configuration standards every account must meet.

Enforcing it means applying account level guardrails automatically rather than trusting each team to configure things correctly.

#### **Interviewer:**

Why would automated guardrails work better than documentation telling teams what the baseline requires?

#### **Himanshu:**

- Documentation depends entirely on someone reading and correctly applying it every time
- A guardrail applied automatically cannot be accidentally skipped or forgotten
- That reliability is exactly why automated enforcement scales far better across many accounts

#### **Interviewer:**

What would a concrete baseline requirement look like for a newly created cloud account?

#### **Himanshu:**

Mandatory logging enabled by default and public access blocked unless explicitly and deliberately overridden.

Those defaults protect an account from the moment it exists rather than depending on someone remembering to configure them.

#### **Interviewer:**

Would you allow individual teams to opt out of specific baseline requirements for their own account?

#### **Himanshu:**

Only through an explicit documented exception process rather than a silent unreviewed bypass.

That documented trail keeps exceptions visible rather than letting the baseline quietly erode over time.

#### **Interviewer:**

Have you enforced a security baseline across multiple real cloud accounts and did it catch a real gap?

#### **Himanshu:**

Yes rolling out a baseline across dozens of accounts immediately flagged several missing logging configurations.

Those accounts had been created before the baseline existed and had simply never been brought up to the current standard.

Closing that gap across every account at once was far more efficient than fixing them one at a time reactively.
