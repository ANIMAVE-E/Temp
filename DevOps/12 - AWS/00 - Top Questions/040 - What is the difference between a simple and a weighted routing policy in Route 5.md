# What is the difference between a simple and a weighted routing policy in Route 53

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-a-simple-and-a-weighted-routing-policy-in-route-53

#### **Interviewer:**

What is the difference between a simple and a weighted routing policy in Route 53?

#### **Himanshu:**

A simple routing policy always resolves to the same set of records while a weighted policy splits traffic across multiple records by a defined ratio.

Weighted routing enables use cases like gradual traffic shifting that a simple policy has no way to support.

#### **Interviewer:**

Why would gradual traffic shifting through weighted routing be valuable compared to switching traffic all at once?

#### **Himanshu:**

- Gradual shifting limits exposure if the new destination has an unexpected problem
- It allows validating real production behavior on a small percentage before committing fully
- That controlled rollout mirrors the same risk reduction principle behind progressive deployment strategies

#### **Interviewer:**

What would a practical weighted routing setup look like for testing a new backend version?

#### **Himanshu:**

Send a small percentage of traffic like five percent to the new backend while the rest continues to the proven existing one.

Gradually increasing that weight over time mirrors a canary deployment but implemented purely at the DNS layer.

#### **Interviewer:**

Would you rely purely on DNS weighted routing for canary deployments or combine it with other techniques?

#### **Himanshu:**

DNS based weighting has coarser control and slower propagation so combining it with load balancer level canary tooling is often better.

DNS weighting still has value for specific scenarios like routing across separate regions rather than within one service.

#### **Interviewer:**

Have you used weighted routing in Route 53 to gradually shift traffic during a real migration or rollout?

#### **Himanshu:**

Yes migrating traffic to a new region used weighted routing to gradually shift load over several days rather than all at once.

That gradual approach let us monitor the new region's real behavior under increasing load before fully committing traffic to it.

It gave a safety net that an instant full cutover would never have provided.
