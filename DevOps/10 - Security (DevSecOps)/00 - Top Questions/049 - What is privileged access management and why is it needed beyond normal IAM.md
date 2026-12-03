# What is privileged access management and why is it needed beyond normal IAM

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-privileged-access-management-and-why-is-it-needed-beyond-normal-iam

#### **Interviewer:**

What is privileged access management and why is it needed beyond normal IAM?

#### **Himanshu:**

PAM adds extra controls specifically around highly sensitive administrative access beyond what standard IAM provides.

It exists because the small set of privileged accounts pose disproportionate risk compared to normal user accounts.

#### **Interviewer:**

Why would that small set of privileged accounts deserve extra controls beyond regular IAM policies?

#### **Himanshu:**

- A compromised privileged account can cause far more damage than a compromised regular one
- Privileged accounts are a more attractive target for an attacker specifically because of that outsized power
- Extra controls like session recording and approval workflows reduce that concentrated risk

#### **Interviewer:**

What specific extra controls would a PAM solution typically add on top of standard IAM?

#### **Himanshu:**

Session recording just in time access grants and requiring explicit approval before privileged access gets used.

Those controls create both a deterrent and an audit trail standard IAM alone usually does not provide.

#### **Interviewer:**

Would every organization need a dedicated PAM tool or does standard IAM suffice for smaller teams?

#### **Himanshu:**

A very small team with few privileged accounts might manage with disciplined standard IAM and manual review.

A larger organization with many privileged accounts benefits significantly from dedicated PAM tooling at that scale.

#### **Interviewer:**

Have you implemented PAM controls for a real system and did they catch anything standard IAM would have missed?

#### **Himanshu:**

Yes session recording for privileged database access once revealed an admin running an unexpected manual query.

That visibility let us investigate immediately rather than discovering the action only after the fact through other means.

Standard IAM alone would have granted the access without ever capturing what was done with it afterward.
