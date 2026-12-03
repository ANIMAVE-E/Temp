# What is the relationship between SLIs SLOs and SLAs

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-relationship-between-slis-slos-and-slas

#### **Interviewer:**

What is the relationship between SLIs SLOs and SLAs?

#### **Himanshu:**

An SLI is what you measure. An SLO is the internal target for that measurement.

An SLA is the external contractual promise usually set looser than the internal SLO to leave a buffer.

#### **Interviewer:**

Why does this layered structure matter more than just picking one number to track?

#### **Himanshu:**

- The SLI gives raw data without any judgment attached
- The SLO turns that data into an internal pass or fail signal
- The SLA turns a subset of that signal into an external commitment with real consequences

#### **Interviewer:**

Could a system have a well defined SLI without ever setting an SLO for it?

#### **Himanshu:**

Yes plenty of metrics get tracked as SLIs purely for visibility without a formal target attached.

Only the metrics that matter enough to drive a decision usually get promoted into a real SLO.

#### **Interviewer:**

Would every SLO eventually need to become part of a public SLA?

#### **Himanshu:**

No most SLOs stay entirely internal and only a small subset ever become part of a customer facing SLA.

Turning every internal target into an external promise would create unnecessary contractual risk.

#### **Interviewer:**

Have you explained this SLI SLO SLA relationship to a team unfamiliar with the terminology?

#### **Himanshu:**

Yes new engineers often mix up the three terms when first encountering reliability discussions.

I walk through the chain from raw measurement to internal target to external promise in that order.

Framing it as three layers rather than three separate concepts usually makes it click quickly.
