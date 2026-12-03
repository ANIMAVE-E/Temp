# What is the difference between continuous integration and continuous delivery

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-continuous-integration-and-continuous-delivery

#### **Interviewer:**

What is the actual difference between continuous integration and continuous delivery?

#### **Himanshu:**

Continuous integration is about frequently merging and testing code changes to catch integration problems early.

Continuous delivery extends that by ensuring every tested change is ready to be released at any time. Though an actual release might still require a manual trigger.

#### **Interviewer:**

What does continuous integration look like in day to day practice for a development team?

#### **Himanshu:**

- Developers merge their changes into a shared branch frequently rather than working in isolation for long periods
- Every merge automatically triggers a build and test run
- A failing build gets fixed quickly rather than left broken

#### **Interviewer:**

Why does continuous delivery require more than just continuous integration to be considered complete?

#### **Himanshu:**

Because integration and testing alone do not guarantee the resulting artifact is deployable. Continuous delivery adds the guarantee that it is.

That guarantee typically comes from automated deployment to a staging environment and comprehensive automated testing beyond just unit level checks.

#### **Interviewer:**

Does a team practicing continuous delivery release to production automatically or is a human still involved?

#### **Himanshu:**

A human is typically still involved in triggering the actual production release. The delivery pipeline just ensures that release could happen at any moment with confidence.

This is the key distinction from continuous deployment where even that final trigger becomes automatic as well.

#### **Interviewer:**

Have you worked on a team practicing continuous delivery and what gave you confidence every build was truly release ready?

#### **Himanshu:**

Yes our pipeline ran a comprehensive suite of automated tests against every merged change and deployed it automatically to a staging environment identical to production.

That combination gave us confidence any specific build could be released to production at any time with a single manual trigger. Nothing extra needed to happen first.

It meant our actual production releases became a routine low stress event rather than something requiring extensive manual verification beforehand.
