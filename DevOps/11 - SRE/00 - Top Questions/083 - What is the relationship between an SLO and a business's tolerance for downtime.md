# What is the relationship between an SLO and a business's tolerance for downtime

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-relationship-between-an-slo-and-a-businesss-tolerance-for-downtime

#### **Interviewer:**

What is the relationship between an SLO and a business's tolerance for downtime?

#### **Himanshu:**

An SLO should be a direct technical translation of how much downtime the business can truly tolerate.

Setting an SLO without understanding that tolerance risks picking a target disconnected from real business needs.

#### **Interviewer:**

Why is it risky for engineering to set an SLO without first understanding the business's actual tolerance for downtime?

#### **Himanshu:**

- An overly strict SLO wastes engineering effort chasing reliability the business never needed
- An overly loose SLO risks real damage the business was never prepared to accept
- Only the business side truly knows what level of disruption is acceptable for a given service

#### **Interviewer:**

How would you go about learning a business's actual tolerance for downtime on a specific service?

#### **Himanshu:**

Talk directly with product and business stakeholders about revenue impact and customer expectations for that service.

Historical incident data showing how customers reacted to past outages also helps ground that conversation in reality.

#### **Interviewer:**

Would you say tolerance for downtime differs meaningfully across different services within the same company?

#### **Himanshu:**

Absolutely a checkout flow and an internal reporting tool have very different tolerances even in the same organization.

Setting one blanket SLO across every service ignores that real variation in what each one needs specifically.

#### **Interviewer:**

Have you had to correct an SLO that did not reflect the business's real tolerance for downtime?

#### **Himanshu:**

Yes a team had set an aggressive SLO for an internal tool that the business barely cared about missing occasionally.

Relaxing that target freed up engineering time that got redirected toward a service customers depended on daily.

That correction reinforced why SLOs need grounding in real business input rather than a default engineering instinct.
