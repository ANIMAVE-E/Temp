# How would you reduce metric cardinality in a large system

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-reduce-metric-cardinality-in-a-large-system

#### **Interviewer:**

How would you reduce metric cardinality in a large system?

#### **Himanshu:**

Auditing every metric's labels for anything unbounded like a raw id or path rather than a bounded category value.

Replacing those unbounded labels with something bucketed or removing them from the metric entirely.

#### **Interviewer:**

What would you replace a unbounded label like a raw request path with instead?

#### **Himanshu:**

- A normalized route template rather than the raw path with dynamic segments included
- A bucketed category grouping similar paths together into one label value
- Dropping the label entirely if it does not add meaningful monitoring value

#### **Interviewer:**

How would you catch a new cardinality problem before it grows large enough to cause a real issue?

#### **Himanshu:**

Setting up alerting on total series count growth so an unexpected spike gets flagged automatically and quickly.

That proactive alert catches a bad label choice early rather than discovering it only once storage becomes a problem.

#### **Interviewer:**

Would you enforce cardinality review as part of code review for any new metric being added?

#### **Himanshu:**

Yes reviewing new metric labels during code review catches a potential cardinality issue before it reaches production.

That upfront review is far cheaper than fixing an already exploded metric after the fact.

#### **Interviewer:**

Have you reduced a real cardinality problem in a large system and what impact did it have?

#### **Himanshu:**

Yes we audited every metric across our system and found several with unbounded labels causing unnecessary cardinality.

Fixing those labels significantly reduced our total series count and improved Prometheus query performance.

That cleanup also lowered our monitoring storage cost meaningfully across the board.
