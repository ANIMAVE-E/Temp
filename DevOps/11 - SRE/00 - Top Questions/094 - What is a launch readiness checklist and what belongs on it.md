# What is a launch readiness checklist and what belongs on it

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-launch-readiness-checklist-and-what-belongs-on-it

#### **Interviewer:**

What is a launch readiness checklist and what belongs on it?

#### **Himanshu:**

A launch readiness checklist is a standardized list of reliability requirements a service must meet before going live.

It typically includes monitoring alerting runbooks capacity validation and a clear on call owner assigned to the service.

#### **Interviewer:**

Why is a standardized checklist better than relying on each team to remember what reliability work they need to do?

#### **Himanshu:**

- Memory and good intentions are unreliable especially under launch deadline pressure
- A standardized list ensures consistency across every team's launches rather than varying by individual habit
- It also gives a shared vocabulary for what readiness means across the whole organization

#### **Interviewer:**

Would every item on a launch readiness checklist apply equally to every kind of service being launched?

#### **Himanshu:**

Not exactly a low risk internal tool needs a lighter checklist than a customer facing revenue critical service.

Tiering the checklist by risk level keeps it useful without becoming unnecessary bureaucracy for lower stakes launches.

#### **Interviewer:**

How would you keep a launch readiness checklist from becoming a box checking exercise nobody takes seriously?

#### **Himanshu:**

Tie each item to a real incident history so the team understands why that specific requirement exists at all.

Context behind each item makes the checklist feel meaningful rather than an arbitrary bureaucratic hurdle to clear.

#### **Interviewer:**

Have you used a launch readiness checklist that caught a real gap before a service went live?

#### **Himanshu:**

Yes a checklist item about load testing caught that a new service had never been tested beyond light development traffic.

Running that missing load test before launch revealed a scaling bottleneck that would have caused an outage on day one.

It was a clear demonstration of why the checklist earns its place even when teams feel confident without it.
