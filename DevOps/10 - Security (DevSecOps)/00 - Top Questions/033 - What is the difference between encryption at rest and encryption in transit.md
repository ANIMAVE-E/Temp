# What is the difference between encryption at rest and encryption in transit

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-encryption-at-rest-and-encryption-in-transit

#### **Interviewer:**

What is the difference between encryption at rest and encryption in transit?

#### **Himanshu:**

Encryption at rest protects data while it sits stored on disk.

Encryption in transit protects data while it moves across a network between two points.

#### **Interviewer:**

Why would you need both rather than treating either one as sufficient protection on its own?

#### **Himanshu:**

- Data can be intercepted while traveling even if it stays perfectly encrypted once stored
- Data can be stolen directly from storage even if every network connection was fully encrypted
- Each protects a different stage of the data's lifecycle

#### **Interviewer:**

What would encryption at rest alone fail to protect against?

#### **Himanshu:**

Someone intercepting network traffic between a client and the server storing that data.

The data could sit safely encrypted on disk while still traveling in plain text across the network.

#### **Interviewer:**

Would you consider disk level encryption sufficient for encryption at rest or is more needed?

#### **Himanshu:**

Disk level encryption protects against physical theft but application level encryption adds protection against a broader set of scenarios.

Layering both gives stronger coverage than relying on disk encryption alone.

#### **Interviewer:**

Have you audited a real system and found a gap in either type of encryption?

#### **Himanshu:**

Yes an internal service had encryption at rest configured correctly but was sending data over plain unencrypted connections internally.

Enabling encryption in transit for that internal traffic closed a gap that had gone unnoticed for a long time.

It reinforced why both need explicit review rather than assuming one implies the other.
