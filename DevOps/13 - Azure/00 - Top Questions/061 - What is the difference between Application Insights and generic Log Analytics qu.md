# What is the difference between Application Insights and generic Log Analytics queries

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-application-insights-and-generic-log-analytics-queries

#### **Interviewer:**

What is the difference between Application Insights and generic Log Analytics queries?

#### **Himanshu:**

Application Insights provides pre built application specific views like request maps and dependency tracking on top of the underlying telemetry.

Generic Log Analytics queries give raw flexible access to any collected log data without that application specific presentation layer built in.

#### **Interviewer:**

Why does having pre built application specific views matter compared to always writing raw Kusto queries against the underlying data?

#### **Himanshu:**

- Pre built views surface common application diagnostic patterns without requiring a developer to write a query from scratch
- That accessibility speeds up everyday triage for questions the built in views were specifically designed to answer
- Raw queries remain available underneath for questions the pre built views were never designed to cover

#### **Interviewer:**

What scenario would still require writing a raw Log Analytics query rather than relying on Application Insights's built in views?

#### **Himanshu:**

A highly specific or unusual investigation question that the standard built in views simply were not designed to answer directly.

Raw Kusto queries give the flexibility to ask that kind of custom question against the same underlying telemetry data.

#### **Interviewer:**

Would you say Application Insights makes learning Kusto query language unnecessary for a team relying on it?

#### **Himanshu:**

Not entirely since the built in views cover common cases well but real investigative depth still benefits from raw query capability.

Teams relying purely on built in views without any query skill eventually hit questions those views were never designed to answer.

#### **Interviewer:**

Have you had to write a custom Log Analytics query because Application Insights's built in views could not answer a specific investigation question?

#### **Himanshu:**

Yes a specific pattern of intermittent failures needed a custom query correlating several fields the built in views did not directly expose together.

Writing that raw Kusto query surfaced the exact pattern and confirmed a root cause the standard views alone would never have revealed.

It reinforced why understanding the underlying query language matters even when built in views handle most everyday investigation needs.
