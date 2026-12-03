# How would you trace a single request across multiple microservices using logs

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-trace-a-single-request-across-multiple-microservices-using-logs

#### **Interviewer:**

How would you trace a single request across multiple microservices using logs?

#### **Himanshu:**

Searching centralized logs for the request's correlation identifier across every service that handled it.

Ordering the matching log lines by timestamp reconstructs the sequence of what each service did.

#### **Interviewer:**

What would make that reconstruction unreliable even with a correlation identifier in place?

#### **Himanshu:**

- Clock drift between hosts can make timestamps slightly misleading in strict chronological order
- A missing log line from one service leaves a gap in the sequence
- Both issues make pure log based tracing weaker than proper distributed tracing for complex request paths

#### **Interviewer:**

Why would you reach for distributed tracing instead of log based tracing for a more complex request path?

#### **Himanshu:**

Distributed tracing explicitly models parent and child spans rather than inferring order from timestamps alone.

That explicit structure holds up far better once a request fans out across many parallel downstream calls.

#### **Interviewer:**

Would log based tracing ever be good enough on its own without a full tracing system?

#### **Himanshu:**

For a system with a small number of services and mostly linear request flow it can be sufficient.

Once request flow gets complex with branching and parallel calls proper tracing becomes worth the investment.

#### **Interviewer:**

Have you traced a request using only logs before your team adopted proper distributed tracing?

#### **Himanshu:**

Yes early on we manually reconstructed request flow from correlation identifiers and timestamps across services.

It worked but was slow and occasionally ambiguous when timestamps landed close together across hosts.

That friction was a big part of why we eventually adopted proper distributed tracing for that system.
