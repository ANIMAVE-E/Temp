# What is a Grafana data source

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-a-grafana-data-source

#### **Interviewer:**

What is a Grafana data source for?

#### **Himanshu:**

A data source is the actual backend Grafana queries to pull data for a panel like Prometheus or a log store.

Configuring one lets a dashboard pull live data rather than showing anything statically hardcoded.

#### **Interviewer:**

Why would you need to configure a separate data source per backend rather than Grafana just knowing where to look?

#### **Himanshu:**

- Different backends expose data through completely different actual query interfaces
- Grafana needs explicit connection details and credentials for each distinct backend
- That explicit configuration is what lets Grafana support so many different tools

#### **Interviewer:**

Would you configure the same data source separately for every single dashboard that needs it?

#### **Himanshu:**

No a data source is configured once and shared across every dashboard that needs to query it.

That shared configuration avoids duplicating connection details across many separate individual dashboards.

#### **Interviewer:**

What would you do if a critical data source became unreachable?

#### **Himanshu:**

Every panel relying on it would show an error rather than data making that outage immediately visible on dashboards.

That visibility itself becomes a signal worth monitoring since a dead data source hides real underlying system data.

#### **Interviewer:**

Have you configured multiple data sources in Grafana and combined them meaningfully on one real dashboard?

#### **Himanshu:**

Yes I combined a Prometheus metrics source with a log data source on a single incident investigation dashboard.

That combination let engineers see metric trends and correlated log entries without switching between separate actual tools.

It significantly sped up investigations compared to checking each data source through its own separate interface.
