# What is an SLO and how is it different from an SLA

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-an-slo-and-how-is-it-different-from-an-sla

#### **Interviewer:**

What is an SLO and how is it different from an SLA?

#### **Himanshu:**

An SLO is a service level objective an internal target for an SLI like ninety nine point nine percent availability.

An SLA is a service level agreement a contractual promise to a customer often with financial penalties attached to it.

#### **Interviewer:**

Why would a team set an internal SLO stricter than the external SLA they promise customers?

#### **Himanshu:**

- It creates a buffer so an SLO breach gets caught before it turns into a costly SLA violation
- Engineers can react to the tighter internal target long before customers notice anything
- That buffer protects the business from paying penalties tied to the looser external agreement

#### **Interviewer:**

What happens organizationally when a team treats their SLO and SLA as the same number?

#### **Himanshu:**

There is no early warning left since the first sign of trouble is already a contractual breach with a customer.

That leaves the team reacting under legal and financial pressure instead of calmly investigating early.

#### **Interviewer:**

Would every service need a formal external SLA even if it only has an internal SLO?

#### **Himanshu:**

No internal services without external customers usually only need an SLO with no formal agreement attached.

SLAs typically only apply where a paying customer or partner depends on a contractual guarantee.

#### **Interviewer:**

Have you worked somewhere that learned the hard way why the SLO and SLA gap matters?

#### **Himanshu:**

Yes a team set their internal SLO equal to the SLA and had zero room to react before a penalty clause triggered.

After that incident we rebuilt the SLO with real margin so operators had time to respond before any contract was at risk.

That change turned near misses into routine internal alerts instead of expensive customer escalations.
