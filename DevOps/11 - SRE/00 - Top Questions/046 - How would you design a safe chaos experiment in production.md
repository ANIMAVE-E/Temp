# How would you design a safe chaos experiment in production

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-design-a-safe-chaos-experiment-in-production

#### **Interviewer:**

How would you design a safe chaos experiment in production?

#### **Himanshu:**

Start with a clear hypothesis a limited blast radius and a fast reliable way to abort the experiment if needed.

Run it during low traffic hours initially with the team watching closely before ever running one unattended.

#### **Interviewer:**

Why is having a fast reliable abort mechanism such a non negotiable part of running this safely?

#### **Himanshu:**

- Without an abort path an unexpected result could turn a controlled test into a real incident
- A reliable kill switch lets the team experiment boldly while staying protected from serious harm
- Confidence in the abort mechanism is what makes teams willing to run experiments at all

#### **Interviewer:**

How would you decide what an appropriate blast radius is for a first chaos experiment on a new system?

#### **Himanshu:**

Start extremely narrow such as one non critical instance rather than a whole service or region at once.

Expanding blast radius gradually as confidence grows is far safer than starting broad on an untested system.

#### **Interviewer:**

Who should be informed before running a chaos experiment even in a limited controlled scope?

#### **Himanshu:**

The on call team and any stakeholders for affected services should know an experiment is happening and when.

Surprising an on call engineer with unexplained alerts from a planned experiment damages trust in the whole practice.

#### **Interviewer:**

Have you designed and run a safe chaos experiment that went exactly according to plan?

#### **Himanshu:**

Yes we killed a single replica of a stateless service during low traffic with the whole team watching a live dashboard.

Traffic shifted cleanly to the remaining replicas confirming the failover logic worked exactly as the design intended.

That calm first experiment built enough confidence to expand the blast radius on later rounds.
