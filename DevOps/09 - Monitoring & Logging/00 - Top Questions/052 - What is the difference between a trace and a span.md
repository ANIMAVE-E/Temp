# What is the difference between a trace and a span

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-a-trace-and-a-span

#### **Interviewer:**

What is the difference between a trace and a span?

#### **Himanshu:**

A trace is the whole end to end journey of a single request across a system.

A span is one specific unit of work inside that trace such as a single call to one service.

#### **Interviewer:**

Why is that distinction worth being precise about when discussing tracing tools?

#### **Himanshu:**

- Tooling and documentation both use trace and span with very specific meanings
- Mixing them up leads to confusion when reading a tracing dashboard or its documentation
- Being precise about the terms makes conversations about tracing data far clearer between engineers

#### **Interviewer:**

Could a trace contain just a single span with nothing else inside it?

#### **Himanshu:**

Yes a request handled entirely within one service without any downstream calls could be just one span.

Most real distributed requests span multiple services though so a trace usually contains several spans.

#### **Interviewer:**

Would you expect every trace in a system to have roughly the same number of spans?

#### **Himanshu:**

No that varies a lot depending on which endpoint was called and how many downstream services it touches.

A simple lookup might produce a couple of spans while a complex operation could produce dozens.

#### **Interviewer:**

Have you had to explain the trace versus span distinction to someone new to tracing tools?

#### **Himanshu:**

Yes new engineers often confuse the two terms when first looking at a tracing dashboard.

I explain it as the trace being the whole story and each span being one sentence within that story.

That framing usually makes the distinction click quickly for someone seeing tracing data for the first time.
