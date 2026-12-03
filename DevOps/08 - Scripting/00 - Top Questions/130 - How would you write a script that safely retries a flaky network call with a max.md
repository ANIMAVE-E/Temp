# How would you write a script that safely retries a flaky network call with a maximum attempt limit

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-that-safely-retries-a-flaky-network-call-with-a-maximum-attempt-limit

#### **Interviewer:**

How would you write a script that safely retries a flaky network call with a maximum attempt limit?

#### **Himanshu:**

Wrapping the network call in a loop catching retryable exceptions and waiting an increasing delay before trying again.

Enforcing a hard maximum attempt count so the script eventually fails clearly rather than retrying forever.

#### **Interviewer:**

Why would you cap the maximum number of attempts rather than retrying indefinitely until the call succeeds?

#### **Himanshu:**

- Indefinite retries could mask a real persistent problem rather than just transient flakiness
- A capped limit with a clear failure keeps the script honest about when something is wrong
- Without a cap a truly broken endpoint could leave the script stuck retrying forever

#### **Interviewer:**

What would you do differently for a call that has real side effects compared to a simple read only call?

#### **Himanshu:**

Ensuring the call is idempotent before retrying it blindly since a retried side effecting call could duplicate work.

For a non idempotent operation I would design a safeguard rather than retrying it the same naive way as a read.

#### **Interviewer:**

Would you log every single retry attempt or only the final outcome once retries are exhausted?

#### **Himanshu:**

Logging each attempt at a lower verbosity gives visibility into flakiness patterns without excessively cluttering normal output.

The final outcome should always log clearly regardless of verbosity since that represents the actual result the caller needs.

#### **Interviewer:**

Have you built this kind of capped retry logic for a real flaky network call and did it prove necessary?

#### **Himanshu:**

Yes a call to an occasionally flaky internal service needed capped retry logic with exponential backoff to be reliable.

Without that retry logic normal transient network hiccups would have caused unnecessary script failures far too often.

The hard cap also once correctly surfaced a real persistent outage rather than retrying uselessly against a truly broken endpoint.
