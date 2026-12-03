# What is the cost of not monitoring certificate expiry and how would you prevent an outage from it

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-cost-of-not-monitoring-certificate-expiry-and-how-would-you-prevent-an-outage-from-it

#### **Interviewer:**

What is the cost of not monitoring certificate expiry and how would you prevent an outage from it?

#### **Himanshu:**

An expired certificate typically breaks every connection to that service immediately and without warning.

Preventing it means proactive expiry monitoring paired with enough lead time to renew before that deadline arrives.

#### **Interviewer:**

Why does this specific kind of outage tend to be especially disruptive compared to other common failures?

#### **Himanshu:**

- It affects every client trying to connect at once rather than a gradual degradation
- There is often no partial failure state to warn anyone beforehand
- The fix itself can take time even after the problem is noticed since certificate issuance is not instant

#### **Interviewer:**

Why would certificate issuance not being instant matter so much once an outage has already started?

#### **Himanshu:**

Every additional minute spent waiting on a new certificate is additional downtime for every affected client.

That is exactly why proactive monitoring matters so much more here than for failures with a faster available fix.

#### **Interviewer:**

Would you consider certificate expiry a preventable outage category or an inevitable risk of running services?

#### **Himanshu:**

Entirely preventable with proper monitoring in place since the expiry date is always known well in advance.

An outage from this cause specifically reflects a monitoring gap rather than a truly unavoidable failure.

#### **Interviewer:**

Have you experienced or narrowly avoided a real outage caused by an expired certificate?

#### **Himanshu:**

Yes a certificate for an internal service expired before proper monitoring had been put in place for it.

That outage affected every client connecting to the service until the certificate was manually renewed.

It became the direct reason we rolled out expiry monitoring across every service in our fleet afterward.
