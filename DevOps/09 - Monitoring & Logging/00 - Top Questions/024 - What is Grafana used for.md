# What is Grafana used for

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-grafana-used-for

#### **Interviewer:**

What is Grafana used for?

#### **Himanshu:**

Grafana is a visualization tool building dashboards from metrics logs and traces pulled from various actual data sources.

It lets teams see system behavior visually rather than manually querying raw data every single time.

#### **Interviewer:**

Why would you need a dedicated visualization tool rather than just querying the raw data source directly each time?

#### **Himanshu:**

- A visual dashboard shows trends and patterns far more clearly than raw query output
- Dashboards stay persistent and shareable rather than needing to be rebuilt every time
- Grafana supports pulling from multiple different data sources into one unified view

#### **Interviewer:**

Would you build a separate dashboard for every single metric a team collects?

#### **Himanshu:**

No that would create unmanageable sprawl. Dashboards should group related metrics around a specific use case.

A well organized dashboard tells a coherent story rather than being a random unrelated collection of panels.

#### **Interviewer:**

What would you do to keep dashboards from becoming outdated as a system evolves?

#### **Himanshu:**

Reviewing dashboards periodically and removing panels tied to metrics that no longer exist or matter.

A stale dashboard filled with broken or irrelevant panels erodes trust in the tool over time.

#### **Interviewer:**

Have you built a Grafana dashboard that became essential for a real team's daily workflow?

#### **Himanshu:**

Yes I built a service health dashboard combining latency error rate and resource usage into one unified view.

That dashboard became the first thing the team checked during any suspected incident.

It saved significant time compared to manually querying each individual metric separately every single time.
