# What is exponential backoff and how would you implement it in Python for API retries

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-exponential-backoff-and-how-would-you-implement-it-in-python-for-api-retries

#### **Interviewer:**

What is exponential backoff and how would you implement it in Python for API retries?

#### **Himanshu:**

Exponential backoff increases the wait time between retry attempts multiplicatively rather than using a fixed delay each time.

In Python it is implemented by doubling or otherwise scaling the sleep duration after each failed attempt up to a cap.

#### **Interviewer:**

Why would that growing delay matter compared to retrying immediately every time?

#### **Himanshu:**

- A transient failure often clears up given a little real time to recover
- Retrying immediately risks overwhelming a struggling service even further
- Growing delays give the underlying issue actual room to resolve itself

#### **Interviewer:**

Would you add randomness to that backoff delay or keep it purely deterministic?

#### **Himanshu:**

Adding jitter matters especially when many clients could retry at once. Pure deterministic backoff risks everyone retrying in lockstep.

Jitter spreads those retries out over time reducing the chance of a synchronized retry storm hitting the service simultaneously.

#### **Interviewer:**

What would you cap the maximum backoff delay at rather than letting it grow indefinitely?

#### **Himanshu:**

A reasonable ceiling like thirty seconds or a minute depending on how time sensitive the overall operation is.

Without that cap a long running series of failures could leave a retry waiting an impractically long time before trying again.

#### **Interviewer:**

Have you implemented exponential backoff with jitter in a real script and did it help?

#### **Himanshu:**

Yes a script calling an internal API started failing intermittently under load from multiple concurrent script instances.

Adding exponential backoff with jitter smoothed out those retries and the intermittent failures stopped compounding into a bigger outage.

Without that jitter the retries would have clustered together and made the underlying load problem measurably worse.
