# What is the difference between a hard dependency and a soft dependency in a service

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-a-hard-dependency-and-a-soft-dependency-in-a-service

#### **Interviewer:**

What is the difference between a hard dependency and a soft dependency in a service?

#### **Himanshu:**

A hard dependency must be available for the service to function at all while a soft dependency's failure only degrades functionality.

Recognizing this distinction shapes how much reliability investment each dependency truly deserves.

#### **Interviewer:**

Why should a team explicitly classify each dependency as hard or soft rather than treating them all the same?

#### **Himanshu:**

- Hard dependencies deserve the strongest reliability investment since their failure takes down the whole service
- Soft dependencies can tolerate more relaxed reliability given their limited failure impact
- Explicit classification directs limited reliability effort toward where it matters most

#### **Interviewer:**

Could a dependency start as soft and later become hard as a system evolves over time?

#### **Himanshu:**

Yes a feature that starts optional can quietly become critical as users come to depend on it without anyone noticing.

Regularly reviewing dependency classifications catches that kind of quiet drift before it becomes a real risk.

#### **Interviewer:**

What would you do to convert an unnecessary hard dependency into a soft one?

#### **Himanshu:**

Add a fallback or default behavior so the service degrades gracefully instead of failing outright when that dependency is down.

That conversion often requires real engineering effort but pays off significantly in overall system resilience.

#### **Interviewer:**

Have you identified a hard dependency that should have been soft and converted it into a graceful fallback instead?

#### **Himanshu:**

Yes a recommendation engine had quietly become a hard dependency for the homepage without anyone deciding that deliberately.

Converting it to a soft dependency with a fallback to generic content removed a serious unnecessary single point of failure.

That fix came directly from a dependency classification review that flagged the mismatch nobody had previously noticed.
