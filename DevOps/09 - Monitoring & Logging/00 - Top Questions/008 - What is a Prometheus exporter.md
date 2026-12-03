# What is a Prometheus exporter

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-a-prometheus-exporter

#### **Interviewer:**

What is a Prometheus exporter for?

#### **Himanshu:**

An exporter translates a system's native metrics into the format Prometheus knows how to scrape.

It acts as a bridge for systems that do not natively expose Prometheus compatible metrics on their own.

#### **Interviewer:**

Why would you need a separate exporter rather than the target system exposing metrics natively?

#### **Himanshu:**

- Many existing systems were built before Prometheus's format became a common standard
- An exporter lets you monitor that system without modifying its own actual source code
- That decoupling makes Prometheus adoption practical even for legacy systems you cannot change

#### **Interviewer:**

What would you watch out for when running an exporter alongside the system it monitors?

#### **Himanshu:**

Making sure the exporter itself does not become a resource bottleneck or a new point of actual failure.

Monitoring the exporter's own health is important since a dead exporter silently blinds you to that system's actual metrics.

#### **Interviewer:**

Would you write a custom exporter or always look for an existing one first?

#### **Himanshu:**

Looking for an existing community exporter first saves significant time over building something custom from scratch.

A custom exporter only makes sense once you confirm nothing existing covers your specific system.

#### **Interviewer:**

Have you deployed an exporter for a real system that did not natively support Prometheus?

#### **Himanshu:**

Yes we deployed an exporter in front of a legacy database that had no native Prometheus metrics support.

That exporter translated the database's own stats into metrics Prometheus could scrape and alert on.

It let us bring that legacy system into our unified monitoring setup without ever touching its actual source code.
