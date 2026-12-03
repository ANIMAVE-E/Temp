# What is structured logging and why is it preferred over plain text logs

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-structured-logging-and-why-is-it-preferred-over-plain-text-logs

#### **Interviewer:**

What is structured logging and why is it preferred over plain text logs?

#### **Himanshu:**

Structured logging writes log entries as fields like a JSON object rather than a free form sentence.

It is preferred because a downstream system can parse and filter on those fields reliably instead of guessing at text patterns.

#### **Interviewer:**

Why would parsing plain text logs reliably be so much harder than parsing structured ones?

#### **Himanshu:**

- A free form message can vary slightly between code paths breaking any pattern built around it
- Extracting a specific value from plain text often needs a fragile regex
- Structured fields stay stable and queryable regardless of how the surrounding message wording changes

#### **Interviewer:**

Would you ever keep plain text logs for something rather than fully structuring everything?

#### **Himanshu:**

A quick debug print during local development is fine as plain text since nothing downstream depends on parsing it.

Anything feeding a real log pipeline used for search or alerting should stay structured.

#### **Interviewer:**

What would you include as standard fields across every structured log entry in a system?

#### **Himanshu:**

Timestamp severity service name and a request or trace identifier make a solid consistent baseline.

Consistency across services matters more than any single field since it is what makes cross service search work at all.

#### **Interviewer:**

Have you migrated a real system from plain text to structured logging and did it change how the team debugged issues?

#### **Himanshu:**

Yes our services originally logged free form text making cross service investigation painfully slow.

Moving to structured JSON logs with consistent fields let us filter and correlate logs across services in seconds.

That change alone cut investigation time during incidents more than any other logging improvement we made that year.
