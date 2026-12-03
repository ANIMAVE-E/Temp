# What is the difference between a node exporter and an application specific exporter

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-a-node-exporter-and-an-application-specific-exporter

#### **Interviewer:**

What is the actual difference between a node exporter and an application specific exporter?

#### **Himanshu:**

A node exporter exposes host level metrics like CPU memory and disk usage for the actual underlying machine.

An application specific exporter exposes metrics unique to a particular application like queue depth or query latency.

#### **Interviewer:**

Why would you need both types running together rather than just one covering everything?

#### **Himanshu:**

- Host level issues like disk pressure would not show up in application specific metrics
- Application specific behavior would not show up in generic host level metrics
- Together they give visibility into both the infrastructure and the actual application running on it

#### **Interviewer:**

Could a problem exist that only an application specific exporter would catch?

#### **Himanshu:**

Yes a growing queue backlog inside the application would be invisible to a node exporter watching only host resources.

Only the application specific exporter tracking that queue depth would surface that particular problem.

#### **Interviewer:**

Would you deploy a node exporter on every single host by default?

#### **Himanshu:**

Yes deploying it as a standard baseline on every host gives consistent visibility across the entire fleet.

That consistency means a host level problem is never missed simply because someone forgot to deploy the exporter.

#### **Interviewer:**

Have you used both a node exporter and an application specific exporter together to diagnose a real issue?

#### **Himanshu:**

Yes a performance issue initially looked application related but the node exporter revealed the actual host was under memory pressure.

Without that host level metric we would have spent much longer investigating the application code for no real reason.

Having both exporters running together gave us the full picture needed to find the real root cause quickly.
