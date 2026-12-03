# How would you detect unauthorized access using audit logs

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-detect-unauthorized-access-using-audit-logs

#### **Interviewer:**

How would you detect unauthorized access using audit logs?

#### **Himanshu:**

Looking for access patterns that deviate from a known baseline like an unusual location time or resource.

Automated alerting on specific high risk patterns catches suspicious activity faster than manual log review ever could.

#### **Interviewer:**

Why would establishing a baseline of normal behavior matter for detecting unauthorized access?

#### **Himanshu:**

- Without a baseline every access attempt looks equally unremarkable
- A baseline gives a reference point to judge whether something is truly unusual
- That comparison is what turns raw log data into a meaningful detection signal

#### **Interviewer:**

What specific pattern would you consider a strong signal of unauthorized access worth investigating immediately?

#### **Himanshu:**

A successful login from a truly unusual location shortly after several failed attempts from elsewhere.

That combination of failed attempts followed by success is a classic signature worth flagging automatically.

#### **Interviewer:**

Would you rely purely on automated detection or still have someone manually review audit logs periodically?

#### **Himanshu:**

Both matter. Automated detection catches known patterns quickly while manual review can spot something novel automation missed.

Relying purely on automation risks missing a brand new attack pattern nobody has built a rule for yet.

#### **Interviewer:**

Have you detected a real unauthorized access attempt through audit log analysis?

#### **Himanshu:**

Yes an automated alert flagged a login from an unusual location immediately following a burst of failed attempts.

Investigating that alert confirmed a real unauthorized access attempt that had not yet succeeded fully.

Locking that account down immediately prevented what could have become a real compromise.
