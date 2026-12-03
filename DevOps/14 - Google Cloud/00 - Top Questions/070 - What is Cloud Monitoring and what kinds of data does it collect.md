# What is Cloud Monitoring and what kinds of data does it collect

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-cloud-monitoring-and-what-kinds-of-data-does-it-collect

#### **Interviewer:**

What is Cloud Monitoring and what kinds of data does it collect?

#### **Himanshu:**

Cloud Monitoring is GCP's native monitoring service collecting metrics uptime checks and dashboards across nearly every GCP resource.

It gathers numeric performance metrics infrastructure health signals and custom application telemetry you choose to publish yourself.

#### **Interviewer:**

Why does having one unified service for metrics and infrastructure health matter for building an effective monitoring practice?

#### **Himanshu:**

- Correlating a metric spike with related infrastructure health signals is far easier when both live in the same service
- A unified platform avoids stitching together data from several disconnected monitoring tools
- That correlation speeds up diagnosis significantly during a real incident investigation

#### **Interviewer:**

What would you publish as a custom Cloud Monitoring metric that GCP does not automatically provide out of the box?

#### **Himanshu:**

Application specific signals like business transaction counts or a custom error rate meaningful to that particular application.

Those custom metrics often matter more for real reliability decisions than the generic infrastructure metrics GCP provides by default.

#### **Interviewer:**

Would you rely on Cloud Monitoring alone for a comprehensive observability strategy or combine it with other tooling?

#### **Himanshu:**

Many teams combine it with Cloud Trace for deeper distributed tracing while still using Cloud Monitoring as the native foundation.

Cloud Monitoring's tight GCP integration makes it a natural starting point even when a team adopts additional specialized tooling.

#### **Interviewer:**

Have you built a monitoring setup that relied on Cloud Monitoring's ability to correlate metrics and infrastructure health together?

#### **Himanshu:**

Yes an incident investigation used a Cloud Monitoring dashboard combining error metrics and infrastructure health signals in one unified view.

That correlation made the root cause obvious far faster than switching between separate disconnected monitoring tools would have.

It reinforced why keeping metrics and infrastructure health close together truly speeds up incident diagnosis in practice.
