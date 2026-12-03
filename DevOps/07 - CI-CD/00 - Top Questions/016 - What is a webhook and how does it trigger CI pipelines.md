# What is a webhook and how does it trigger CI pipelines

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-webhook-and-how-does-it-trigger-ci-pipelines

#### **Interviewer:**

What is a webhook and how does it trigger CI pipelines?

#### **Himanshu:**

An HTTP callback a system sends automatically when a specific event happens. A CI system registers a webhook with your Git provider so it gets notified the instant something relevant occurs.

Receiving that notification is what causes the CI system to start a new pipeline run in response.

#### **Interviewer:**

What kinds of Git events would be configured to trigger a webhook this way?

#### **Himanshu:**

- A push to a specific branch
- A pull request being opened or updated
- A tag being created for a release

#### **Interviewer:**

Why does this webhook based triggering approach matter for how quickly a pipeline responds to a real change?

#### **Himanshu:**

Because it means the pipeline starts immediately after the actual event rather than waiting for some periodic check to eventually notice it.

That near instant responsiveness is part of what makes CI feel fast and tightly connected to actual development activity rather than lagging behind it.

#### **Interviewer:**

Does a webhook carry any information about what specifically changed or just a generic notification that something happened?

#### **Himanshu:**

It carries detailed information. Things like exactly which branch was pushed to and the specific commits included in that push.

The CI system can use that detail to make informed decisions. Like only running specific tests relevant to what changed rather than always running everything.

#### **Interviewer:**

Have you leveraged the detailed information a webhook carries to make a real pipeline smarter about what it runs?

#### **Himanshu:**

Yes we used the changed file information from a webhook payload to determine which specific services in our monorepo needed rebuilding for a given push.

That selective triggering based on what changed meaningfully reduced our overall build time compared to always rebuilding every single service regardless of what had changed.

It was a good example of how the actual detail carried in a webhook payload can be leveraged for smarter more efficient pipeline behavior. Not just a simple on off trigger.
