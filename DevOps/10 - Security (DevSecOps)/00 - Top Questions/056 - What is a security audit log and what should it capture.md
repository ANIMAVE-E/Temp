# What is a security audit log and what should it capture

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-a-security-audit-log-and-what-should-it-capture

#### **Interviewer:**

What is a security audit log and what should it capture?

#### **Himanshu:**

A security audit log records who did what to which resource and when across a system.

It should capture the actor the action the target resource the outcome and a precise timestamp for each event.

#### **Interviewer:**

Why does capturing all five of those specific fields matter rather than just a general description of what happened?

#### **Himanshu:**

- Missing the actor makes it impossible to know who was truly responsible
- Missing the outcome leaves unclear whether an attempted action succeeded at all
- A vague description without structured fields is far harder to search and correlate later

#### **Interviewer:**

Would you log every single read operation or only actions that change something?

#### **Himanshu:**

For most systems logging changes matters most since reads generate overwhelming volume with less individual value.

A truly sensitive resource might still warrant logging reads too depending on what it protects.

#### **Interviewer:**

How would you protect the audit log itself from being tampered with by someone trying to cover their tracks?

#### **Himanshu:**

Writing it to an append only destination kept separate from the systems it is auditing.

If the log lived on the same system being audited a compromised actor could simply erase their own trail.

#### **Interviewer:**

Have you relied on a real audit log to investigate unauthorized activity?

#### **Himanshu:**

Yes an audit log let us reconstruct exactly which account accessed a sensitive resource during a suspicious window.

That precise reconstruction would have been impossible without the structured fields the log had been capturing all along.

It reinforced why investing in proper audit logging matters well before an incident requires using it.
