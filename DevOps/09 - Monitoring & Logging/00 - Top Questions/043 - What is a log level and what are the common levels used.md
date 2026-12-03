# What is a log level and what are the common levels used

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-a-log-level-and-what-are-the-common-levels-used

#### **Interviewer:**

What is a log level and what are the common levels used?

#### **Himanshu:**

A log level marks how severe or noteworthy a given log entry is so it can be filtered accordingly.

Common levels run from debug through info warn error and sometimes a fatal level for something that stops the process.

#### **Interviewer:**

Why does filtering by level matter beyond just organizing output visually?

#### **Himanshu:**

- Production systems often only ship info level and above to keep log volume manageable
- Debug level output can be enabled temporarily when investigating something specific
- Without that filtering ability every log line would compete for attention equally

#### **Interviewer:**

Would you ever change a service's log level at runtime without redeploying it?

#### **Himanshu:**

Yes many logging frameworks support adjusting the level dynamically which is valuable during a live investigation.

Redeploying just to temporarily enable debug logging would be far too slow for that kind of urgent need.

#### **Interviewer:**

What risk comes with leaving debug level logging enabled permanently in production?

#### **Himanshu:**

Debug level output tends to be extremely verbose and can meaningfully increase both storage cost and noise.

It also risks leaking detail that should not sit in a persisted log at that verbosity.

#### **Interviewer:**

Have you used dynamic log level adjustment during a real incident?

#### **Himanshu:**

Yes during a hard to reproduce bug we temporarily raised a specific service to debug level without redeploying.

That extra detail captured exactly what was happening right before the failure occurred.

We dropped the level back to normal once we had what we needed rather than leaving it verbose indefinitely.
