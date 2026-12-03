# What is synthetic monitoring

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-synthetic-monitoring

#### **Interviewer:**

What is synthetic monitoring?

#### **Himanshu:**

Synthetic monitoring runs scripted checks simulating user actions against a system on a regular schedule.

It catches problems proactively by exercising the system the way a real user would rather than waiting for real traffic.

#### **Interviewer:**

Why would you want proactive checks in addition to monitoring real user traffic?

#### **Himanshu:**

- A low traffic period could delay noticing a real problem through normal traffic alone
- Synthetic checks run consistently regardless of actual user volume at any given moment
- They can also test a specific critical flow like checkout even when nobody happens to be using it

#### **Interviewer:**

Would you build synthetic checks around every possible user flow in a system?

#### **Himanshu:**

Focusing on the most critical flows gives the best return without maintaining an excessive number of scripted checks.

A checkout flow deserves a synthetic check far more than a rarely used settings page does.

#### **Interviewer:**

How often would you run a synthetic check for a critical flow like checkout?

#### **Himanshu:**

Frequently enough to catch a problem quickly which often means every few minutes for something truly critical.

Less critical flows can run on a longer interval without meaningfully increasing real risk.

#### **Interviewer:**

Have you caught a real problem through synthetic monitoring before real users reported it?

#### **Himanshu:**

Yes a synthetic checkout check failed within minutes of a deployment breaking that specific flow.

We rolled back before meaningful real user traffic ever hit the broken checkout path.

Without that synthetic check we likely would have found out only after customer complaints started coming in.
