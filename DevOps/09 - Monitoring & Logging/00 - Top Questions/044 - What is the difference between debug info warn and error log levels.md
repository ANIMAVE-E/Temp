# What is the difference between debug info warn and error log levels

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-debug-info-warn-and-error-log-levels

#### **Interviewer:**

What is the difference between debug info warn and error log levels?

#### **Himanshu:**

Debug captures fine grained detail useful only during active development or investigation.

Info records normal expected activity while warn and error escalate toward something that needs attention or has already failed.

#### **Interviewer:**

Why would a team get this classification wrong and what problem does that cause?

#### **Himanshu:**

- Logging something routine at warn or error trains people to ignore those levels over time
- Logging a real problem only at info means it gets buried in normal noise
- Both mistakes erode the usefulness of levels as a reliable filtering signal

#### **Interviewer:**

How would you decide whether a specific event deserves warn versus error?

#### **Himanshu:**

Error fits something that failed and needs a fix. Warn fits something unusual that did not break anything yet.

If nobody would ever act on it being logged at error it probably belongs at warn or lower instead.

#### **Interviewer:**

Would you enforce this classification through code review or leave it to individual judgment?

#### **Himanshu:**

Code review catches an obvious misclassification before it ships and quietly trains bad habits.

Leaving it purely to individual judgment tends to drift inconsistently across a large team over time.

#### **Interviewer:**

Have you seen a real incident where log level misuse delayed detection?

#### **Himanshu:**

Yes a critical failure was logged at info level by mistake and never triggered any alert.

It sat unnoticed for hours until someone happened to scan the logs manually during an unrelated investigation.

After that we added a review step specifically checking log level choice for anything touching failure paths.
