# What is the multiplication rule for combined availability of dependent services

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-multiplication-rule-for-combined-availability-of-dependent-services

#### **Interviewer:**

What is the multiplication rule for combined availability of dependent services?

#### **Himanshu:**

The rule states that combined availability equals the product of each individual service's availability in a serial chain.

Two services each at ninety nine point five percent combine to roughly ninety nine percent when chained together.

#### **Interviewer:**

Why does this rule catch many engineers off guard the first time they run the numbers?

#### **Himanshu:**

- Individual service numbers each look impressively high on their own
- The combined result drops more sharply than intuition usually expects
- Teams often forget every dependency in the chain contributes to that multiplied result

#### **Interviewer:**

What is the practical implication of this rule for how many hard dependencies a critical path should have?

#### **Himanshu:**

Keep the number of hard dependencies in any critical path as small as reasonably possible.

Every additional hard dependency added to that chain further caps the best achievable combined availability.

#### **Interviewer:**

How would this rule change if a dependency in the chain is optional rather than a hard requirement?

#### **Himanshu:**

A soft optional dependency that degrades gracefully on failure does not multiply into the combined availability the same way.

That difference is exactly why converting hard dependencies into soft ones is such a valuable reliability improvement.

#### **Interviewer:**

Have you applied this multiplication rule to justify removing a hard dependency from a critical path?

#### **Himanshu:**

Yes calculating the combined availability impact of a non essential hard dependency made a clear case for making it optional.

Converting it to a soft dependency measurably improved the service's real world combined availability afterward.

That project is a good example of how a simple calculation can drive a concrete architectural decision.
