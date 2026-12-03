# What is capacity planning and how does monitoring data feed into it

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-capacity-planning-and-how-does-monitoring-data-feed-into-it

#### **Interviewer:**

What is capacity planning and how does monitoring data feed into it?

#### **Himanshu:**

Capacity planning forecasts future resource needs so infrastructure can scale ahead of actual demand.

Monitoring data provides the historical usage trends that forecast is built on top of.

#### **Interviewer:**

Why would capacity planning built purely on gut feeling be risky compared to one built on real monitoring data?

#### **Himanshu:**

- Gut feeling has no objective basis and tends to miss a gradual trend building up over time
- Real historical data reveals actual growth patterns rather than assumptions
- That objective basis makes the resulting forecast far more defensible and accurate

#### **Interviewer:**

What specific monitoring data would matter most for a capacity planning forecast?

#### **Himanshu:**

Long term resource utilization trends across CPU memory storage and traffic volume over a meaningful historical window.

A window too short risks missing a seasonal pattern that meaningfully affects real capacity needs.

#### **Interviewer:**

Would you plan capacity purely from historical trend extrapolation or account for known future events too?

#### **Himanshu:**

Both matter. A known upcoming launch or seasonal event should adjust the pure trend based forecast accordingly.

Relying purely on historical extrapolation would miss a known future spike the business already anticipates.

#### **Interviewer:**

Have you used monitoring data to make a real capacity planning decision that avoided a resource shortage?

#### **Himanshu:**

Yes historical growth trends from our monitoring data predicted we would exhaust database capacity within a few months.

Scaling proactively based on that forecast avoided a resource shortage that would have otherwise caught the team off guard.

Without that data driven forecast we likely would have reacted only after fully running out of capacity.
