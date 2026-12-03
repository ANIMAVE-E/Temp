# What is Azure Monitor and what kinds of data does it collect

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-monitor-and-what-kinds-of-data-does-it-collect

#### **Interviewer:**

What is Azure Monitor and what kinds of data does it collect?

#### **Himanshu:**

Azure Monitor is Azure's native monitoring service collecting metrics logs and events across nearly every Azure resource.

It gathers numeric performance metrics detailed activity and diagnostic logs and custom application telemetry you choose to publish yourself.

#### **Interviewer:**

Why does having one unified service for metrics logs and events matter for building an effective monitoring practice?

#### **Himanshu:**

- Correlating a metric spike with related log entries is far easier when both live in the same service
- A unified platform avoids stitching together data from several disconnected monitoring tools
- That correlation speeds up diagnosis significantly during a real incident investigation

#### **Interviewer:**

What would you publish as custom telemetry that Azure does not automatically provide out of the box?

#### **Himanshu:**

Application specific signals like business transaction counts or a custom error rate meaningful to that particular application.

Those custom metrics often matter more for real reliability decisions than the generic infrastructure metrics Azure provides by default.

#### **Interviewer:**

Would you rely on Azure Monitor alone for a comprehensive observability strategy or combine it with other tooling?

#### **Himanshu:**

Many teams combine it with Application Insights for deeper application telemetry while still using Azure Monitor as the native foundation.

Azure Monitor's tight Azure integration makes it a natural starting point even when a team adopts additional specialized tooling.

#### **Interviewer:**

Have you built a monitoring setup that relied on Azure Monitor's ability to correlate metrics logs and events together?

#### **Himanshu:**

Yes an incident investigation used an Azure Monitor dashboard combining error metrics and related log entries in one unified view.

That correlation made the root cause obvious far faster than switching between separate disconnected monitoring tools would have.

It reinforced why keeping metrics and logs close together truly speeds up incident diagnosis in practice.
