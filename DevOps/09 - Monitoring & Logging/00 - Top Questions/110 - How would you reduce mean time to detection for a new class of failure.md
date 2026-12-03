# How would you reduce mean time to detection for a new class of failure

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-reduce-mean-time-to-detection-for-a-new-class-of-failure

#### **Interviewer:**

How would you reduce mean time to detection for a new class of failure?

#### **Himanshu:**

Building a new signal specifically for that failure pattern once it has occurred at least once.

Reviewing existing dashboards and alerts to see whether a small tweak could have caught it faster than it was.

#### **Interviewer:**

Why would you specifically build monitoring reactively after a new failure class rather than trying to anticipate everything upfront?

#### **Himanshu:**

- It is impossible to anticipate every possible failure mode a complex system could ever produce
- Building monitoring after a real occurrence targets something proven rather than purely hypothetical
- That reactive discipline steadily closes real gaps over time as the system matures

#### **Interviewer:**

What would you do to make sure this new signal gets built rather than being forgotten after the incident is resolved?

#### **Himanshu:**

Making it a required action item in the incident postmortem rather than an optional suggestion.

Without that requirement a good intention easily fades once the immediate pressure of the incident has passed.

#### **Interviewer:**

Would you also look for related failure modes similar to the one just discovered rather than only that exact pattern?

#### **Himanshu:**

Yes a related class of failure sharing the same root cause deserves the same new monitoring coverage.

Fixing only the exact pattern just witnessed while ignoring close variants leaves an obvious gap still open.

#### **Interviewer:**

Have you reduced detection time for a real new failure class after it first caught your team by surprise?

#### **Himanshu:**

Yes a novel failure mode went undetected for hours the first time it happened since nothing was watching for it.

Building a dedicated alert afterward caught the same pattern within minutes the next time it occurred.

That improvement became a standard part of our postmortem process for every new kind of failure discovered afterward.
