# How would you assess the reliability risk of a new dependency before adopting it

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-assess-the-reliability-risk-of-a-new-dependency-before-adopting-it

#### **Interviewer:**

How would you assess the reliability risk of a new dependency before adopting it?

#### **Himanshu:**

Check the dependency's own historical uptime support responsiveness and how well it fits your fallback strategy.

Understanding what happens to your system if that new dependency fails is the core of this whole assessment.

#### **Interviewer:**

Why is understanding the failure scenario more important than simply checking the dependency's advertised uptime number?

#### **Himanshu:**

- An advertised uptime number rarely reflects real world behavior under your specific traffic patterns
- What matters most is how your own system behaves when that dependency inevitably has a bad day
- A dependency with modest uptime but a clean failure mode can be safer than one with great uptime and no fallback

#### **Interviewer:**

What would you do if a critical new dependency had no reasonable fallback option available at all?

#### **Himanshu:**

Weigh that risk explicitly against the value the dependency provides rather than adopting it without acknowledging the gap.

Sometimes the value justifies the risk but that should be a deliberate informed decision rather than an oversight.

#### **Interviewer:**

How would you monitor a newly adopted dependency differently compared to one that has been in production for years?

#### **Himanshu:**

Watch it more closely at first since its real world failure patterns are not yet well understood by your team.

That extra scrutiny can relax over time as confidence builds through real production experience with the dependency.

#### **Interviewer:**

Have you assessed a new dependency and decided against adopting it because the reliability risk was too high?

#### **Himanshu:**

Yes a promising third party service had no meaningful fallback path and a history of unannounced breaking changes.

We chose a less feature rich but more stable alternative instead and avoided what likely would have been a painful dependency.

That decision reinforced why reliability risk deserves real weight even against otherwise compelling feature tradeoffs.
