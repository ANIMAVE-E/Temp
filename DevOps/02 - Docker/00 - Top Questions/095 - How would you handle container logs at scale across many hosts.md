# How would you handle container logs at scale across many hosts

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-handle-container-logs-at-scale-across-many-hosts

#### **Interviewer:**

How would you handle container logs at scale across many hosts rather than checking docker logs on one host at a time?

#### **Himanshu:**

Checking docker logs manually on each individual host simply does not scale once you have more than a small handful of hosts.

The standard approach is a centralized logging pipeline shipping log data off each host to one central aggregated location.

#### **Interviewer:**

Can you walk through what a typical centralized logging pipeline for containers looks like end to end?

#### **Himanshu:**

- Containers log to stdout and stderr following standard container logging convention
- A log shipping agent runs on each host collecting logs from every container on that host
- That agent forwards the collected logs to a central aggregation and storage system
- A query and visualization layer sits on top letting you search across the entire fleet from one place

#### **Interviewer:**

Why is it specifically important that this happens automatically rather than relying on someone remembering to manually check each host?

#### **Himanshu:**

Because during an actual incident you do not have time to manually SSH into potentially dozens of separate hosts.

A centralized system lets you search across every host at once filtering by service and time window.

#### **Interviewer:**

What metadata would you want attached to each log entry to make this centralized approach useful?

#### **Himanshu:**

Container name host name and image version at minimum plus a correlation ID if the application supports request tracing.

Without that kind of structured metadata a centralized log store just becomes an enormous unfiltered wall of text.

#### **Interviewer:**

Have you built or operated a centralized logging pipeline like this and what was the biggest practical challenge?

#### **Himanshu:**

Yes. The biggest challenge honestly was not the actual pipeline itself. It was consistency across services in what they logged.

Some services logged structured JSON others logged plain unstructured text which made building useful cross service queries considerably harder.

Standardizing on structured JSON logging across every service mattered just as much as the pipeline infrastructure itself.
