# How would you design quotas to prevent one team from starving others of capacity

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-design-quotas-to-prevent-one-team-from-starving-others-of-capacity

#### **Interviewer:**

How would you design quotas to prevent one team from starving others of capacity?

#### **Himanshu:**

Allocate a fair baseline quota per team based on their typical needs with a defined process for requesting more.

Quotas should be visible and enforced automatically rather than relying on informal social agreements between teams.

#### **Interviewer:**

Why does automated enforcement matter so much more than an informal social agreement between teams sharing capacity?

#### **Himanshu:**

- Informal agreements tend to break down under real deadline pressure
- Automated enforcement removes the awkwardness of one team having to police another team's usage
- A clear technical boundary is far more reliable than trusting everyone to behave fairly at all times

#### **Interviewer:**

How would you set the initial quota baseline for each team fairly given very different actual usage patterns?

#### **Himanshu:**

Base it on historical usage data adjusted for known upcoming growth rather than assigning an identical amount to everyone.

An identical quota for every team ignores real differences in scale and often frustrates both over and under provisioned teams.

#### **Interviewer:**

What process would you build for a team to request additional quota beyond their current baseline?

#### **Himanshu:**

A lightweight request process with clear criteria rather than an opaque or slow approval chain that discourages asking.

A painful request process just pushes teams toward hoarding resources they do not currently need.

#### **Interviewer:**

Have you designed a quota system that successfully prevented one team's growth from starving others of capacity?

#### **Himanshu:**

Yes a fast growing team was quietly consuming shared cluster capacity that smaller teams increasingly could not get.

Introducing enforced per team quotas with a clear request process restored fair access for every team on the cluster.

That change resolved months of quiet frustration that had never been addressed through informal conversation alone.
