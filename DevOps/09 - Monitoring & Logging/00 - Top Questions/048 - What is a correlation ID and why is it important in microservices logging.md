# What is a correlation ID and why is it important in microservices logging

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-a-correlation-id-and-why-is-it-important-in-microservices-logging

#### **Interviewer:**

What is a correlation ID and why is it important in microservices logging?

#### **Himanshu:**

A correlation ID is a unique identifier attached to a request that gets passed along to every service it touches.

It matters because it lets someone pull every log line related to one request across an entire distributed system.

#### **Interviewer:**

How would you propagate that identifier across service boundaries reliably?

#### **Himanshu:**

- Generating it at the edge where a request first enters the system
- Passing it forward through a header on every downstream call the request triggers
- Making every service log that identifier alongside its own normal log fields

#### **Interviewer:**

What would happen if one service in the chain forgot to propagate the correlation ID?

#### **Himanshu:**

Everything downstream of that gap would lose the connection back to the original request.

The trail would break at exactly that service making a full request investigation incomplete.

#### **Interviewer:**

Would you enforce correlation ID propagation through tooling rather than relying on each team remembering?

#### **Himanshu:**

Yes building it into a shared middleware or framework layer removes the chance of a team forgetting.

Relying purely on documentation and good intentions tends to produce exactly the gaps this problem is known for.

#### **Interviewer:**

Have you used a correlation ID to trace a real request across services during an investigation?

#### **Himanshu:**

Yes a customer reported a slow response and the correlation ID let us pull logs from every service involved.

That single search showed exactly which service added the most latency without checking each one separately.

Without a shared identifier that investigation would have taken far longer stitching timestamps together by guesswork.
