# How would you debug a production incident using logs metrics and traces together

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-debug-a-production-incident-using-logs-metrics-and-traces-together

#### **Interviewer:**

How would you debug a production incident using logs metrics and traces together?

#### **Himanshu:**

Starting with metrics to confirm scope and timing then moving to traces to find the specific slow or failing component.

Finishing with logs from that specific component to get the exact detail needed to understand the root cause.

#### **Interviewer:**

Why does that specific order of metrics then traces then logs tend to work well?

#### **Himanshu:**

- Metrics give the fastest overview without needing to know where to look yet
- Traces narrow that broad picture down to a specific component or call
- Logs then give the deepest detail once you already know exactly where to look

#### **Interviewer:**

Would this order ever change depending on the kind of incident being investigated?

#### **Himanshu:**

Yes a report pointing directly at a specific service might skip straight to that service's logs and traces.

The general order is a starting default rather than a strict rule that applies identically to every situation.

#### **Interviewer:**

What would you do if metrics traces and logs each seemed to tell a different story about what happened?

#### **Himanshu:**

Treating that disagreement itself as a clue since it usually means one signal is missing important context the others have.

Correlation identifiers and timestamps across all three usually resolve the apparent contradiction once compared carefully.

#### **Interviewer:**

Have you used this combined approach to resolve a real incident faster than any single tool would have?

#### **Himanshu:**

Yes metrics pointed at a service traces pointed at a specific slow call and logs revealed the exact query causing it.

That layered investigation took minutes rather than the much longer manual digging any single tool alone would have needed.

It reinforced why treating these three as one connected toolkit works better than reaching for just one at a time.
