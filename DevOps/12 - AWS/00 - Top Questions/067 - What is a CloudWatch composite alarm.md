# What is a CloudWatch composite alarm

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-cloudwatch-composite-alarm

#### **Interviewer:**

What is a CloudWatch composite alarm?

#### **Himanshu:**

A composite alarm combines multiple individual alarms into one rule triggering only when their combined logical condition is met.

It lets you express more nuanced conditions than any single metric based alarm could capture on its own.

#### **Interviewer:**

Why would combining multiple alarms into one composite condition be more useful than alerting on each one independently?

#### **Himanshu:**

- A single struggling metric might be noise while several struggling together signals a real problem
- Composite alarms reduce alert fatigue by consolidating related signals into one meaningful notification
- That consolidation better reflects how real incidents often involve multiple correlated symptoms at once

#### **Interviewer:**

Could you give an example scenario where a composite alarm would be more appropriate than several separate alarms?

#### **Himanshu:**

Triggering only when both elevated error rate and elevated latency occur together rather than alerting on either alone.

That combination filters out a transient blip in just one metric while still catching a truly correlated problem.

#### **Interviewer:**

Would you use composite alarms for every alerting scenario or reserve them for specific situations?

#### **Himanshu:**

Reserve them for situations where combining conditions truly reduces noise rather than adding unnecessary complexity everywhere.

Simple single metric alarms remain perfectly appropriate for straightforward clear cut alerting needs.

#### **Interviewer:**

Have you built a composite alarm that reduced noisy alerting compared to separate individual alarms?

#### **Himanshu:**

Yes separate alarms on CPU and memory individually fired constantly during normal variance and were largely ignored by the team.

Combining them into a composite alarm requiring both conditions simultaneously cut false alerts dramatically while still catching real problems.

That change restored the team's trust in alerts after months of them being routinely dismissed as noise.
