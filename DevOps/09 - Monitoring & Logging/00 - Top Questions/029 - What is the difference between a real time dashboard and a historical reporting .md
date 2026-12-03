# What is the difference between a real time dashboard and a historical reporting dashboard

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-a-real-time-dashboard-and-a-historical-reporting-dashboard

#### **Interviewer:**

What is the actual difference between a real time dashboard and a historical reporting dashboard?

#### **Himanshu:**

A real time dashboard shows current live data refreshing frequently for actual immediate situational awareness.

A historical reporting dashboard shows aggregated trends over a longer past period for actual retrospective analysis.

#### **Interviewer:**

Why would you need both types rather than just one covering every possible use case?

#### **Himanshu:**

- A real time dashboard answers what is happening right now during an active incident
- A historical dashboard answers how has this trended over the past month for planning
- Those different questions need different actual time ranges and refresh behavior

#### **Interviewer:**

Would you build a historical dashboard with the same fine grained detail as a real time one?

#### **Himanshu:**

Usually not. Historical dashboards often use coarser aggregated data since fine detail over a long range is rarely needed.

That coarser aggregation also keeps a historical dashboard's queries fast rather than scanning excessive raw data.

#### **Interviewer:**

What would you watch out for if you tried to use a real time dashboard for long term trend analysis instead?

#### **Himanshu:**

A real time dashboard's short retention or high resolution data could make querying a long historical range slow or incomplete.

That mismatch is exactly why a separate purpose built historical dashboard usually serves that use case better.

#### **Interviewer:**

Have you built both kinds of dashboards for a real system and how did teams use each one differently?

#### **Himanshu:**

Yes we built a real time dashboard for on call use and a separate historical one for monthly capacity reviews.

The real time dashboard got checked during active incidents while the historical one supported longer term planning discussions.

Each served its own distinct purpose well rather than trying to force one dashboard to do both jobs.
