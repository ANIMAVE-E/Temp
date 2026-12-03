# What is a Log Sink in Cloud Logging and what is it used for

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-log-sink-in-cloud-logging-and-what-is-it-used-for

#### **Interviewer:**

What is a Log Sink in Cloud Logging and what is it used for?

#### **Himanshu:**

A Log Sink routes matching log entries from Cloud Logging to a destination like BigQuery Cloud Storage or Pub/Sub.

It is used to export logs for long term retention further analysis or downstream processing outside Cloud Logging's default retention window.

#### **Interviewer:**

Why would exporting logs to an external destination matter compared to simply relying on Cloud Logging's built in retention?

#### **Himanshu:**

- Cloud Logging's default retention window is limited and older logs eventually age out
- Exporting to BigQuery enables deep analytical queries not practical directly within Cloud Logging itself
- That export preserves historical log data for compliance and long term trend analysis beyond the default window

#### **Interviewer:**

What destination would you choose for a log sink feeding a security team's alerting pipeline versus one feeding long term storage?

#### **Himanshu:**

Pub/Sub suits a real time alerting pipeline since downstream systems can react to new log entries almost immediately.

Cloud Storage suits long term cold storage where infrequent access and low cost matter more than immediate reactivity.

#### **Interviewer:**

Would you route every single log entry through a sink or filter which entries get exported?

#### **Himanshu:**

Filter deliberately since exporting every entry unfiltered wastes storage cost and clutters downstream systems with noise.

A well scoped filter keeps the sink focused on the log entries that truly matter for its specific downstream purpose.

#### **Interviewer:**

Have you configured a log sink for a real compliance or analytics need in a production environment?

#### **Himanshu:**

Yes a compliance requirement needed audit logs retained well beyond Cloud Logging's default window for a full year.

A sink exporting those specific audit log entries to Cloud Storage satisfied that retention requirement without inflating unrelated log costs.

Scoping the filter carefully to only audit relevant entries kept the export both compliant and cost efficient.
