# What is a webhook and how would you write a script to handle an incoming webhook payload

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-a-webhook-and-how-would-you-write-a-script-to-handle-an-incoming-webhook-payload

#### **Interviewer:**

What is a webhook and how would you write a script to handle an incoming webhook payload?

#### **Himanshu:**

A webhook lets an external system push an event to your script rather than your script having to poll for it.

Handling one means running a small server that receives the payload validates it and processes the event.

#### **Interviewer:**

Why would you validate an incoming webhook payload before trusting and processing it?

#### **Himanshu:**

- A malicious actor could send a fake payload pretending to be the real external system
- Validating a signature or secret confirms the payload came from the trusted source
- Skipping that validation risks a script acting on completely untrusted forged data

#### **Interviewer:**

What would you do if processing a webhook payload takes longer than the sender's expected response timeout?

#### **Himanshu:**

Acknowledging the webhook immediately with a quick response then processing the actual event asynchronously afterward.

That pattern avoids the sender timing out and potentially retrying the same webhook unnecessarily while processing continues.

#### **Interviewer:**

Would you make webhook processing idempotent given that senders often retry on a timeout?

#### **Himanshu:**

Yes idempotent processing matters since a retried webhook could otherwise cause the same event to get processed twice.

Tracking already processed event ids lets the script safely ignore a duplicate delivery of the same webhook.

#### **Interviewer:**

Have you built a real webhook handler and did validation or idempotency matter in practice?

#### **Himanshu:**

Yes I built a webhook handler for deployment notifications validating a shared secret before processing any payload.

Idempotency mattered once the sender retried a webhook after a slow response and we correctly avoided double processing it.

Both of those safeguards turned out to matter in real practice rather than being purely theoretical concerns.
