# What is observability's role in SRE beyond just monitoring

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-observabilitys-role-in-sre-beyond-just-monitoring

#### **Interviewer:**

What is observability's role in SRE beyond just monitoring?

#### **Himanshu:**

Monitoring tells you when something known is wrong while observability lets you investigate something you have never seen before.

Observability's role in SRE is enabling deep investigation into unfamiliar problems rather than only watching predefined signals.

#### **Interviewer:**

Why does a team need this deeper investigative capability beyond just predefined monitoring dashboards?

#### **Himanshu:**

- New failure modes appear constantly in complex systems that no dashboard was built to anticipate
- Predefined dashboards only answer questions someone already thought to ask in advance
- Observability tools let engineers ask new questions on the fly during an unfamiliar incident

#### **Interviewer:**

What are the core pillars typically associated with strong observability tooling?

#### **Himanshu:**

Logs metrics and distributed traces together give a detailed multi angle view into system behavior.

No single pillar alone is sufficient which is why mature observability stacks combine all three.

#### **Interviewer:**

How would you convince a team that treats monitoring as sufficient to invest in deeper observability?

#### **Himanshu:**

Walk through a recent incident where existing dashboards failed to explain what was happening in real time.

That kind of concrete gap is usually more persuasive than any abstract argument about the value of observability.

#### **Interviewer:**

Have you used observability tooling to solve an incident that standard monitoring could never have explained?

#### **Himanshu:**

Yes a distributed trace revealed an unexpected retry loop between two services that no existing dashboard tracked at all.

Standard monitoring only showed elevated latency without ever explaining the underlying cause behind it.

That investigation is exactly the kind of unfamiliar problem observability tooling exists to help engineers solve.
