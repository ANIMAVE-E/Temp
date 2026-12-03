# What is a Cloud Function's cold start and how does it compare to Cloud Run's cold start

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-cloud-functions-cold-start-and-how-does-it-compare-to-cloud-runs-cold-start

#### **Interviewer:**

What is a Cloud Function's cold start and how does it compare to Cloud Run's cold start?

#### **Himanshu:**

A cold start is the delay incurred when a new instance must initialize before handling the first request after being idle.

Cloud Functions and Cloud Run both experience cold starts though Cloud Run's container based model can offer more control over minimizing that delay.

#### **Interviewer:**

Why does Cloud Run's container based model give more control over cold start delay compared to Cloud Functions' more constrained execution model?

#### **Himanshu:**

- Cloud Run lets you configure minimum instance counts keeping some instances warm and ready
- Cloud Functions offers similar minimum instance settings but historically with less flexibility around the underlying container
- That added control in Cloud Run gives more levers for tuning cold start behavior to a specific workload's needs

#### **Interviewer:**

What would happen to a latency sensitive service's user experience if cold starts were left completely unaddressed?

#### **Himanshu:**

Users hitting a cold instance would experience a noticeable delay compared to one hitting an already warm instance.

Configuring a minimum instance count keeps some instances warm avoiding that delay for at least a portion of incoming traffic.

#### **Interviewer:**

Would you configure a minimum instance count for every function or service regardless of its traffic pattern and latency sensitivity?

#### **Himanshu:**

No a rarely invoked background function may not justify the added cost of keeping an instance warm continuously.

Reserve minimum instance configuration for services where cold start latency truly impacts a real user facing experience.

#### **Interviewer:**

Have you tuned minimum instance settings on Cloud Run or Cloud Functions to solve a real cold start latency problem?

#### **Himanshu:**

Yes a user facing API occasionally showed noticeable latency spikes traced back to cold starts during periods of lower traffic.

Configuring a minimum instance count kept enough instances warm to eliminate that latency spike for the vast majority of requests.

That tuning balanced the added cost of warm instances against the real user experience improvement it delivered.
