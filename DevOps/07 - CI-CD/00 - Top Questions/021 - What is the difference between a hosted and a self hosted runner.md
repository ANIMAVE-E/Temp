# What is the difference between a hosted and a self hosted runner

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-a-hosted-and-a-self-hosted-runner

#### **Interviewer:**

What is the actual difference between a hosted and a self hosted runner?

#### **Himanshu:**

A hosted runner is fully managed by GitHub. Provisioned on demand and torn down after each job completes.

A self hosted runner is a machine you maintain yourself. Persistent and under your own direct control.

#### **Interviewer:**

Why does a hosted runner being torn down after each job matter for how you should think about persisting state between runs?

#### **Himanshu:**

- Nothing persists between separate hosted runner jobs by default
- Any caching needs to go through an explicit caching mechanism rather than assuming local disk state survives
- A self hosted runner by contrast can retain local state between runs since the same machine is reused

#### **Interviewer:**

Does that persistent state on a self hosted runner create any risk compared to the clean slate a hosted runner provides each time?

#### **Himanshu:**

Yes. Leftover state from a previous job could theoretically leak into or affect a later unrelated job running on that same persistent machine.

This is exactly why properly isolating jobs even on self hosted runners matters. Not assuming the clean slate guarantee a hosted runner provides automatically.

#### **Interviewer:**

Would you recommend self hosted runners handle untrusted code the same way hosted runners safely can?

#### **Himanshu:**

No without real additional precautions. A hosted runner's clean disposable nature makes it inherently safer for running code from an untrusted source like an external pull request.

Self hosted runners running untrusted code without proper isolation could expose your own persistent infrastructure to real risk in a way a disposable hosted runner simply would not.

#### **Interviewer:**

Have you had to think carefully about this trust boundary difference between hosted and self hosted runners for a real project?

#### **Himanshu:**

Yes we specifically kept our self hosted runners restricted to only running workflows triggered by trusted internal team members. Never external pull requests from outside contributors.

Anything involving untrusted external code ran on GitHub's own hosted runners instead. Where that disposable clean slate nature provided a appropriate safety boundary.

That deliberate separation based on trust level was a real security decision. Not just a convenience choice between the two runner types.
