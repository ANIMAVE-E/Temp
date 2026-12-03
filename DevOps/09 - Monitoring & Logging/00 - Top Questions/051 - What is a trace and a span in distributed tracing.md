# What is a trace and a span in distributed tracing

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-a-trace-and-a-span-in-distributed-tracing

#### **Interviewer:**

What is a trace and a span in distributed tracing?

#### **Himanshu:**

A trace represents one full request's journey through a system from start to finish.

A span represents one individual unit of work within that trace such as a single service call or database query.

#### **Interviewer:**

How do many spans combine to form the complete picture a trace shows?

#### **Himanshu:**

- Each span records its own start time duration and which service performed it
- Spans link to a parent span showing what triggered them
- Together that parent child structure builds the full tree shaped timeline of the request

#### **Interviewer:**

Why does the parent child relationship between spans matter beyond just simple chronological order?

#### **Himanshu:**

It shows causation. Which call triggered which downstream call rather than just what happened in what sequence.

That causation is what lets you see parallel work happening rather than assuming everything ran one after another.

#### **Interviewer:**

Would every single function call in a service become its own span?

#### **Himanshu:**

No that would create excessive noise. Spans typically mark meaningful boundaries like a network call or database query.

Instrumenting every trivial function would bury the meaningful spans in overwhelming detail.

#### **Interviewer:**

Have you used span level detail to find exactly where time was spent in a slow request?

#### **Himanshu:**

Yes a trace showed one span taking far longer than every other span in that same request.

That span pointed directly at a specific database query that was missing an index.

Without span level granularity we would have only known the request was slow overall not exactly why.
