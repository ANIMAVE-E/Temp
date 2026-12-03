# How would you set an appropriate SLO for a new service

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-set-an-appropriate-slo-for-a-new-service

#### **Interviewer:**

How would you set an appropriate SLO for a new service?

#### **Himanshu:**

Start by looking at what level of reliability users need rather than picking an arbitrary high number by default.

Then check what the current system can realistically sustain and negotiate a target somewhere between those two points.

#### **Interviewer:**

Why start from user need instead of simply aiming for the highest reliability number possible?

#### **Himanshu:**

- Higher reliability always costs more engineering effort and slows down feature delivery
- Users often cannot tell the difference between four nines and five nines of availability
- Matching the target to real need avoids wasting effort chasing reliability nobody notices

#### **Interviewer:**

What data would you look at to figure out what level of reliability users need?

#### **Himanshu:**

Historical incident impact support tickets and any existing measurements of how users behave during past outages.

Competitor benchmarks and industry norms for a similar type of service also help anchor a reasonable starting target.

#### **Interviewer:**

Would you set the SLO in stone once chosen or revisit it over time?

#### **Himanshu:**

Definitely revisit it since a service's usage pattern and criticality tend to change as the business evolves.

Reviewing the SLO periodically keeps it aligned with what the service and its users need today.

#### **Interviewer:**

Have you set an SLO for a brand new service before any real production data existed?

#### **Himanshu:**

Yes we picked a conservative starting target based on similar existing services then tightened it after a few months of data.

That approach avoided the trap of committing to an aggressive number before we understood the new system's real behavior.

It also gave stakeholders a clear checkpoint to revisit the target once actual traffic patterns emerged.
