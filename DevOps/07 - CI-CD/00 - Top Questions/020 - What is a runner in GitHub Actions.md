# What is a runner in GitHub Actions

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-runner-in-github-actions

#### **Interviewer:**

What is a runner in GitHub Actions?

#### **Himanshu:**

The actual machine that executes a job's steps. GitHub provides hosted runners by default or you can configure your own self hosted ones.

It is the equivalent concept to a Jenkins agent. The actual compute that does the real work a workflow defines.

#### **Interviewer:**

What are the actual practical differences between GitHub's hosted runners and running your own self hosted ones?

#### **Himanshu:**

- Hosted runners require zero setup and are managed entirely by GitHub
- Self hosted runners give you control over the actual environment and hardware
- Self hosted runners let you reuse cached dependencies across runs more effectively

#### **Interviewer:**

Why would a team choose to run their own self hosted runners rather than just using GitHub's convenient hosted option?

#### **Himanshu:**

Common reasons include needing specific hardware like GPUs needing access to internal network resources or wanting to reduce cost for high build volume.

Hosted runners are the simpler default choice. Self hosted becomes worthwhile once a specific need justifies the added operational responsibility.

#### **Interviewer:**

Does choosing self hosted runners shift any real operational burden onto the team rather than GitHub?

#### **Himanshu:**

Yes. The team becomes responsible for maintaining patching and scaling those runners themselves rather than GitHub handling that transparently.

That tradeoff between control and operational responsibility is exactly what a team needs to weigh before committing to self hosted runners.

#### **Interviewer:**

Have you made the switch to self hosted runners for a real project and what specific need justified that added operational responsibility?

#### **Himanshu:**

Yes our builds needed access to an internal artifact cache that hosted runners could not reach given our network's own restrictions.

Setting up self hosted runners within our own network solved that specific access problem while also meaningfully reducing our overall build costs given our high build volume.

The added maintenance burden was a real tradeoff we accepted deliberately. Not something we took on without first confirming hosted runners could not meet our actual needs.
