# What is graceful degradation and how would you design a system to degrade gracefully

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-graceful-degradation-and-how-would-you-design-a-system-to-degrade-gracefully

#### **Interviewer:**

What is graceful degradation and how would you design a system to degrade gracefully?

#### **Himanshu:**

Graceful degradation means a system keeps core functionality working even when parts of it fail or slow down.

Designing for it means identifying non essential features that can be disabled first to protect the critical path.

#### **Interviewer:**

Why should a team invest effort into this rather than just aiming for zero failures in the first place?

#### **Himanshu:**

- No system reaches perfect reliability so some failure will eventually happen regardless of effort
- Graceful degradation limits the blast radius of a failure instead of letting it take everything down
- It buys time for a proper fix without forcing a full outage while the root cause is being resolved

#### **Interviewer:**

Could you give an example of a feature that would be reasonable to disable during degraded conditions?

#### **Himanshu:**

Personalized recommendations on a shopping site can fall back to generic bestsellers while checkout stays fully working.

The core purchase flow stays intact even though a secondary feature is temporarily simplified.

#### **Interviewer:**

How would you decide which parts of a system count as critical path versus safe to degrade?

#### **Himanshu:**

Map features against direct revenue and core user goals then rank everything else as optional under stress.

That mapping should happen ahead of time rather than being improvised during an actual live incident.

#### **Interviewer:**

Have you designed a system that degraded gracefully during a real dependency failure?

#### **Himanshu:**

Yes a search service fell back to a simpler cached index when the primary search cluster became overloaded.

Users saw slightly less relevant results but the site kept working instead of showing an error page entirely.

That fallback bought us time to fix the primary cluster without any visible outage for most users.
