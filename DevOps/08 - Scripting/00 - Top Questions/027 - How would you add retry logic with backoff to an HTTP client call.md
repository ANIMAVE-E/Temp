# How would you add retry logic with backoff to an HTTP client call

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-add-retry-logic-with-backoff-to-an-http-client-call

#### **Interviewer:**

How would you add retry logic with backoff to an HTTP client call?

#### **Himanshu:**

Wrapping the call in a loop that catches retryable exceptions and waits an increasing delay before trying again.

Many HTTP libraries also support built in retry adapters configured with backoff rather than writing that loop by hand.

#### **Interviewer:**

Why would you prefer a library's built in retry adapter over writing custom retry logic yourself?

#### **Himanshu:**

- A built in adapter is already tested against real world edge cases
- It integrates cleanly with the library's connection handling rather than working around it
- Custom retry logic risks subtle bugs like retrying a request that was not safe to retry

#### **Interviewer:**

What kinds of HTTP responses would you consider safe to automatically retry?

#### **Himanshu:**

Server errors and timeouts since those often reflect a transient issue rather than something wrong with the request itself.

A client error like a bad request should not be retried automatically since the exact same request would just fail again.

#### **Interviewer:**

Would you retry a request that has side effects like creating a resource the same way as a simple read request?

#### **Himanshu:**

Not without care. Retrying a non idempotent create request could accidentally create the resource twice.

I would design such calls to be idempotent first or explicitly avoid retrying them blindly without that safety.

#### **Interviewer:**

Have you added retry with backoff to a real script and did it prevent a failure?

#### **Himanshu:**

Yes a script calling an internal API started failing during a brief period of that API's degraded performance.

Retry logic with exponential backoff let the script recover automatically once the API's performance stabilized again.

Without that retry logic the script would have failed outright and required someone to manually rerun it later.
