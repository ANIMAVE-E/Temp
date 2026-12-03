# What is RTO and how is it different from RPO

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-rto-and-how-is-it-different-from-rpo

#### **Interviewer:**

What is RTO and how is it different from RPO?

#### **Himanshu:**

RTO stands for recovery time objective and it measures how long a system can stay down before recovery must complete.

RPO measures acceptable data loss while RTO measures acceptable downtime so they answer two different questions.

#### **Interviewer:**

Why do teams need to track both of these targets rather than just picking whichever feels more important?

#### **Himanshu:**

- A tight RTO with a loose RPO still leaves the business exposed to significant data loss
- A tight RPO with a loose RTO still leaves users facing extended downtime during recovery
- Both together define what a truly acceptable disaster recovery outcome looks like

#### **Interviewer:**

What kind of infrastructure investment does a very tight RTO typically require?

#### **Himanshu:**

Warm or hot standby infrastructure ready to take over immediately rather than being provisioned from scratch during the event.

The tighter the RTO the more that standby infrastructure needs to be already running rather than built on demand.

#### **Interviewer:**

How would you determine an appropriate RTO for a specific business critical service?

#### **Himanshu:**

Calculate the business cost of downtime per hour and weigh that against the cost of infrastructure needed to hit a tighter target.

That cost comparison usually gives a clear defensible number rather than picking an arbitrary target.

#### **Interviewer:**

Have you had to design infrastructure specifically to meet an aggressive RTO for a critical service?

#### **Himanshu:**

Yes a payments service needed under five minutes of downtime which required a hot standby ready to take traffic instantly.

Building and testing that standby setup was expensive but the cost of extended payment downtime justified it easily.

That project showed how directly RTO requirements translate into concrete and sometimes costly infrastructure decisions.
