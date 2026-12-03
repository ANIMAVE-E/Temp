# What is an uptime check and how would you configure one

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-an-uptime-check-and-how-would-you-configure-one

#### **Interviewer:**

What is an uptime check and how would you configure one?

#### **Himanshu:**

An uptime check periodically requests an endpoint and confirms it responds successfully within an expected time.

Configuring one means choosing the target endpoint the check interval and what response counts as healthy.

#### **Interviewer:**

Why would the specific endpoint you choose to check matter so much for how useful it is?

#### **Himanshu:**

- A basic health check might return healthy even while a dependent database is down
- A shallow check gives false confidence that everything is working when it is not
- A deeper check exercising a real dependency gives a more honest signal of true health

#### **Interviewer:**

How would you balance check depth against the risk of false alarms from a purely temporary blip?

#### **Himanshu:**

Requiring a few consecutive failures before alerting filters out a single transient hiccup.

That small buffer avoids paging someone for a one off blip while still catching a real sustained outage quickly.

#### **Interviewer:**

Would you run uptime checks from a single location or multiple geographic regions?

#### **Himanshu:**

Multiple regions catch a regional network issue a single location check would completely miss.

A single location risks reporting an outage that is really just a problem specific to that one region's network.

#### **Interviewer:**

Have you configured an uptime check that caught a real outage before users widely reported it?

#### **Himanshu:**

Yes a deep uptime check exercising a real database dependency caught an outage within about a minute.

A shallow check on just the web server alone would have kept reporting healthy the whole time.

That deeper check gave us a real head start responding before customer complaints started arriving.
