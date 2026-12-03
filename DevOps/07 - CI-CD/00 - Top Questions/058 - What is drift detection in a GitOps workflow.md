# What is drift detection in a GitOps workflow

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-drift-detection-in-a-gitops-workflow

#### **Interviewer:**

What is drift detection in a GitOps workflow?

#### **Himanshu:**

The ongoing comparison between what Git says should be running and what is running in the real environment.

Any mismatch between those two gets flagged as drift. Something a GitOps controller like ArgoCD can then either surface for review or automatically correct.

#### **Interviewer:**

What are the actual common real causes of drift in a GitOps managed environment?

#### **Himanshu:**

- Someone manually applying a change directly against the environment outside of Git
- An external system or automated process modifying something Git also manages
- A emergency fix applied quickly without going through the normal Git workflow

#### **Interviewer:**

Why does catching this drift matter beyond just being technically interesting to observe?

#### **Himanshu:**

Because undetected drift means Git no longer reflects reality. Undermining the entire premise of treating Git as your actual source of truth.

Without drift detection a team could believe their environment matches Git while reality has quietly diverged in ways nobody noticed.

#### **Interviewer:**

Would you want drift automatically corrected the instant it is detected or reviewed by a human first?

#### **Himanshu:**

Depends on the environment's stakes and how confident you are that any detected drift is unintentional rather than a emergency fix worth preserving.

Many teams start with drift surfaced for human review and only move to automatic correction once they have built confidence the detection is reliable and their workflow discipline is solid.

#### **Interviewer:**

Have you caught real drift through this kind of detection and what turned out to have caused it?

#### **Himanshu:**

Yes drift detection flagged a configuration change that did not match Git and investigating traced it back to an emergency fix applied directly during a past incident that had never been properly reflected back into our repository.

That catch prompted us to update our Git repository to reflect that legitimate emergency change. Restoring Git as a accurate source of truth again.

It reinforced why drift detection matters as an ongoing practice. Not just a one time setup step you configure once and then forget about.
