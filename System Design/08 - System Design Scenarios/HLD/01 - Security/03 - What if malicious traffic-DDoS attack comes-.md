# What if malicious traffic/DDoS attack comes?

*HLD › Security*

Difficulty: **Hard** · Read: 11 min · Tags: ddos, waf, rate-limiting

> WAF, anycast scrubbing, rate limiting at edge, IP reputation blocking, and DDoS mitigation services.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-ddos-attack

#### **Interviewer:**

What if malicious traffic or a DDoS attack hits the system?

#### **Himanshu:**

If a DDoS attack or massive malicious traffic hits the system, then the infrastructure may become overloaded with fake or abusive requests.

As a result:

- genuine users may experience slow responses
- APIs may timeout
- servers may become unavailable
- bandwidth and resources may get exhausted

The main goal of a DDoS attack is usually making the service unavailable for real users.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce platform during a major sale.

Normally, the system handles traffic properly.

Now suddenly millions of fake requests start hitting the APIs from bots or compromised machines across the internet.

Even though real customers are also trying to access the platform, servers become busy handling malicious traffic.

Eventually:

- CPU usage spikes
- request queues grow
- databases become overloaded
- genuine users start facing failures

So even healthy infrastructure can struggle under extremely large attack traffic.

#### **Interviewer:**

Why are DDoS attacks difficult to handle?

#### **Himanshu:**

Because attack traffic may come from thousands or even millions of distributed systems simultaneously.

Sometimes malicious requests look very similar to normal user traffic.

So the challenge is not only blocking traffic, but also identifying which traffic is legitimate and which is abusive.

#### **Interviewer:**

So how do companies protect systems from such attacks?

#### **Himanshu:**

One important layer is rate limiting.

If one client sends too many requests in a short time, the system can temporarily block or slow down those requests.

Companies also use:

- Web Application Firewalls (WAF)
- CDNs
- traffic filtering
- bot detection systems

to absorb and filter malicious traffic before it reaches backend services.

#### **Interviewer:**

How does a CDN help during DDoS attacks?

#### **Himanshu:**

A CDN distributes traffic across many global edge servers.

Instead of all traffic directly hitting the origin server, CDN nodes absorb much of the load.

This reduces pressure on backend infrastructure and helps handle large traffic spikes more effectively.

#### **Interviewer:**

Can autoscaling solve DDoS attacks?

#### **Himanshu:**

Autoscaling helps handle sudden load increases, but it is not enough alone.

Because attackers can generate traffic faster than infrastructure scaling.

Without protection mechanisms, autoscaling may simply increase cloud costs while still failing to stop the attack.

#### **Interviewer:**

What happens if the attack becomes too large?

#### **Himanshu:**

Then systems may temporarily:

- block suspicious IP ranges
- challenge requests using CAPTCHA
- reduce non-critical functionality
- prioritize important traffic

The goal becomes keeping core services available for legitimate users.

#### **Interviewer:**

Have you seen similar situations in real projects?

#### **Himanshu:**

Yes.

I saw situations where sudden abnormal traffic spikes caused APIs to slow down heavily.

We improved stability by adding stronger rate limiting, caching, CDN protection, and better traffic monitoring.

After that, the system became much more resilient against abnormal traffic patterns.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In internet-scale systems, malicious traffic is expected.

So systems should always be designed assuming abusive or unexpected traffic can arrive at any moment.

Good system design focuses on layered protection, traffic filtering, scalability, and graceful degradation so real users remain protected even during attacks.
