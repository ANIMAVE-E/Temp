# What is the difference between mean time to recovery and mean time between failures

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-mean-time-to-recovery-and-mean-time-between-failures

#### **Interviewer:**

What is the difference between mean time to recovery and mean time between failures?

#### **Himanshu:**

Recovery time measures how fast a team restores service after a failure while between failures measures how often failures happen at all.

One reflects response speed and the other reflects the underlying stability of the system itself.

#### **Interviewer:**

Why is it important to track both metrics rather than optimizing for just one of them?

#### **Himanshu:**

- A team could recover incredibly fast from failures that happen constantly and still deliver a poor experience
- A team could also rarely fail yet recover terribly slowly the one time something does break
- Tracking both together gives a complete picture of how reliable the service truly is

#### **Interviewer:**

Which of these two metrics would you say is harder to improve in practice?

#### **Himanshu:**

Mean time between failures tends to be harder since it often requires deeper architectural change not just process fixes.

Recovery time improvements are usually more tactical while stability improvements touch fundamental design choices.

#### **Interviewer:**

Could a team focus so hard on recovery speed that they neglect improving stability itself?

#### **Himanshu:**

Yes it happens when fast recovery becomes a crutch that removes urgency around fixing the root instability.

Healthy teams treat fast recovery as a safety net rather than a substitute for building a more stable system.

#### **Interviewer:**

Have you seen a team over rely on recovery speed instead of addressing recurring underlying failures?

#### **Himanshu:**

Yes a team got so good at rolling back bad deploys that nobody pushed to fix the flaky test suite causing them.

Once we tracked mean time between failures separately the pattern became obvious and the root cause finally got fixed.

It showed me why both metrics need visibility rather than letting one hide problems in the other.
