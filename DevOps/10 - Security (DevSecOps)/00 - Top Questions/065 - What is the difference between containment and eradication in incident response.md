# What is the difference between containment and eradication in incident response

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-containment-and-eradication-in-incident-response

#### **Interviewer:**

What is the difference between containment and eradication in incident response?

#### **Himanshu:**

Containment stops an incident from spreading further while eradication removes the actual root cause entirely.

Containment buys time and limits damage while eradication is the real permanent fix underneath it.

#### **Interviewer:**

Why would you prioritize containment before eradication rather than jumping straight to a full fix?

#### **Himanshu:**

- Containment can happen quickly stopping ongoing damage immediately
- A full root cause fix often takes real investigation and time to get right
- Prioritizing containment first limits harm while the deeper fix is still being worked out

#### **Interviewer:**

What would premature eradication without proper containment first risk in practice?

#### **Himanshu:**

Removing evidence needed to fully understand the incident before containment has stopped active damage.

That risk is exactly why the standard order matters rather than rushing straight to a permanent fix.

#### **Interviewer:**

Would you ever skip containment and go directly to eradication for a real incident?

#### **Himanshu:**

Rarely for anything actively spreading. A contained but unfixed problem is safer than an uncontained one.

The one exception might be a trivial isolated issue where containment and eradication happen as the same single step.

#### **Interviewer:**

Have you handled a real incident where containment and eradication were clearly distinct separate steps?

#### **Himanshu:**

Yes a compromised credential was immediately revoked for containment while the actual root cause investigation continued separately.

Eradication came later once we understood exactly how that credential had been compromised in the first place.

Separating those two steps let us stop the bleeding immediately without rushing the deeper investigation.
