# What is Fluentd and what problem does it solve

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-fluentd-and-what-problem-does-it-solve

#### **Interviewer:**

What is Fluentd and what problem does it solve?

#### **Himanshu:**

Fluentd is a log collector and forwarder unifying logs from many different sources into a consistent actual format.

It solves the problem of scattered inconsistent log formats across a diverse actual fleet of services.

#### **Interviewer:**

Why would that format inconsistency be a real problem worth solving?

#### **Himanshu:**

- Different services often log in wildly different unstructured formats
- Downstream tools struggle to search or aggregate across those inconsistent formats reliably
- Fluentd normalizes everything into one consistent structure before storage

#### **Interviewer:**

How does Fluentd's plugin based architecture help with that normalization across many diverse sources?

#### **Himanshu:**

Plugins exist for parsing many common log formats out of the box rather than writing custom parsing logic every time.

That plugin ecosystem covers most common cases without needing to build custom parsing from scratch each time.

#### **Interviewer:**

Would you deploy Fluentd centrally or as an agent on every individual host?

#### **Himanshu:**

Typically as an agent on every host or as a daemonset in Kubernetes to collect logs right at the actual source.

A central only deployment would miss the benefit of collecting logs directly where they are generated.

#### **Interviewer:**

Have you deployed Fluentd for a real system and did it solve a log format inconsistency problem?

#### **Himanshu:**

Yes our services logged in several inconsistent formats making unified searching essentially impossible before Fluentd.

Deploying Fluentd with appropriate parsing plugins normalized everything into one consistent searchable structure.

That normalization made centralized log search usable across the entire fleet for the first time.
