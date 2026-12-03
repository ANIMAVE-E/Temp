# How would you debug an incident you have never seen before using observability tools

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-debug-an-incident-you-have-never-seen-before-using-observability-tools

#### **Interviewer:**

How would you debug an incident you have never seen before using observability tools?

#### **Himanshu:**

Start broad with high level metrics to narrow down which component is misbehaving before drilling into specific traces.

Use distributed tracing to follow a single problematic request end to end through every service it touches.

#### **Interviewer:**

Why start broad before drilling into specific traces rather than jumping straight into detailed logs immediately?

#### **Himanshu:**

- Drilling too early risks getting lost in detail without knowing which component truly matters
- A broad view quickly narrows the search space to the most likely culprit
- Once narrowed the detailed trace or log investigation becomes far more targeted and efficient

#### **Interviewer:**

What would you do if the initial broad metrics did not clearly point to any single suspicious component?

#### **Himanshu:**

Compare current behavior against a recent healthy baseline to spot what specifically changed around the incident start.

That comparison often reveals a subtle shift that a static snapshot alone would never have surfaced.

#### **Interviewer:**

How important is having good structured logging when debugging a completely unfamiliar problem?

#### **Himanshu:**

Extremely important since unstructured logs are far harder to query and correlate across many services quickly.

Structured logs with consistent fields let a responder filter and correlate events fast under real time pressure.

#### **Interviewer:**

Have you debugged a truly unfamiliar incident successfully using this broad to narrow observability approach?

#### **Himanshu:**

Yes an unfamiliar latency spike was traced from a broad dashboard down to one specific slow database query within twenty minutes.

Without tracing tools that same investigation would likely have taken hours of guessing across multiple teams.

That experience is why I always start broad and narrow down methodically rather than guessing at a cause upfront.
