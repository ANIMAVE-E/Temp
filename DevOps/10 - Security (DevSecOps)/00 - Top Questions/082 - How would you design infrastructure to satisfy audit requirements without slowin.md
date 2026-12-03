# How would you design infrastructure to satisfy audit requirements without slowing down engineering

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-design-infrastructure-to-satisfy-audit-requirements-without-slowing-down-engineering

#### **Interviewer:**

How would you design infrastructure to satisfy audit requirements without slowing down engineering?

#### **Himanshu:**

Building compliance controls directly into automated pipelines rather than as separate manual gates engineers must navigate.

Audit evidence gets generated automatically as a byproduct of normal work rather than requiring extra manual effort.

#### **Interviewer:**

Why would automating compliance evidence collection matter so much for engineering velocity specifically?

#### **Himanshu:**

- Manual evidence gathering pulls engineers away from actual feature and reliability work
- Automated collection happens continuously without anyone needing to remember to do it
- That continuous collection also produces more reliable evidence than a rushed manual effort right before an audit

#### **Interviewer:**

What would a concrete example of this automated evidence collection look like in real practice?

#### **Himanshu:**

Access reviews generated automatically from IAM data rather than someone manually compiling a spreadsheet before an audit.

That automation turns a periodic dreaded task into a continuously available report requiring no extra manual work.

#### **Interviewer:**

Would you ever accept some engineering friction as a necessary tradeoff for stronger compliance controls?

#### **Himanshu:**

Occasionally for a truly high risk control where the friction is proportionate to the real risk being addressed.

The goal is minimizing unnecessary friction rather than eliminating every bit of friction regardless of its actual justification.

#### **Interviewer:**

Have you designed a real system where compliance and engineering velocity coexisted well together?

#### **Himanshu:**

Yes automating access reviews and audit logging meant engineers barely noticed the compliance requirements in their daily work.

Audit preparation that used to take weeks of manual effort became mostly a matter of pulling already generated reports.

That shift proved compliance and engineering speed did not have to be in real conflict with each other.
