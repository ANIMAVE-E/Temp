# How would you design a system so a downstream dependency failure doesn't take down the whole service

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-design-a-system-so-a-downstream-dependency-failure-doesnt-take-down-the-whole-service

#### **Interviewer:**

How would you design a system so a downstream dependency failure doesn't take down the whole service?

#### **Himanshu:**

Add timeouts fallbacks and circuit breakers around every downstream call rather than assuming dependencies never fail.

Treat every external or internal dependency as something that can and eventually will fail at some point.

#### **Interviewer:**

Why should a team design defensively around dependency failure rather than trusting dependencies to stay reliable?

#### **Himanshu:**

- Every dependency eventually experiences its own outage no matter how reliable it usually is
- A system without defensive design inherits every failure of everything it depends on directly
- Defensive design contains failure locally instead of letting it spread through the whole system

#### **Interviewer:**

What specific fallback behavior would you design for a non critical downstream dependency failing?

#### **Himanshu:**

Serve cached or default data and continue functioning rather than failing the entire user facing request.

The user might see slightly stale information but the core experience stays intact despite the failure.

#### **Interviewer:**

Would this same defensive design apply equally to a critical dependency the service truly cannot function without?

#### **Himanshu:**

The approach shifts toward redundancy and fast failover for a critical dependency rather than simply degrading gracefully.

Some dependencies are too essential to work around and instead need to be made highly available themselves.

#### **Interviewer:**

Have you redesigned a service to survive a downstream failure that previously would have taken it down completely?

#### **Himanshu:**

Yes a recommendation service used to fail the whole homepage when its own backend was slow or unavailable.

Adding a timeout with a cached fallback meant the homepage stayed fully functional even during that dependency's outages.

That change turned a recurring source of full page outages into a barely noticeable degraded experience instead.
