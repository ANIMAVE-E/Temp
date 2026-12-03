# What is the role of deployment markers or annotations in dashboards

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-role-of-deployment-markers-or-annotations-in-dashboards

#### **Interviewer:**

What is the role of deployment markers or annotations in dashboards?

#### **Himanshu:**

They mark exactly when a deployment or other significant event happened directly on a metric graph.

That visual marker makes it immediate to see whether a metric change lines up with a specific known event.

#### **Interviewer:**

Why does having this visible on the dashboard matter more than checking a separate deployment log?

#### **Himanshu:**

- A separate log requires actively remembering to check it during an investigation
- A marker directly on the graph is impossible to miss while looking at the metric itself
- That visibility turns correlation from an active manual step into something immediately obvious

#### **Interviewer:**

What other kinds of events beyond deployments would be worth marking on a dashboard?

#### **Himanshu:**

Configuration changes feature flag toggles and infrastructure changes all deserve the same treatment.

Any change with the potential to shift a metric's behavior benefits from being visible right alongside that metric.

#### **Interviewer:**

Would you automate adding these markers or rely on someone remembering to add them manually?

#### **Himanshu:**

Automating it through the deployment pipeline itself ensures markers appear consistently without depending on manual discipline.

Relying on manual entry tends to produce gaps exactly during the busy moments markers matter most.

#### **Interviewer:**

Have you relied on deployment markers to quickly explain an unexpected metric change during a real investigation?

#### **Himanshu:**

Yes a marker immediately explained a sudden latency shift that would otherwise have looked mysterious.

Without that marker we would have spent real time investigating a change that had a completely benign explanation.

It turned what could have been a lengthy investigation into a thirty second glance at the dashboard.
