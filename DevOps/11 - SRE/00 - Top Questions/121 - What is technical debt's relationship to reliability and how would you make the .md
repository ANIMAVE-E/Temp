# What is technical debt's relationship to reliability and how would you make the case to address it

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-technical-debts-relationship-to-reliability-and-how-would-you-make-the-case-to-address-it

#### **Interviewer:**

What is technical debt's relationship to reliability and how would you make the case to address it?

#### **Himanshu:**

Technical debt often manifests as reliability problems since shortcuts taken earlier tend to fail under real production stress.

Making the case means connecting specific debt items directly to real incidents rather than arguing about code quality abstractly.

#### **Interviewer:**

Why does connecting technical debt to specific incidents work so much better than an abstract argument about code quality?

#### **Himanshu:**

- Abstract code quality arguments rarely move stakeholders focused on concrete business outcomes
- A direct incident connection makes the cost of debt tangible and immediately understandable
- Concrete evidence is simply more persuasive than a general appeal to good engineering practice

#### **Interviewer:**

How would you trace a specific past incident back to a piece of technical debt in order to build that case?

#### **Himanshu:**

Review the postmortem's root cause section and identify whether a known shortcut or workaround was involved.

Postmortems often already document the connection directly if the team looks for it rather than treating debt as separate.

#### **Interviewer:**

Would you frame all technical debt as a reliability concern or only debt with a demonstrated incident history?

#### **Himanshu:**

Focus primarily on debt with demonstrated impact since that framing carries far more weight than speculative future risk.

Debt without a concrete incident connection can still matter but tends to be a harder sell without that evidence.

#### **Interviewer:**

Have you successfully used an incident history to build a case for addressing a specific piece of technical debt?

#### **Himanshu:**

Yes tracing three separate incidents back to the same outdated authentication library finally got budget approved for an upgrade.

That same upgrade request had been deprioritized for two years until the incident connection made the cost undeniable.

It showed how much more persuasive a concrete incident trail is compared to a general call to reduce technical debt.
