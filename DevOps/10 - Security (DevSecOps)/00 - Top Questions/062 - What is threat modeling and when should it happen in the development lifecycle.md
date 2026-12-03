# What is threat modeling and when should it happen in the development lifecycle

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-threat-modeling-and-when-should-it-happen-in-the-development-lifecycle

#### **Interviewer:**

What is threat modeling and when should it happen in the development lifecycle?

#### **Himanshu:**

Threat modeling systematically identifies potential threats against a system before it gets built.

It should happen early during design when changing course is still cheap rather than after implementation is complete.

#### **Interviewer:**

Why does doing threat modeling early specifically matter compared to doing it after the system is already built?

#### **Himanshu:**

- A design flaw found early costs a conversation and a diagram change to fix
- The same flaw found after implementation could mean rewriting significant working code
- Early timing keeps the fix cheap while the design is still flexible

#### **Interviewer:**

Would you still do threat modeling for a system that has already shipped and is running in production?

#### **Himanshu:**

Yes it is still worthwhile though the fix for anything found will likely be more expensive than it would have been earlier.

Late threat modeling still beats never doing it at all for a system handling anything sensitive.

#### **Interviewer:**

Who should participate in a threat modeling session for a new system exactly?

#### **Himanshu:**

The engineers building the system alongside someone with dedicated security expertise reviewing the design together.

Engineers understand the system's real details while security expertise brings a different attacker oriented perspective.

#### **Interviewer:**

Have you run a real threat modeling session that changed a system's design before it was built?

#### **Himanshu:**

Yes a threat modeling session for a new service surfaced a design flaw that would have exposed internal data externally.

Catching that during design meant a small architecture adjustment rather than a painful fix after the system had shipped.

It reinforced why threat modeling belongs early rather than as an afterthought bolted on later.
