# What is a dependency graph and why does an SRE need to understand one

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-dependency-graph-and-why-does-an-sre-need-to-understand-one

#### **Interviewer:**

What is a dependency graph and why does an SRE need to understand one?

#### **Himanshu:**

A dependency graph maps which services rely on which other services throughout the system.

An SRE needs it to predict how a failure in one component might spread and to prioritize reliability work correctly.

#### **Interviewer:**

Why is predicting failure spread so valuable during incident response specifically?

#### **Himanshu:**

- Knowing the dependency graph lets a responder quickly guess where a problem might have originated
- It also reveals which other services are likely to be affected next as the incident unfolds
- That foresight speeds up both diagnosis and proactive mitigation during a live incident

#### **Interviewer:**

How would you go about building an accurate dependency graph for a large existing system?

#### **Himanshu:**

Combine service level tracing data with direct conversations with each team since documentation alone is rarely complete.

Automated discovery tools that trace real traffic often reveal dependencies nobody had documented at all.

#### **Interviewer:**

Would you say a dependency graph needs to be kept continuously updated or is a one time snapshot enough?

#### **Himanshu:**

It needs continuous updates since systems evolve constantly and a stale graph quickly becomes misleading.

Automated tooling that keeps the graph current is far more reliable than manual updates that tend to lag behind.

#### **Interviewer:**

Have you used a dependency graph to correctly predict how an incident would spread before it fully unfolded?

#### **Himanshu:**

Yes seeing that three downstream services depended on a struggling database let us warn those teams before they were impacted.

That early warning gave those teams time to prepare fallbacks before the cascading impact reached them.

It was a clear example of how a good dependency graph turns reactive firefighting into proactive coordination.
