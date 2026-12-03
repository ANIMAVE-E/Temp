# What is the difference between primary and secondary on call responders

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-primary-and-secondary-on-call-responders

#### **Interviewer:**

What is the difference between primary and secondary on call responders?

#### **Himanshu:**

The primary responder gets paged first and owns initial investigation while the secondary backs them up if needed.

Secondary typically gets paged automatically if the primary does not acknowledge within a defined time window.

#### **Interviewer:**

Why does having a defined secondary matter so much rather than relying only on a single primary responder?

#### **Himanshu:**

- A single responder could be unreachable due to a dead phone or unexpected unavailability
- A secondary provides a safety net ensuring an incident never goes fully unanswered
- It also gives the primary someone to escalate to for a second opinion on a tricky problem

#### **Interviewer:**

What would the secondary responder typically do while the primary is actively handling an incident normally?

#### **Himanshu:**

Stay available and ready to step in rather than actively working the same problem unless specifically asked to help.

That standby role avoids duplicated effort while still providing immediate backup if the primary needs it.

#### **Interviewer:**

How would you decide the acknowledgment timeout that triggers escalation from primary to secondary?

#### **Himanshu:**

Balance giving the primary enough time to respond normally against not leaving an incident unanswered too long.

A common range is five to fifteen minutes though the right number depends on the service's specific severity tolerance.

#### **Interviewer:**

Have you seen the primary and secondary on call structure prevent an incident from going unanswered?

#### **Himanshu:**

Yes a primary responder's phone died overnight and the secondary was paged automatically within the defined timeout window.

Without that secondary safety net the incident could have gone unanswered for hours until someone happened to notice.

It was a clear real world validation of why that backup structure matters even when it rarely gets used.
