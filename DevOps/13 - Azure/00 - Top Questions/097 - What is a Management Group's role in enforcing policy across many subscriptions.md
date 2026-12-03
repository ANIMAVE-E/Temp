# What is a Management Group's role in enforcing policy across many subscriptions

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-management-groups-role-in-enforcing-policy-across-many-subscriptions

#### **Interviewer:**

What is a Management Group's role in enforcing policy across many subscriptions?

#### **Himanshu:**

A Management Group lets a policy assignment at one level cascade down automatically to every subscription and resource beneath it.

That inheritance means broad organizational rules do not need to be manually replicated across every individual subscription separately.

#### **Interviewer:**

Why does this inheritance model matter so much for an organization managing dozens or hundreds of subscriptions?

#### **Himanshu:**

- Manually assigning the same policy to every subscription individually is tedious and prone to being missed on some
- Management Group inheritance guarantees consistent coverage without depending on someone remembering every subscription
- That guarantee becomes increasingly valuable as the number of subscriptions grows over time

#### **Interviewer:**

What would happen to policy consistency if an organization managed subscriptions without any Management Group hierarchy at all?

#### **Himanshu:**

Each subscription would need its own separately assigned policies risking inconsistency and gaps across the overall environment.

That gap is exactly what Management Group hierarchy exists to close through consistent automatic policy inheritance.

#### **Interviewer:**

Would you design a flat or a nested Management Group hierarchy for a large complex organization?

#### **Himanshu:**

A nested hierarchy usually reflects organizational structure better letting policy apply at the right level for each business unit.

A flat structure can work for simpler organizations but tends to become unwieldy as the organization and its policy needs grow.

#### **Interviewer:**

Have you used Management Group inheritance to enforce consistent policy across a growing set of subscriptions?

#### **Himanshu:**

Yes an organization with a dozen separate subscriptions had no consistent policy enforcement across any of them previously.

Organizing them under Management Groups with policy applied at the right level brought every subscription to a consistent governance baseline.

That reorganization closed gaps that had existed simply because no single layer had been enforcing consistency across the whole set.
