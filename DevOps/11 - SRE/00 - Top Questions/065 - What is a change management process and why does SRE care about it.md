# What is a change management process and why does SRE care about it

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-change-management-process-and-why-does-sre-care-about-it

#### **Interviewer:**

What is a change management process and why does SRE care about it?

#### **Himanshu:**

Change management is the structured process for reviewing and approving changes before they reach production.

SRE cares because most incidents trace back to a change so managing that risk directly protects reliability.

#### **Interviewer:**

Why do most incidents trace back to a change rather than to a system simply degrading on its own over time?

#### **Himanshu:**

- Systems tend to be stable until something actively disturbs their current working state
- A change introduces new code new configuration or new infrastructure that has not yet been proven stable
- That newness is exactly where unexpected interactions and bugs tend to surface first

#### **Interviewer:**

What would a lightweight but still effective change management process look like for a fast moving team?

#### **Himanshu:**

A quick peer review a clear rollback plan and a defined low traffic deployment window for risky changes.

Lightweight does not mean careless it means removing unnecessary friction while keeping the essential safety checks.

#### **Interviewer:**

How would you avoid change management slowing a team down so much that it becomes a bottleneck?

#### **Himanshu:**

Scale the review rigor to the risk of the change rather than applying the same heavy process to everything.

A trivial low risk change should move through review far faster than a major infrastructure migration.

#### **Interviewer:**

Have you seen a change management process directly prevent an incident from reaching production?

#### **Himanshu:**

Yes a peer reviewer caught a misconfigured database migration before it shipped that would have caused significant data loss.

That single catch justified the entire review process for the whole team for months afterward.

It reinforced why even a lightweight review step consistently pays for itself over time.
