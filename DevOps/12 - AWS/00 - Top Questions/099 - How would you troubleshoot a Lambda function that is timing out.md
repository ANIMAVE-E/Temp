# How would you troubleshoot a Lambda function that is timing out

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-how-would-you-troubleshoot-a-lambda-function-that-is-timing-out

#### **Interviewer:**

How would you troubleshoot a Lambda function that is timing out?

#### **Himanshu:**

Check CloudWatch logs for where execution was still running when the timeout hit to narrow down the slow code path.

Also verify whether a downstream dependency the function calls is responding slowly since that is a common root cause.

#### **Interviewer:**

Why does checking where execution was still running matter more than just knowing that the function timed out overall?

#### **Himanshu:**

- Knowing only that it timed out gives no direction for where the actual slowness lives within the function
- Log timestamps pinpoint exactly which step was in progress when the timeout occurred
- That precision turns a vague timeout into a specific actionable investigation target

#### **Interviewer:**

What would you do if the logs showed the function was waiting on a downstream API call when it timed out?

#### **Himanshu:**

Investigate that downstream service's own performance and consider adding a shorter timeout with a fallback for that specific call.

A shorter internal timeout also prevents one slow dependency from consuming the function's entire available execution time.

#### **Interviewer:**

Would increasing the function's overall timeout setting be a reasonable fix for this kind of problem?

#### **Himanshu:**

Only as a temporary mitigation since it masks the underlying slowness rather than resolving the root cause.

A permanent fix should address why the specific step is slow rather than just giving it more time to eventually finish.

#### **Interviewer:**

Have you troubleshot a Lambda timeout and found the root cause traced back to a slow downstream dependency?

#### **Himanshu:**

Yes a function timed out intermittently and logs showed it was always stuck waiting on a specific external API call.

That external API had its own occasional slowness that the function had no timeout or fallback protection against.

Adding a shorter internal timeout with a fallback response resolved the Lambda timeouts without needing to fix the external service.
