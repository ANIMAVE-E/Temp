# How would you design an AWS account structure for a company with multiple product teams

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-how-would-you-design-an-aws-account-structure-for-a-company-with-multiple-product-teams

#### **Interviewer:**

How would you design an AWS account structure for a company with multiple product teams?

#### **Himanshu:**

Give each product team its own set of accounts separated by environment rather than sharing one account across teams and stages.

Group those accounts under an Organization with centralized billing logging and shared security guardrails applied consistently.

#### **Interviewer:**

Why does separating accounts by both team and environment matter more than a simpler shared account structure?

#### **Himanshu:**

- Team level separation contains a mistake or compromise to just that team's own accounts
- Environment level separation prevents a staging mistake from ever touching production resources
- That combined separation gives clear blast radius boundaries along both dimensions simultaneously

#### **Interviewer:**

What would you do differently for a small early stage company versus a large company with dozens of product teams?

#### **Himanshu:**

A small company can start simpler with fewer accounts and grow into a more elaborate structure as team count increases.

Applying the full large scale structure prematurely adds unnecessary overhead for a team not yet large enough to need it.

#### **Interviewer:**

How would centralized security guardrails through Organizations help maintain consistency across all these separated accounts?

#### **Himanshu:**

Service control policies applied at the organizational unit level ensure every team's accounts meet the same baseline standards.

Without that centralization each team's accounts could drift toward inconsistent and potentially risky configurations independently.

#### **Interviewer:**

Have you designed a multi account structure for a growing company with multiple product teams and seen it scale well?

#### **Himanshu:**

Yes a company growing from three to a dozen product teams adopted a structure separating accounts by team and environment from the start.

That structure scaled cleanly as new teams joined since onboarding simply meant provisioning a new set of accounts following the same pattern.

It avoided the painful restructuring some other companies face after growing past an initial single shared account setup.
