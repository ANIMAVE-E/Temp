# What is disaster recovery and how does it differ from high availability

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-disaster-recovery-and-how-does-it-differ-from-high-availability

#### **Interviewer:**

What is disaster recovery and how does it differ from high availability?

#### **Himanshu:**

Disaster recovery is the plan for restoring service after a catastrophic event like a full region outage or data loss.

High availability keeps a system running through smaller routine failures while disaster recovery handles far larger events.

#### **Interviewer:**

Why can a system with strong high availability still lack a proper disaster recovery plan?

#### **Himanshu:**

- High availability typically protects against component or zone level failure not a full region outage
- A disaster recovery plan requires separate infrastructure and processes beyond routine redundancy
- Teams often assume high availability covers everything and never build the larger disaster plan

#### **Interviewer:**

What does a disaster recovery plan typically need to define beyond just having backups?

#### **Himanshu:**

Clear recovery targets a tested restoration process and defined roles for who executes the plan during a real event.

Backups alone are not a plan without a tested process for restoring service from them under real pressure.

#### **Interviewer:**

How would you validate that a disaster recovery plan would hold up during a real catastrophic event?

#### **Himanshu:**

Run a full disaster recovery drill simulating the actual scenario rather than just reviewing the plan on paper.

Drills reveal gaps in tooling access and process that a written plan alone would never expose.

#### **Interviewer:**

Have you run or participated in a disaster recovery drill that revealed a gap in the plan?

#### **Himanshu:**

Yes a simulated region failure drill revealed that key credentials needed for recovery were stored in the failed region itself.

Fixing that single gap before a real disaster happened likely saved the team from a much longer real recovery process.

That drill made clear why disaster recovery plans need testing just as much as any other critical system.
