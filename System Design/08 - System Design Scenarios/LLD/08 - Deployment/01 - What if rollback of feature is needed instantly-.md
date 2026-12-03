# What if rollback of feature is needed instantly?

*LLD › Deployment*

Difficulty: **Hard** · Read: 8 min · Tags: feature-flag, rollback, kill-switch

> Feature flags with remote config, kill switch pattern, and dark launch with instant disable.

Source: https://algorithmxlr8.io/system-design-scenario/lld-feature-rollback-instant

#### **Interviewer:**

What if rollback of a feature is needed instantly?

#### **Himanshu:**

If a feature needs instant rollback, it usually means the new deployment is causing production issues and we must disable or revert it quickly before more users are affected.

In large-scale systems, even a small bug can impact:

- payments
- orders
- user logins
- system performance

So fast rollback capability is extremely important for production stability.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce platform releases a new checkout feature.

After deployment, teams notice:

- payment failures increasing
- checkout latency becoming high
- users unable to place orders

Now waiting for a new fix deployment may take too long.

So the company immediately rolls back or disables the feature to restore the previous stable behavior.

This helps reduce customer impact quickly.

#### **Interviewer:**

Why is instant rollback so important?

#### **Himanshu:**

Because production issues spread very fast.

If rollback takes too long:

- more users get affected
- revenue loss increases
- system instability spreads
- customer trust decreases

That is why modern deployment systems are designed assuming failures can happen anytime after release.

#### **Interviewer:**

So how do companies perform fast rollback?

#### **Himanshu:**

One common approach is feature flags.

Instead of permanently enabling a feature during deployment, the feature can be turned ON or OFF dynamically using configuration.

So if issues appear, teams can disable the feature instantly without redeploying the application.

#### **Interviewer:**

Can deployment strategies help here?

#### **Himanshu:**

Yes.

Companies use strategies like:

- canary deployment
- blue-green deployment
- rolling deployment

For example, in canary deployment, only a small percentage of users receive the new feature initially.

If problems appear, traffic can quickly move back to the stable version.

#### **Interviewer:**

What if database schema changes are involved?

#### **Himanshu:**

That makes rollback harder.

If the new feature already changed database structure or wrote incompatible data, simply rolling back application code may not be enough.

That is why schema changes are usually designed to be backward compatible during deployments.

#### **Interviewer:**

Can monitoring help during rollback situations?

#### **Himanshu:**

Absolutely.

Teams monitor:

- error rates
- API latency
- CPU usage
- failed transactions
- business metrics

If abnormal behavior appears after deployment, alerts help teams react quickly before the issue spreads widely.

#### **Interviewer:**

Have you seen instant rollback situations in real projects?

#### **Himanshu:**

Yes.

I saw situations where a newly deployed feature caused unexpected latency spikes under production traffic.

We quickly disabled the feature using configuration-based controls instead of waiting for another deployment.

That minimized user impact and gave the team time to fix the issue safely.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

No deployment is completely risk-free.

So production systems should always be designed with fast rollback capability, feature flags, safe deployment strategies, and strong monitoring.

Because the faster we can recover from bad releases, the smaller the production impact becomes.
