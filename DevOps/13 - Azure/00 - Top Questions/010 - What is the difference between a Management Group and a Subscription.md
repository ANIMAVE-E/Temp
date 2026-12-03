# What is the difference between a Management Group and a Subscription

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-a-management-group-and-a-subscription

#### **Interviewer:**

What is the difference between a Management Group and a Subscription?

#### **Himanshu:**

A Management Group organizes multiple subscriptions together for applying policy and access control at a broader scope.

A Subscription is the actual billing and resource isolation boundary where real resources are deployed and consumed.

#### **Interviewer:**

Why would an organization need multiple subscriptions grouped under a management group rather than one single subscription for everything?

#### **Himanshu:**

- Separate subscriptions provide billing isolation between different business units or environments
- They also provide a stronger resource isolation boundary than resource groups alone can offer
- Management groups let policy still apply consistently across all those separated subscriptions

#### **Interviewer:**

What would happen to policy enforcement if a subscription existed outside of any management group structure?

#### **Himanshu:**

It would only receive policies applied directly at the subscription level missing any broader organizational governance from above.

That gap is exactly why bringing every subscription under the management group hierarchy matters for consistent governance.

#### **Interviewer:**

Would you recommend a flat management group structure or a nested hierarchy for a large complex organization?

#### **Himanshu:**

A nested hierarchy usually reflects organizational structure better letting policy apply at the right level for each business unit.

A flat structure can work for simpler organizations but tends to become unwieldy as the organization and its policy needs grow.

#### **Interviewer:**

Have you organized subscriptions under management groups to enforce consistent policy across a growing set of teams?

#### **Himanshu:**

Yes an organization with a dozen separate subscriptions had no consistent policy enforcement across any of them previously.

Organizing them under management groups with policy applied at the right level brought every subscription to a consistent governance baseline.

That reorganization closed gaps that had existed simply because no single layer had been enforcing consistency across the whole set.
