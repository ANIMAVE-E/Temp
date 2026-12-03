# What is an SLI and how would you choose a good one

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-an-sli-and-how-would-you-choose-a-good-one

#### **Interviewer:**

What is an SLI and how would you choose a good one?

#### **Himanshu:**

An SLI is a service level indicator a quantitative measure of some aspect of the service like latency or error rate.

A good SLI reflects what a user directly experiences rather than an internal metric that happens to be easy to collect.

#### **Interviewer:**

Why does that distinction between user experience and internal ease of collection matter so much when picking one?

#### **Himanshu:**

- Internal metrics can look healthy while users still suffer from a slow or broken experience
- A user facing SLI ties directly to what the business cares about protecting
- Choosing the easy metric instead often hides the real problem until users complain

#### **Interviewer:**

Could you give a concrete example of a bad SLI versus a good one for the same service?

#### **Himanshu:**

A bad SLI might be average CPU usage on a web server since that says nothing about whether requests succeeded.

A good SLI for that same service would be the proportion of requests served within a defined latency threshold.

#### **Interviewer:**

Would you say every service needs its own custom set of SLIs rather than reusing generic ones?

#### **Himanshu:**

Mostly yes since what matters to users differs between a batch pipeline and a customer facing API.

A shared template can be a starting point but the final choice should reflect the specific service and its users.

#### **Interviewer:**

Have you had to pick SLIs for a service where the obvious metric turned out to be misleading?

#### **Himanshu:**

Yes a payments service where uptime looked perfect while a subset of transactions were quietly failing and retried.

Switching the SLI to successful transaction rate instead of raw uptime finally surfaced that hidden failure pattern.

It taught me to always question whether a metric reflects the outcome users truly care about.
