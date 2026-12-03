# What is chaos engineering and what is its goal

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-chaos-engineering-and-what-is-its-goal

#### **Interviewer:**

What is chaos engineering and what is its goal?

#### **Himanshu:**

Chaos engineering is the practice of deliberately injecting failures into a system to test how it responds.

Its goal is finding weaknesses before they cause a real incident rather than discovering them for the first time in production.

#### **Interviewer:**

Why deliberately break things instead of relying purely on careful design and code review to catch weaknesses?

#### **Himanshu:**

- Design review cannot predict every real world failure combination a live system will eventually face
- Distributed systems behave in ways that are hard to fully reason about on paper alone
- Controlled experiments surface surprises safely on a team's own schedule rather than during a real crisis

#### **Interviewer:**

What kinds of failures would a typical chaos engineering experiment inject into a system?

#### **Himanshu:**

Killing a server terminating a network connection or introducing artificial latency between two dependent services.

The specific failure chosen usually targets an assumption the team wants to validate about their own system.

#### **Interviewer:**

Would you recommend starting chaos experiments in production or in a staging environment first?

#### **Himanshu:**

Start in staging to build confidence in the process before ever touching a live production environment.

Production experiments carry far more risk and should only follow once the team trusts their tooling and rollback plan.

#### **Interviewer:**

Have you run a chaos experiment that revealed a weakness the team had not anticipated?

#### **Himanshu:**

Yes killing a single cache node during a controlled experiment revealed a missing retry path nobody had tested before.

Fixing that gap during a planned experiment was far less painful than discovering it during a real unplanned outage.

That result is exactly why I keep pushing teams to run these experiments regularly instead of only once.
