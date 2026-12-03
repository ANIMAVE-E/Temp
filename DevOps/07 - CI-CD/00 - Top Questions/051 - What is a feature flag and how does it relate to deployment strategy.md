# What is a feature flag and how does it relate to deployment strategy

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-feature-flag-and-how-does-it-relate-to-deployment-strategy

#### **Interviewer:**

What is a feature flag and how does it relate to deployment strategy?

#### **Himanshu:**

A runtime toggle controlling whether a specific piece of functionality is active. Independent of whether that code has already been deployed.

It relates to deployment strategy by separating the act of deploying code from the act of exposing a feature to users.

#### **Interviewer:**

What benefit comes from separating deployment from exposing a feature this way?

#### **Himanshu:**

- Code can be deployed safely without immediately activating a risky new feature
- A feature can be enabled for a small subset of users before a full rollout
- A problematic feature can be disabled instantly without needing a full redeployment

#### **Interviewer:**

Why would instantly disabling a feature through a flag be faster than rolling back an entire deployment?

#### **Himanshu:**

Because flipping a flag is just a configuration change. A full deployment rollback involves redeploying a previous version. Slower by comparison.

That speed difference is exactly why feature flags are often the first response to a problem discovered after release. Rolling back the actual deployment being a slower fallback option.

#### **Interviewer:**

Is there a real risk of relying too heavily on feature flags rather than treating them as a deliberate tool?

#### **Himanshu:**

Yes. Accumulating too many long lived flags makes a codebase harder to reason about since the actual active code path depends on a growing combination of flag states.

Removing a flag once its purpose is served rather than letting it linger indefinitely keeps that complexity from accumulating unchecked over time.

#### **Interviewer:**

Have you used a feature flag to quickly disable a problematic feature without needing a full deployment rollback?

#### **Himanshu:**

Yes a newly released feature caused unexpected behavior for a subset of users shortly after release and we disabled it instantly through its flag rather than rolling back the entire deployment.

That instant toggle resolved the immediate user impact within seconds while we investigated the actual underlying bug at a much calmer pace.

It was a clear demonstration of exactly why decoupling deployment from feature exposure delivers real practical value during an actual incident.
