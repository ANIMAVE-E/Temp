# What is a runbook and why is it critical for on call response

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-runbook-and-why-is-it-critical-for-on-call-response

#### **Interviewer:**

What is a runbook and why is it critical for on call response?

#### **Himanshu:**

A runbook is a documented step by step procedure for diagnosing and resolving a specific known problem.

It is critical because it lets any on call engineer respond quickly without depending on one specific person's memory.

#### **Interviewer:**

Why does removing that dependency on one person's memory matter so much for on call response?

#### **Himanshu:**

- That one person is not always available when the problem happens
- Institutional knowledge trapped in someone's head disappears if they leave the team
- A written runbook spreads confidence and speed across the entire rotation instead of one individual

#### **Interviewer:**

What makes a runbook truly useful during a stressful live incident versus just being documentation?

#### **Himanshu:**

Clear numbered steps specific commands to run and explicit decision points for when to escalate further.

A useful runbook reads like a checklist someone half asleep at three in the morning can still follow correctly.

#### **Interviewer:**

How would you keep a large library of runbooks from going stale over time?

#### **Himanshu:**

Review and update runbooks after every incident where they were used and flag any that turned out to be wrong.

Runbooks tied to systems that change frequently need a scheduled review even without a triggering incident.

#### **Interviewer:**

Have you seen a good runbook make a real difference during a stressful on call incident?

#### **Himanshu:**

Yes a new engineer resolved a database failover correctly at two in the morning purely by following an existing runbook.

Without that document the incident likely would have taken far longer and needed an experienced engineer paged in.

That moment convinced me runbooks are one of the highest leverage investments a team can make in reliability.
