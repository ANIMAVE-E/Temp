# How would you design a dashboard for an on call engineer versus a business stakeholder

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-design-a-dashboard-for-an-on-call-engineer-versus-a-business-stakeholder

#### **Interviewer:**

How would you design a dashboard for an on call engineer versus a business focused stakeholder?

#### **Himanshu:**

An on call dashboard focuses on real time technical signals like error rate latency and resource saturation.

A business stakeholder dashboard focuses on outcomes like uptime percentage or actual customer facing impact.

#### **Interviewer:**

Why would that audience difference change what metrics get shown at all?

#### **Himanshu:**

- An on call engineer needs granular technical detail to diagnose a specific problem
- A business stakeholder cares about overall impact rather than low level technical detail
- Showing the wrong level of detail to either audience reduces the dashboard's real usefulness

#### **Interviewer:**

Would you ever combine both audiences into a single shared dashboard?

#### **Himanshu:**

Rarely works well. Combining both usually produces a dashboard that satisfies neither audience fully.

Separate purpose built dashboards for each audience tend to serve their actual specific needs far better.

#### **Interviewer:**

What would you avoid showing a business stakeholder that an on call engineer would find essential?

#### **Himanshu:**

Low level technical detail like raw resource utilization graphs that carry little actual meaning for that audience.

A business stakeholder cares more about whether customers were affected than the underlying technical cause.

#### **Interviewer:**

Have you built separate dashboards for these two audiences and did it improve how each used them?

#### **Himanshu:**

Yes I built a technical on call dashboard and a separate simplified uptime dashboard for business stakeholders.

Each audience engaged far more with their own tailored dashboard than they had with a single combined generic one.

That separation made both dashboards valuable rather than one trying and failing to serve everyone at once.
