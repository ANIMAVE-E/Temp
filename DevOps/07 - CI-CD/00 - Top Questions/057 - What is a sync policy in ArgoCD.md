# What is a sync policy in ArgoCD

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-sync-policy-in-argocd

#### **Interviewer:**

What is a sync policy in ArgoCD?

#### **Himanshu:**

A setting controlling whether ArgoCD automatically applies detected changes from Git or waits for a human to manually trigger that sync.

Automatic sync applies changes the moment Git updates. Manual sync requires someone to explicitly approve and trigger that same application.

#### **Interviewer:**

Why would a team choose manual sync over the more convenient automatic option?

#### **Himanshu:**

- Wanting a human checkpoint before a change reaches a critical environment
- Coordinating a deployment timing with something else outside of Git itself
- Building confidence in a new ArgoCD setup before trusting it to sync automatically

#### **Interviewer:**

Would a team use automatic sync for some environments and manual sync for others within the same overall setup?

#### **Himanshu:**

Yes a common pattern. Automatic sync for lower stakes environments like dev. Manual sync for critical environments like production where that human checkpoint matters more.

That differentiated approach lets a team move fast where speed matters most while keeping deliberate control where the real stakes justify it.

#### **Interviewer:**

Does automatic sync mean a team gives up all control over exactly when a change reaches production?

#### **Himanshu:**

Not entirely. The control point shifts to the actual Git commit itself. Merging to the branch ArgoCD watches becomes the real trigger rather than a separate manual sync step.

Teams comfortable with that shift often prefer automatic sync since their existing code review process already serves as the control point before merge.

#### **Interviewer:**

Have you used both sync policies across different environments in a real setup and how did that differentiated approach work out?

#### **Himanshu:**

Yes our dev environment used automatic sync so changes appeared instantly once merged. Speeding up our iteration during active development.

Our production environment used manual sync requiring an explicit deliberate trigger even after a change had already merged to the watched branch.

That difference reflected exactly how much real control we wanted at each specific stage. Fast iteration in dev. Deliberate checkpoints before anything reached production.
