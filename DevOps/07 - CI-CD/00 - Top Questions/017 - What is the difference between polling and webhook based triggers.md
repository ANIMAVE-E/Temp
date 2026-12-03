# What is the difference between polling and webhook based triggers

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-polling-and-webhook-based-triggers

#### **Interviewer:**

What is the actual difference between polling and webhook based triggers?

#### **Himanshu:**

Polling means the CI system periodically checks the repository for changes on its own schedule.

Webhook based triggers mean the repository actively notifies the CI system the instant a relevant change happens. No periodic checking involved at all.

#### **Interviewer:**

Why would webhook based triggers be preferred over polling in most modern setups?

#### **Himanshu:**

- Webhooks trigger instantly rather than waiting for the next scheduled poll
- Polling adds real unnecessary load checking for changes even when nothing happened
- Webhooks scale better since they only fire when something relevant occurs

#### **Interviewer:**

What would be a reason to still use polling despite webhooks being generally preferred?

#### **Himanshu:**

When your CI system cannot be reached from your Git provider due to restrictive networking. Polling only requires outbound connectivity from the CI system itself.

This is exactly the same networking limitation that made pull mode attractive for Ansible in certain restrictive environments discussed earlier.

#### **Interviewer:**

Does polling mean you always experience real delay before a change is noticed or can it be tuned to feel nearly instant?

#### **Himanshu:**

You can tune the polling interval quite short but that trades off against real added load checking that frequently.

Even a short polling interval still introduces some real delay compared to a webhook's immediate notification the moment something changes.

#### **Interviewer:**

Have you had to fall back to polling for a real environment where webhooks were not an option?

#### **Himanshu:**

Yes for a CI system running inside a restricted internal network with no inbound connectivity allowed from our external Git provider at all.

We configured polling on a reasonably short interval which added a small real delay compared to webhooks but was the only option given our specific networking constraints.

It was a good reminder that the theoretically better approach is not always practically available and understanding the fallback option matters.
