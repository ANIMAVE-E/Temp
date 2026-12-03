# How would you set up anomaly detection for a metric without static thresholds

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-set-up-anomaly-detection-for-a-metric-without-static-thresholds

#### **Interviewer:**

How would you set up anomaly detection for a metric without static thresholds?

#### **Himanshu:**

Building a dynamic baseline from historical data and alerting on deviation from that baseline rather than a fixed number.

The baseline itself can account for known patterns like daily or weekly cycles rather than treating every hour the same.

#### **Interviewer:**

Why would a static threshold fail for a metric with strong daily or weekly traffic patterns?

#### **Himanshu:**

- A threshold sized for peak traffic would never fire during quiet periods when a real problem is easier to hide
- A threshold sized for quiet periods would constantly false alarm during normal peak traffic
- Neither static option correctly separates a real anomaly from expected normal variation

#### **Interviewer:**

What would you watch for to make sure a dynamic baseline itself does not slowly drift and hide a real problem?

#### **Himanshu:**

Reviewing the baseline periodically against a longer historical window to catch a slow gradual shift the model has quietly absorbed.

A baseline that keeps adapting to a steadily worsening trend could eventually normalize what should still be flagged.

#### **Interviewer:**

Would you trust anomaly detection fully or keep a simple backstop threshold as well?

#### **Himanshu:**

Keeping a simple hard backstop threshold alongside it catches an extreme case the dynamic model might somehow miss.

That combination gives the flexibility of dynamic detection with the reliability of a simple hard limit.

#### **Interviewer:**

Have you set up dynamic anomaly detection for a real metric and did it catch something a static threshold would have missed?

#### **Himanshu:**

Yes a metric with a strong daily traffic pattern needed dynamic detection since any static threshold produced constant false alarms.

The dynamic baseline correctly stayed quiet during normal cycles and flagged a real anomaly during an actual incident.

That precision built enough trust in the tool that the team stopped ignoring its alerts the way they had the old static ones.
