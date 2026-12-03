# What is the difference between proactive and reactive monitoring

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-proactive-and-reactive-monitoring

#### **Interviewer:**

What is the difference between proactive and reactive monitoring?

#### **Himanshu:**

Reactive monitoring alerts once something has already broken and users are already affected.

Proactive monitoring watches leading indicators trying to catch a problem before it reaches that point.

#### **Interviewer:**

What kind of signal would a proactive monitoring approach specifically look for?

#### **Himanshu:**

- Resource saturation trending toward a limit before it gets hit
- A slow gradual increase in latency well before it crosses an alerting threshold
- Anything trending in a concerning direction rather than a hard binary failure

#### **Interviewer:**

Why is purely reactive monitoring not sufficient on its own for a mature operations practice?

#### **Himanshu:**

It only ever tells you after users have already been affected which limits how much damage you can prevent.

Proactive signals give a real chance to intervene before that user impact happens at all.

#### **Interviewer:**

Would you replace reactive monitoring entirely with proactive monitoring given this advantage?

#### **Himanshu:**

No both remain necessary since not every failure has a useful leading indicator worth watching.

Reactive monitoring stays the essential safety net catching whatever proactive signals miss.

#### **Interviewer:**

Have you caught a real problem proactively before it caused any actual user impact?

#### **Himanshu:**

Yes a slow memory leak was caught through a proactive trend alert well before it caused an outright crash.

Restarting the affected service on our own schedule avoided what would have eventually become a real outage.

Without that proactive signal we would have only found out once the service crashed outright under real load.
