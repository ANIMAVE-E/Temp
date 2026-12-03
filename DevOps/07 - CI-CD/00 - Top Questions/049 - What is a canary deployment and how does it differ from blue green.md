# What is a canary deployment and how does it differ from blue green

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-canary-deployment-and-how-does-it-differ-from-blue-green

#### **Interviewer:**

What is a canary deployment and how does it differ from blue green?

#### **Himanshu:**

A strategy that gradually shifts a small percentage of traffic to the new version while most traffic stays on the old one.

Blue green switches all traffic at once after verification. Canary exposes only a small slice of real traffic first before deciding whether to expand further.

#### **Interviewer:**

Why would a team prefer canary's gradual exposure over blue green's instant full cutover?

#### **Himanshu:**

- It limits the blast radius if the new version has a real problem
- Real production traffic and behavior get tested before full exposure
- Problems can be caught while only a small fraction of users are affected

#### **Interviewer:**

Does canary require different infrastructure than blue green given that gradual traffic splitting?

#### **Himanshu:**

Yes more sophisticated traffic routing capability. Something able to split traffic by percentage rather than blue green's simpler all or nothing switch.

This typically means a service mesh or a smart load balancer supporting that kind of fine grained percentage based routing.

#### **Interviewer:**

Would you recommend canary over blue green universally given its more gradual and cautious approach?

#### **Himanshu:**

Not universally. Canary requires more sophisticated infrastructure and adds real complexity blue green does not need.

For high stakes services where limiting blast radius matters most canary is often worth that added complexity. For simpler needs blue green's more straightforward approach may suffice.

#### **Interviewer:**

Have you chosen canary over blue green for a real service and what specifically justified that added complexity?

#### **Himanshu:**

Yes our highest traffic customer facing service used canary deployments specifically because even a brief full exposure to a bad release would have affected a large number of real users at once.

Gradually expanding from a small percentage let us catch problems while only a small fraction of our real traffic was affected. Something blue green's instant full cutover could not provide.

For services with lower traffic or lower stakes we stuck with blue green's simpler approach since canary's added complexity was not justified there.
