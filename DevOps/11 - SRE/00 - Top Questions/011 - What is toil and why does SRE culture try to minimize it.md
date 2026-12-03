# What is toil and why does SRE culture try to minimize it

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-toil-and-why-does-sre-culture-try-to-minimize-it

#### **Interviewer:**

What is toil and why does SRE culture try to minimize it?

#### **Himanshu:**

Toil is manual repetitive work that scales linearly with system growth and provides no lasting engineering value.

SRE culture minimizes it because engineer time spent on toil is time not spent building durable improvements.

#### **Interviewer:**

Why does the linear scaling property matter so much when defining toil this way?

#### **Himanshu:**

- Work that scales linearly eventually consumes the whole team as the system grows
- Automatable problems left as toil become a growing tax on future engineering capacity
- Recognizing that scaling pattern early is what separates toil from a one time fix

#### **Interviewer:**

Can you give an example of a task that clearly qualifies as toil versus one that does not?

#### **Himanshu:**

Manually restarting a crashed process every time it happens is toil since it repeats without adding lasting value.

Writing a fix for the root cause of that crash is not toil since it removes the recurring work permanently.

#### **Interviewer:**

Is all manual work automatically considered toil under this definition?

#### **Himanshu:**

No some manual work like a careful one time migration requires judgment and does not repeat in the same way.

Toil specifically refers to repetitive work that could be automated rather than every manual task in general.

#### **Interviewer:**

Have you tracked toil formally on a team before and seen it drive a concrete decision?

#### **Himanshu:**

Yes a team tracked hours spent on manual deploy approvals and found it consumed nearly a full day every week.

That data justified investing in an automated approval pipeline that gave the team that day back permanently.

Measuring toil turned a vague complaint about being busy into a clear case for an engineering investment.
