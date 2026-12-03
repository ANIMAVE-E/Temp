# What is a Policy effect like Deny versus Audit and when would you use each

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-policy-effect-like-deny-versus-audit-and-when-would-you-use-each

#### **Interviewer:**

What is a Policy effect like Deny versus Audit and when would you use each?

#### **Himanshu:**

A Deny effect blocks a non compliant resource creation outright while an Audit effect flags it for visibility without blocking anything.

You would use Deny for hard requirements that must never be violated and Audit for softer guidance or monitoring purposes.

#### **Interviewer:**

Why would a team choose the softer Audit effect over the stricter Deny when Deny sounds like the more secure enforcement option?

#### **Himanshu:**

- A Deny policy applied too broadly or too early can block legitimate work and frustrate teams unexpectedly
- Audit lets a team observe how much a new policy would truly affect real usage before fully enforcing it
- That staged approach avoids surprising teams with a sudden hard block on something previously allowed

#### **Interviewer:**

How would you decide the right point to transition a policy from Audit mode to full Deny enforcement?

#### **Himanshu:**

Review the audit findings over a period of time and confirm most existing resources are already compliant before enforcing Deny.

That transition avoids blocking a large volume of existing non compliant resources unexpectedly once Deny takes full effect.

#### **Interviewer:**

Would you ever start a new policy directly in Deny mode without first running it in Audit for a period of time?

#### **Himanshu:**

For a truly non negotiable requirement like blocking public storage access starting directly in Deny mode is often reasonable.

That decision depends on how confident the team is that the policy will not unexpectedly block legitimate existing work.

#### **Interviewer:**

Have you transitioned a policy from Audit to Deny mode after using the audit period to validate its real world impact?

#### **Himanshu:**

Yes a policy requiring encryption on new storage accounts ran in Audit mode for a month before the team confirmed it was safe to enforce.

That audit period revealed a small number of exceptions that needed remediation before Deny mode would have blocked legitimate ongoing work.

Transitioning to Deny only after that validation avoided a disruptive surprise for teams still relying on those exception cases.
