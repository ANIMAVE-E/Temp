# What if deployment breaks production?

*HLD › Scalability*

Difficulty: **Hard** · Read: 9 min · Tags: deployment, smoke-test, rollback

> Zero-downtime deployments, automated smoke tests, progressive traffic shifting, and instant rollback triggers.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-deployment-breaks-production

#### **Interviewer:**

What if deployment breaks production?

#### **Himanshu:**

If a deployment breaks production, then live users may start facing failures immediately after a new release goes live.

This is one of the most stressful situations in software systems because production is the real environment serving actual customers.

A bad deployment can cause:

- API failures
- downtime
- data inconsistencies
- slow performance
- broken user flows

And in large-scale systems, even a small mistake can impact millions of users very quickly.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application deploying a new payment feature.

The deployment succeeds technically, but due to one incorrect configuration, the payment service cannot connect to the database properly.

Now users can browse products, but payments start failing in production.

As a result:

- orders stop completing
- users experience errors
- business revenue gets affected

Even though the application was working fine before deployment, one bad release created production issues.

#### **Interviewer:**

Why do deployments break production so often?

#### **Himanshu:**

Because production environments are much more complex than local or testing environments.

Sometimes:

- configurations differ
- traffic is much higher
- databases contain huge real data
- third-party services behave differently
- hidden edge cases appear only at scale

So code that works perfectly in staging may still fail in production.

#### **Interviewer:**

So how do companies reduce deployment risk?

#### **Himanshu:**

The first important thing is gradual deployment instead of releasing changes to everyone at once.

For example:

- deploying to a small percentage of users first
- monitoring system health carefully
- then increasing rollout gradually

This helps detect issues early before the entire system gets affected.

#### **Interviewer:**

What deployment strategies are commonly used?

#### **Himanshu:**

Companies use strategies like:

- blue-green deployment
- canary deployment
- rolling deployment

For example, in canary deployment, only a small set of users receive the new version initially.

If everything looks stable, traffic gradually increases.

If issues appear, rollout can stop quickly.

#### **Interviewer:**

What if production already starts failing after deployment?

#### **Himanshu:**

Then rollback becomes very important.

The team should quickly revert to the last stable version to minimize user impact.

That is why deployments should always be designed in a way where rollback is fast and safe.

Monitoring and alerting also become extremely important because teams need to detect failures quickly.

#### **Interviewer:**

Can schema changes make deployments risky?

#### **Himanshu:**

Yes, definitely.

If schema changes are not backward compatible, older services may stop working after deployment.

That is why database migrations are usually done gradually and carefully.

Production deployments are not only about code changes they also involve infrastructure, configurations, databases, queues, and integrations.

#### **Interviewer:**

Have you seen production deployment failures in real projects?

#### **Himanshu:**

Yes.

I once saw a deployment where a small configuration issue caused one service to fail under production traffic.

The issue was not visible in staging because the traffic pattern was completely different.

We quickly rolled back the deployment, fixed the configuration, and improved monitoring to catch similar problems earlier in the future.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

No deployment is completely risk-free.

So production systems should always be designed with:

- safe rollout strategies
- proper monitoring
- fast rollback mechanisms
- backward compatibility

Because the real goal is not just deploying new code.

The real goal is deploying safely without affecting users.
