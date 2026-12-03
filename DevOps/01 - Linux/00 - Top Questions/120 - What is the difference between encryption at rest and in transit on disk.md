# What is the difference between encryption at rest and in transit on disk

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-encryption-at-rest-and-in-transit-on-disk

#### **Interviewer:**

What is the difference between encryption at rest and encryption in transit?

#### **Himanshu:**

Encryption at rest protects data while it is stored on disk in a database or in a backup.

Encryption in transit protects data while it is moving between two points over a network connection.

#### **Interviewer:**

Can you give concrete examples of each?

#### **Himanshu:**

- At rest LUKS disk encryption encrypted database columns and encrypted backup archives
- In transit TLS for HTTPS traffic SSH for remote access and an encrypted VPN tunnel between two data centers

A production system typically needs both since they protect against different threats.

#### **Interviewer:**

What threat does each one specifically protect against that the other does not?

#### **Himanshu:**

Encryption at rest protects against someone gaining physical or filesystem level access to storage.

A stolen disk or an improperly decommissioned drive.

Encryption in transit protects against someone intercepting traffic on the network itself.

#### **Interviewer:**

Is there a point where data is neither at rest nor in transit and does encryption cover that too?

#### **Himanshu:**

Yes data actively being processed in memory sometimes called data in use is a third state and it is the hardest one to protect.

Most systems accept some exposure at this stage and focus their encryption effort on at rest and in transit.

#### **Interviewer:**

Have you seen a real gap where one of these was missing and it mattered?

#### **Himanshu:**

Yes an internal service to service connection within our own network was running over plain HTTP unencrypted.

The reasoning was that it was internal traffic and therefore trusted.

A security review flagged it since internal network segments are not automatically safe from a compromised host on the same segment.
