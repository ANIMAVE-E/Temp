# What is runtime security monitoring for containers

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-runtime-security-monitoring-for-containers

#### **Interviewer:**

What is runtime security monitoring for containers?

#### **Himanshu:**

It observes container behavior while running looking for activity that deviates from what is expected or allowed.

That includes watching for unexpected process execution unusual network connections or suspicious file system activity.

#### **Interviewer:**

Why does watching runtime behavior matter beyond what image scanning already catches before deployment?

#### **Himanshu:**

- Image scanning only sees the container's static contents before it ever runs
- A vulnerability could be exploited only once the container is live and handling real traffic
- Runtime monitoring catches that live exploitation attempt scanning alone would never see

#### **Interviewer:**

What would a suspicious runtime signal typically look like inside a compromised container?

#### **Himanshu:**

An unexpected shell spawning inside a container that should never normally execute an interactive shell process.

That kind of anomaly often signals an attacker has gained execution inside the container and is actively exploring it.

#### **Interviewer:**

Would runtime monitoring alone be sufficient without image scanning as a complementary layer?

#### **Himanshu:**

No each covers a different window and skipping either leaves a real gap the other was specifically meant to close.

Scanning prevents known issues from deploying while monitoring catches what happens after deployment regardless.

#### **Interviewer:**

Have you used runtime security monitoring to catch a real compromised container in production?

#### **Himanshu:**

Yes runtime monitoring flagged an unexpected shell process spawning inside a container that should never have one.

Investigating immediately confirmed an active compromise that image scanning alone had never caught before deployment.

That catch reinforced why runtime visibility matters as much as catching known issues earlier in the pipeline.
