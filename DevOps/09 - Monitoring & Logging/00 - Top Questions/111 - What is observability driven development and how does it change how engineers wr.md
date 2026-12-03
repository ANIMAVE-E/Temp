# What is observability driven development and how does it change how engineers write code

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-observability-driven-development-and-how-does-it-change-how-engineers-write-code

#### **Interviewer:**

What is observability driven development and how does it change how engineers write code?

#### **Himanshu:**

It treats instrumentation as part of writing a feature rather than something added later once a problem appears.

Engineers add meaningful logs metrics and trace spans while building the feature instead of retrofitting them after an incident.

#### **Interviewer:**

Why does adding instrumentation upfront produce better observability than adding it reactively after a problem appears?

#### **Himanshu:**

- The engineer who wrote the code understands its behavior best right when they wrote it
- Instrumentation added months later during an incident is rushed and often incomplete
- Building it in from the start captures context that would be hard to reconstruct afterward

#### **Interviewer:**

What would you specifically ask an engineer to think about while writing a new feature under this practice?

#### **Himanshu:**

What question would I want answered about this code's behavior in production six months from now.

That question naturally leads to the specific logs and metrics worth adding right at the point of writing the code.

#### **Interviewer:**

Would this practice slow down feature development in a way teams would resist adopting?

#### **Himanshu:**

Initially it can feel like extra work but it pays for itself the first time it saves a long investigation later.

Once a team feels that payoff firsthand adoption tends to become far less of a hard sell.

#### **Interviewer:**

Have you seen observability driven development change how a real team approached writing new code?

#### **Himanshu:**

Yes a team that adopted this practice started building meaningful instrumentation into every new feature by default.

Incidents involving that team's newer code were consistently easier to diagnose than incidents in older uninstrumented code.

That visible difference became the strongest argument for extending the practice across the rest of the codebase.
