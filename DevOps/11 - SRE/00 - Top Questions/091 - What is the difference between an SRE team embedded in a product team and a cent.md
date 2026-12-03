# What is the difference between an SRE team embedded in a product team and a centralized SRE team

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-an-sre-team-embedded-in-a-product-team-and-a-centralized-sre-team

#### **Interviewer:**

What is the difference between an SRE team embedded in a product team and a centralized SRE team?

#### **Himanshu:**

An embedded SRE sits within a specific product team focusing deeply on that team's own services and context.

A centralized SRE team supports many product teams at once but with less deep context on any single one.

#### **Interviewer:**

What tradeoffs come with choosing an embedded model over a centralized one for a growing organization?

#### **Himanshu:**

- Embedded SREs build deep product specific knowledge but can end up siloed from broader company patterns
- Centralized SREs spread reliability expertise more broadly but with shallower depth per individual product
- Choosing between them depends on how much a company values depth versus consistency across teams

#### **Interviewer:**

Would a large organization ever use both models simultaneously rather than choosing strictly one or the other?

#### **Himanshu:**

Yes many large organizations run a centralized core team supporting deeply embedded SREs on their most critical products.

That hybrid captures both broad consistency and deep focus where it matters most for the highest impact services.

#### **Interviewer:**

How would you decide which product teams deserve an embedded SRE versus relying on centralized support?

#### **Himanshu:**

Prioritize embedding based on business criticality and incident frequency rather than spreading embedded SREs evenly.

A high traffic revenue critical product typically justifies dedicated embedded support more than a low risk internal tool.

#### **Interviewer:**

Have you worked in both an embedded and a centralized SRE model and noticed a real difference in effectiveness?

#### **Himanshu:**

Yes as an embedded SRE I caught product specific issues faster while a centralized role gave me broader pattern recognition.

Both experiences taught me valuable but distinctly different skills that shaped how I approach reliability work today.

That contrast is exactly why I now recommend the hybrid model whenever an organization has the scale to support it.
