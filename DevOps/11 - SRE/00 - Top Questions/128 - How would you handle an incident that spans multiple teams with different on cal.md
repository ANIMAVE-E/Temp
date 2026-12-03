# How would you handle an incident that spans multiple teams with different on call schedules

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-handle-an-incident-that-spans-multiple-teams-with-different-on-call-schedules

#### **Interviewer:**

How would you handle an incident that spans multiple teams with different on call schedules?

#### **Himanshu:**

Designate one incident commander to coordinate across all involved teams rather than letting each team run its own separate response.

That commander pages the right on call person from each affected team and keeps the overall response unified.

#### **Interviewer:**

Why is a single coordinating commander so important when several teams each have their own separate on call responders?

#### **Himanshu:**

- Without central coordination each team can investigate in isolation without sharing critical findings
- A single commander maintains one coherent timeline rather than several conflicting partial pictures
- Coordination also avoids duplicated effort across teams working the same underlying problem separately

#### **Interviewer:**

How would you quickly identify and reach the right on call person from each affected team during a fast moving incident?

#### **Himanshu:**

A shared on call directory or paging tool covering every team lets the commander page the right person immediately.

Without that shared visibility precious time gets lost simply figuring out who to even contact from each team.

#### **Interviewer:**

Would you expect every involved team's on call responder to stay engaged for the full duration of a cross team incident?

#### **Himanshu:**

Not necessarily once a team's specific portion is resolved they can step back while others continue their own investigation.

The commander tracks which teams are still actively needed rather than keeping everyone engaged the entire time unnecessarily.

#### **Interviewer:**

Have you coordinated a cross team incident where multiple different on call schedules had to work together effectively?

#### **Himanshu:**

Yes a database issue affected three separate services each with their own on call rotation and no shared coordination existed.

Acting as commander and pulling in each team's on call person directly kept the response coherent rather than fragmented.

That incident directly led to building a shared on call directory so future cross team incidents would coordinate faster.
