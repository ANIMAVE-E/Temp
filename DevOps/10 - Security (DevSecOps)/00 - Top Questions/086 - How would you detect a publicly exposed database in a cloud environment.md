# How would you detect a publicly exposed database in a cloud environment

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-detect-a-publicly-exposed-database-in-a-cloud-environment

#### **Interviewer:**

How would you detect a publicly exposed database in a cloud environment?

#### **Himanshu:**

Running continuous scanning checking every database instance's network configuration against expected private access only.

Any instance found reachable from the public internet gets flagged immediately for urgent review.

#### **Interviewer:**

Why does this specific check deserve continuous scanning rather than a periodic manual review?

#### **Himanshu:**

- A database exposed even briefly is enough time for an automated scanner on the internet to find it
- Waiting for a periodic review could leave real exposure sitting undetected for days or weeks
- Continuous scanning catches the exposure within minutes rather than at the next scheduled check

#### **Interviewer:**

What would you do the moment continuous scanning flagged a publicly exposed database?

#### **Himanshu:**

Restricting network access immediately as the first response before investigating how the exposure happened.

Speed matters most here since every additional minute of exposure increases the real risk of discovery by an attacker.

#### **Interviewer:**

Would you investigate root cause before or after restricting access to the exposed database?

#### **Himanshu:**

After. Closing the exposure takes priority and root cause investigation happens once the immediate danger is contained.

Reversing that order would leave real exposure open longer purely to satisfy investigative curiosity first.

#### **Interviewer:**

Have you caught a real publicly exposed database through automated scanning before it was exploited?

#### **Himanshu:**

Yes a scan flagged a database accidentally left with public network access shortly after a configuration change.

Restricting access within minutes of the alert avoided what could have become a serious real data exposure incident.

It reinforced why continuous automated scanning matters far more than trusting configuration to always be set correctly.
