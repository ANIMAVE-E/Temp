# What is the reliability stack and how do infrastructure application and business layers interact

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-reliability-stack-and-how-do-infrastructure-application-and-business-layers-interact

#### **Interviewer:**

What is the reliability stack and how do infrastructure application and business layers interact?

#### **Himanshu:**

The reliability stack describes how infrastructure health application correctness and business outcomes build on each other.

Weakness at the infrastructure layer propagates upward and eventually shows up as a business impact users notice directly.

#### **Interviewer:**

Why is it useful to think in these separate layers rather than treating reliability as one single flat concept?

#### **Himanshu:**

- Each layer has different owners tools and failure modes that need distinct attention
- A problem at one layer can look completely different depending on which layer you observe it from
- Separating them helps teams pinpoint exactly where a fix truly needs to happen

#### **Interviewer:**

Could you give an example of a problem that starts at the infrastructure layer and shows up differently higher up?

#### **Himanshu:**

A disk running low on space at the infrastructure layer eventually causes application errors and then failed checkouts.

By the time it reaches the business layer the original cause is far removed from what users experience directly.

#### **Interviewer:**

How would you use this layered thinking when investigating a reported business impact during an incident?

#### **Himanshu:**

Start at the business layer and work downward through application and infrastructure to trace the true root cause.

That top down approach avoids getting lost in infrastructure noise unrelated to what users are experiencing.

#### **Interviewer:**

Have you traced a business level incident all the way down through the full reliability stack to its true cause?

#### **Himanshu:**

Yes a drop in completed orders traced through application errors down to a full disk on one backend node.

Seeing that connection clearly helped the team understand why infrastructure monitoring matters even for business metrics.

It reinforced why I always encourage teams to think across the whole stack rather than just their own narrow layer.
