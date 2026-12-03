# What is the difference between centralized logging and logging to local files

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-centralized-logging-and-logging-to-local-files

#### **Interviewer:**

What is the difference between centralized logging and logging to local files?

#### **Himanshu:**

Local file logging keeps logs on the same host that generated them with no shared searchable view.

Centralized logging ships those logs to a shared system so every host's output is searchable from one place.

#### **Interviewer:**

What breaks down first when a system relies only on local file logging as it grows?

#### **Himanshu:**

- Finding a specific event means guessing which host generated it first
- A host that crashes or gets replaced can take its local logs with it
- Correlating an event across multiple hosts becomes a manual and slow process

#### **Interviewer:**

Would you still keep local file logging even after adopting a centralized system?

#### **Himanshu:**

Yes as a short term buffer in case shipping to the central system temporarily fails.

That buffer prevents losing logs entirely during a brief network or pipeline outage.

#### **Interviewer:**

What would you do if the centralized logging pipeline itself went down during an incident?

#### **Himanshu:**

Falling back to checking local files directly on the affected hosts until the pipeline recovers.

That is exactly why keeping a local buffer matters even once centralized logging is the primary tool.

#### **Interviewer:**

Have you dealt with a real situation where local only logging caused a problem during an investigation?

#### **Himanshu:**

Yes an early version of our platform relied purely on local files and a host crashed mid incident.

We lost the exact logs that would have explained the root cause along with that host.

That loss was the direct reason we invested in centralized logging shortly afterward.
