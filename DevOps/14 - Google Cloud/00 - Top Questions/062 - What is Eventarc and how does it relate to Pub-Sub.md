# What is Eventarc and how does it relate to Pub/Sub

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-eventarc-and-how-does-it-relate-to-pubsub

#### **Interviewer:**

What is Eventarc and how does it relate to Pub/Sub?

#### **Himanshu:**

Eventarc is GCP's unified eventing service routing events from many sources to various destinations like Cloud Run or Cloud Functions.

It relates to Pub/Sub by using it as the underlying transport mechanism for delivering many of the events it routes.

#### **Interviewer:**

Why does GCP provide Eventarc as a higher level abstraction rather than having teams work with Pub/Sub directly for every event driven need?

#### **Himanshu:**

- Eventarc provides a consistent unified interface across many different GCP event sources beyond just Pub/Sub
- That consistency simplifies wiring up event driven architectures without needing to understand each source's specific integration details
- Working directly with Pub/Sub for every source would require more custom integration work per event type

#### **Interviewer:**

What kind of event source would Eventarc let you consume without needing to manually configure Pub/Sub yourself?

#### **Himanshu:**

Audit log events or direct Cloud Storage events can route through Eventarc without manually wiring up the underlying Pub/Sub plumbing.

That abstraction removes a layer of manual integration work compared to configuring each source's event delivery independently.

#### **Interviewer:**

Would you ever bypass Eventarc and work with Pub/Sub directly for a specific integration need?

#### **Himanshu:**

Yes for a custom application publishing its own events directly to Pub/Sub might be simpler than routing through Eventarc's abstraction.

Eventarc's value is specifically unifying access to many different GCP event sources rather than being required for every messaging need.

#### **Interviewer:**

Have you used Eventarc to simplify wiring up an event driven architecture across multiple different GCP event sources?

#### **Himanshu:**

Yes an application needed to react to both audit log events and Cloud Storage changes which Eventarc unified into one consistent integration.

Without Eventarc that same integration would have required separately configuring the underlying Pub/Sub plumbing for each distinct source.

That simplification saved real integration effort compared to wiring up each event source independently by hand.
