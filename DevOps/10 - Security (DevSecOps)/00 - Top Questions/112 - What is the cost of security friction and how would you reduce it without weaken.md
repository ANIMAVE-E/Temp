# What is the cost of security friction and how would you reduce it without weakening controls

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-cost-of-security-friction-and-how-would-you-reduce-it-without-weakening-controls

#### **Interviewer:**

What is the cost of security friction and how would you reduce it without weakening controls?

#### **Himanshu:**

Excessive friction slows real work and pushes people toward workarounds that quietly undermine the very controls meant to protect them.

Reducing it without weakening controls means automating enforcement so the control still applies but with far less manual burden.

#### **Interviewer:**

Why would a workaround born from excessive friction be worse than having no control there at all?

#### **Himanshu:**

- A missing control is at least a known and visible gap someone can consciously plan around
- A workaround creates a false sense of protection while the control is quietly being bypassed
- That hidden gap is often more dangerous since nobody realizes the real protection is not truly there

#### **Interviewer:**

What would automating enforcement look like for a control that used to require manual approval every time?

#### **Himanshu:**

Replacing a manual approval step with an automated policy check that only escalates to a human for a truly ambiguous case.

That shift keeps the control meaningfully enforced while removing the routine friction from the overwhelming majority of cases.

#### **Interviewer:**

Would you consider some amount of friction always acceptable or should it always be minimized wherever possible?

#### **Himanshu:**

Some friction on truly high risk actions is worth keeping deliberately since the cost of a mistake there is truly severe.

The goal is minimizing unnecessary friction specifically rather than treating all friction as inherently bad regardless of context.

#### **Interviewer:**

Have you reduced real security friction on a team without weakening the underlying controls in the process?

#### **Himanshu:**

Yes automating a previously manual approval step for routine low risk changes cut friction dramatically for the common case.

The control itself stayed just as strong since automation enforced it consistently rather than depending on a human remembering to check.

That change reduced workaround temptation significantly since the fast automated path became far easier than trying to bypass it.
