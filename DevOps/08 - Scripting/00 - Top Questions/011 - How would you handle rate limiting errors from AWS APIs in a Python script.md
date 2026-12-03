# How would you handle rate limiting errors from AWS APIs in a Python script

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-handle-rate-limiting-errors-from-aws-apis-in-a-python-script

#### **Interviewer:**

How would you handle rate limiting errors from AWS APIs in a Python script?

#### **Himanshu:**

Catching the throttling exception Boto3 raises and retrying the call after a short delay rather than failing immediately.

Using exponential backoff between retries so repeated attempts do not make the rate limiting worse.

#### **Interviewer:**

Why would a fixed delay between retries be worse than exponential backoff?

#### **Himanshu:**

- A fixed delay keeps hammering the API at the same rate that caused throttling initially
- Exponential backoff gives the API real breathing room by spacing retries progressively further apart
- It reduces the chance of every retrying script hitting the API at the exact same moment

#### **Interviewer:**

Would you retry indefinitely on a rate limiting error or cap the number of attempts?

#### **Himanshu:**

Capping it matters. Indefinite retries could mask a real persistent problem rather than just transient throttling.

A maximum attempt count with a clear failure afterward keeps the script honest about when something is wrong.

#### **Interviewer:**

Does Boto3 provide any built in help for handling this kind of retry logic automatically?

#### **Himanshu:**

Yes Boto3 has built in retry configuration that handles common throttling errors automatically without custom code.

I would still add my own retry logic for anything not covered by that default configuration or requiring custom behavior.

#### **Interviewer:**

Have you hit real rate limiting in production and how did you resolve it?

#### **Himanshu:**

Yes a script listing resources across many accounts triggered throttling once it started running many calls in parallel.

Adding exponential backoff and slightly reducing parallelism resolved the throttling without meaningfully slowing the overall script down.

It reinforced that rate limiting handling needs to be built in from the start rather than added reactively after hitting it.
