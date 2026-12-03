# What is a smoke test and when does it run in a deployment pipeline

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-smoke-test-and-when-does-it-run-in-a-deployment-pipeline

#### **Interviewer:**

What is a smoke test and when does it run in a deployment pipeline?

#### **Himanshu:**

A quick minimal test confirming a deployment's most basic functionality works. Typically running immediately after a deployment completes.

It serves as a fast sanity check before considering that deployment successful. Not a comprehensive test of every feature.

#### **Interviewer:**

What are some concrete examples of what a real smoke test would check?

#### **Himanshu:**

- Confirming the application starts and responds to a basic health check
- Confirming a critical page or endpoint loads without error
- Confirming a core user flow completes at a basic level

#### **Interviewer:**

Why does a smoke test need to be so minimal rather than covering more comprehensive functionality?

#### **Himanshu:**

Because its whole purpose is fast confirmation that a deployment is not fundamentally broken. Not comprehensive coverage which belongs to a separate more thorough test suite.

Making it minimal keeps it fast enough to run immediately after every single deployment without adding meaningful delay to that specific step.

#### **Interviewer:**

What would you do if a smoke test failed immediately after a deployment?

#### **Himanshu:**

Treating that as a signal to immediately roll back rather than continuing forward. A failing smoke test indicates something fundamentally broke.

Many teams automate this response entirely. A failing smoke test automatically triggering a rollback without needing a human to manually notice and react.

#### **Interviewer:**

Have you relied on an automated smoke test to catch a broken deployment before it caused a bigger real problem?

#### **Himanshu:**

Yes a smoke test immediately after a deployment caught the application failing to start at all due to a configuration error introduced in that specific release.

Our automated rollback triggered within moments of that smoke test failure. Restoring the previous working version before real users had any meaningful chance to notice the outage.

That quick automated catch and rollback was exactly the kind of fast safety net a smoke test is designed to provide.
