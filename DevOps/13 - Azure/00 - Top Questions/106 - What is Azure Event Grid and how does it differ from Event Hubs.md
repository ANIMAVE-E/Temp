# What is Azure Event Grid and how does it differ from Event Hubs

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-event-grid-and-how-does-it-differ-from-event-hubs

#### **Interviewer:**

What is Azure Event Grid and how does it differ from Event Hubs?

#### **Himanshu:**

Event Grid is an event routing service supporting rich content based filtering to push discrete events to subscribers reactively.

Event Hubs is built for high throughput real time data streaming where consumers pull and process a continuous stream of events.

#### **Interviewer:**

Why do these two services serve distinctly different event driven scenarios despite both dealing with events?

#### **Himanshu:**

- Event Grid suits reactive discrete events like a resource being created or a file being uploaded
- Event Hubs suits high volume continuous streaming data like telemetry or clickstream events
- That distinction reflects fundamentally different volume and processing patterns each service was designed around

#### **Interviewer:**

What kind of workload would specifically benefit from Event Hubs's streaming model over Event Grid's discrete event routing?

#### **Himanshu:**

A high volume IoT telemetry pipeline processing millions of events per second fits Event Hubs's streaming model far better.

Event Grid's discrete push model was never designed to handle that kind of continuous high volume streaming throughput.

#### **Interviewer:**

Would you ever use both Event Grid and Event Hubs together within the same overall event driven architecture?

#### **Himanshu:**

Yes some architectures use Event Grid for reactive infrastructure events while Event Hubs handles a separate high volume telemetry stream.

That combination lets each service optimize for the specific kind of event pattern it was originally designed to handle best.

#### **Interviewer:**

Have you chosen between Event Grid and Event Hubs for a real workload based on its actual event volume and pattern?

#### **Himanshu:**

Yes a resource creation notification workflow used Event Grid given its low volume discrete reactive nature.

A separate high volume sensor data pipeline on the same team needed Event Hubs given its continuous streaming throughput requirement.

Both choices reflected matching the tool to the real event pattern rather than defaulting to one option for every event driven need.
