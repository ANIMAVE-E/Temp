# What is the difference between a regional and a global external HTTP load balancer

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-a-regional-and-a-global-external-http-load-balancer

#### **Interviewer:**

What is the difference between a regional and a global external HTTP load balancer?

#### **Himanshu:**

A regional load balancer distributes traffic to backends within a single Region.

A global load balancer distributes traffic across backends in multiple Regions routing each user to the closest or healthiest available Region.

#### **Interviewer:**

Why would a service with users spread across multiple geographic areas benefit from a global load balancer over a regional one?

#### **Himanshu:**

- A regional load balancer only reaches backends within its single Region regardless of where the user is
- A global load balancer routes each user to whichever Region is closest or healthiest for them specifically
- That routing improves latency for a geographically distributed user base compared to a single Region deployment

#### **Interviewer:**

What experience would a distant user have if a service used only a regional load balancer instead of a global one?

#### **Himanshu:**

Higher latency since every request would travel to that single distant Region regardless of how far away the user was.

A global load balancer would instead route that same user to a closer Region significantly reducing that latency.

#### **Interviewer:**

Would you use a global load balancer for a service with all its users and backends concentrated in a single Region?

#### **Himanshu:**

No a regional load balancer fits that single Region case well without the added complexity a global setup would introduce unnecessarily.

Matching the load balancer scope to the actual geographic distribution of users and backends avoids unneeded complexity.

#### **Interviewer:**

Have you migrated a service from a regional to a global load balancer and seen a real latency improvement for distant users?

#### **Himanshu:**

Yes a service originally deployed in one Region saw meaningfully higher latency for users located far from that Region.

Migrating to a global load balancer with backends added in additional Regions brought that distant latency down significantly for those users.

That improvement directly reflected users now reaching a truly closer backend rather than always routing to the original single Region.
