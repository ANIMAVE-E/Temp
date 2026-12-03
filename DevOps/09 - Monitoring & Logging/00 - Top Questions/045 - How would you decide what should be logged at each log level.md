# How would you decide what should be logged at each log level

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-decide-what-should-be-logged-at-each-log-level

#### **Interviewer:**

How would you decide what should be logged at each log level?

#### **Himanshu:**

I would ask what action the reader would take on seeing that log line and let that decide its level.

Something requiring immediate action is error something worth watching is warn and everything else is info or lower.

#### **Interviewer:**

Why frame it around reader action rather than just severity of the underlying event?

#### **Himanshu:**

- Severity alone is subjective and different engineers will judge it differently
- Reader action gives a concrete testable question anyone can apply consistently
- That consistency across a team matters more than any individual engineer's precise severity judgment

#### **Interviewer:**

Would you document this rule somewhere or leave it as team convention?

#### **Himanshu:**

Documenting it as a short concrete guideline in a style guide keeps it consistent as new engineers join.

Relying on unwritten convention tends to drift and gets reinterpreted differently by every new hire.

#### **Interviewer:**

What would you do about a log line that could reasonably fit two different levels?

#### **Himanshu:**

Picking the lower of the two by default keeps noise down since escalating is always an easy later change.

Starting too aggressive and walking it back after people get desensitized to it is much harder.

#### **Interviewer:**

Have you written a log level guideline for a real team and did it change behavior?

#### **Himanshu:**

Yes we wrote a short one page guide framed exactly around the reader action question.

New services immediately started with more consistent level choices than our older ones ever had.

We eventually used that same guide to clean up level misuse in the older services too.
