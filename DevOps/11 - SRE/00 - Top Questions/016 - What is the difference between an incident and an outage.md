# What is the difference between an incident and an outage

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-an-incident-and-an-outage

#### **Interviewer:**

What is the difference between an incident and an outage?

#### **Himanshu:**

An outage specifically means a service is completely unavailable while an incident is the broader category of any problem.

Every outage is an incident but plenty of incidents like partial degradation never become a full outage.

#### **Interviewer:**

Why does keeping this distinction clear matter for how a team communicates during a problem?

#### **Himanshu:**

- Calling every incident an outage overstates the severity and causes unnecessary panic
- Precise language helps stakeholders calibrate how urgently to respond to a given update
- Clear terms also make postmortem data more accurate when comparing incidents over time

#### **Interviewer:**

Could you give an example of an incident that was not technically an outage?

#### **Himanshu:**

A checkout page that loads slowly but still completes purchases is an incident without being a full outage.

Users are affected and an SLO may be breached even though the service never went fully down.

#### **Interviewer:**

Would your incident response process differ depending on whether it is a full outage or a partial incident?

#### **Himanshu:**

The urgency and staffing usually scale with severity so a full outage typically pulls in more people faster.

The underlying process of declaring assigning and resolving stays the same regardless of the specific severity level.

#### **Interviewer:**

Have you seen confusion between these two terms cause a real communication problem during an incident?

#### **Himanshu:**

Yes a status page labeled a partial degradation as a full outage and customer support was flooded with panicked calls.

Correcting the terminology on the status page immediately reduced the volume of confused customer inquiries.

It was a small wording fix but it made a real difference in how customers reacted to the update.
