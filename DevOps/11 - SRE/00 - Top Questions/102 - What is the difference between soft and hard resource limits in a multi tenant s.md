# What is the difference between soft and hard resource limits in a multi tenant system

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-soft-and-hard-resource-limits-in-a-multi-tenant-system

#### **Interviewer:**

What is the difference between soft and hard resource limits in a multi tenant system?

#### **Himanshu:**

A soft limit is a target that can be exceeded temporarily while a hard limit is a strict boundary that cannot be crossed.

Soft limits give flexibility for short bursts while hard limits guarantee a strict ceiling protecting the overall system.

#### **Interviewer:**

Why would a system use both types of limits together rather than relying on just one kind for every resource?

#### **Himanshu:**

- Soft limits allow reasonable flexibility for short bursts without immediately penalizing normal usage variation
- Hard limits provide an absolute safety net preventing any tenant from ever exceeding a dangerous threshold
- Together they balance practical flexibility against a firm guaranteed boundary for system safety

#### **Interviewer:**

What would happen when a workload exceeds its soft limit but stays within its hard limit?

#### **Himanshu:**

Typically a warning or throttling kicks in without outright stopping the workload since the hard boundary has not been crossed.

That graduated response gives operators visibility before the situation becomes a firm resource violation.

#### **Interviewer:**

How would you decide where to set the gap between a workload's soft limit and its hard limit?

#### **Himanshu:**

Base the gap on how much natural variation the workload typically experiences during normal healthy operation.

Too narrow a gap triggers false alarms constantly while too wide a gap delays useful early warning signals.

#### **Interviewer:**

Have you tuned the gap between soft and hard limits for a workload that was triggering too many false alerts?

#### **Himanshu:**

Yes a workload with naturally bursty traffic kept tripping its soft limit even during completely normal operation.

Widening that gap based on real historical variation eliminated the false alerts while still preserving a meaningful hard boundary.

That tuning made the alerting trustworthy again instead of something the team had started ignoring out of fatigue.
