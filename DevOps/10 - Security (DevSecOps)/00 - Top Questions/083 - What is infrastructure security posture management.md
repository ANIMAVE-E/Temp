# What is infrastructure security posture management

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-infrastructure-security-posture-management

#### **Interviewer:**

What is infrastructure security posture management?

#### **Himanshu:**

It continuously assesses cloud infrastructure configuration against security best practices flagging deviations automatically.

The goal is catching a misconfiguration proactively rather than discovering it only after something goes wrong.

#### **Interviewer:**

Why does continuous assessment matter more than a periodic manual configuration review?

#### **Himanshu:**

- Cloud environments change constantly as new resources get created and modified
- A periodic review only catches the state of things at that specific moment
- Continuous assessment catches drift the moment it happens rather than weeks later

#### **Interviewer:**

What would a typical finding from a posture management tool look like in practice?

#### **Himanshu:**

A storage bucket lacking encryption or a security group allowing broader access than intended.

Each finding usually comes with a specific recommended remediation rather than just a vague warning.

#### **Interviewer:**

Would you automatically remediate every finding a posture management tool surfaces?

#### **Himanshu:**

For low risk well understood findings automatic remediation makes sense while higher risk ones deserve human review first.

That balance avoids both alert fatigue from manual review and the risk of an automated fix causing unintended disruption.

#### **Interviewer:**

Have you used a posture management tool to catch a real misconfiguration before it caused harm?

#### **Himanshu:**

Yes a posture management scan flagged a resource with overly permissive access shortly after it was created.

Fixing it within the same day avoided what could have become a real exposure if left unnoticed for weeks.

It reinforced why continuous posture assessment matters far more than periodic manual audits alone.
