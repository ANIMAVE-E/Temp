# What is a reliability roadmap and how would you build one for a legacy system

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-reliability-roadmap-and-how-would-you-build-one-for-a-legacy-system

#### **Interviewer:**

What is a reliability roadmap and how would you build one for a legacy system?

#### **Himanshu:**

A reliability roadmap is a prioritized plan of reliability improvements sequenced over time rather than attempted all at once.

For a legacy system it means auditing known weaknesses and sequencing fixes by impact and feasibility.

#### **Interviewer:**

Why does a legacy system particularly benefit from this sequenced roadmap approach rather than one large reliability overhaul?

#### **Himanshu:**

- A legacy system usually has too many accumulated weaknesses to fix all at once realistically
- A large overhaul carries high risk of introducing new problems into an already fragile system
- Sequencing lets the team validate each improvement before moving on to the next

#### **Interviewer:**

How would you audit a legacy system to identify the weaknesses that should go on this roadmap in the first place?

#### **Himanshu:**

Review past incident history dependency maps and any known fragile components the team already quietly worries about.

Combining historical data with existing team knowledge usually surfaces the most valuable starting points quickly.

#### **Interviewer:**

How would you sequence the identified weaknesses once you have a full list of what needs fixing?

#### **Himanshu:**

Prioritize by combining likely impact with feasibility rather than tackling either the easiest or the biggest problem first.

That balance keeps momentum with early wins while still working toward the highest impact fixes over time.

#### **Interviewer:**

Have you built a reliability roadmap for a legacy system and seen it drive real measurable improvement over time?

#### **Himanshu:**

Yes a roadmap for an aging billing system sequenced fixes over a year targeting its most frequent sources of past incidents.

Incident frequency for that system dropped by more than half by the time the roadmap's first phase was complete.

It proved that a slow deliberate sequenced approach can transform even a fragile legacy system over enough time.
