# How would you write a Bash script that performs a health check and retries a few times before failing

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-bash-script-that-performs-a-health-check-and-retries-a-few-times-before-failing

#### **Interviewer:**

How would you write a Bash script that performs a health check and retries a few times before failing?

#### **Himanshu:**

Wrapping the health check command inside a loop with a defined maximum attempt count and a short delay between each try.

If every attempt fails the script exits with a clear error after exhausting that maximum attempt count.

#### **Interviewer:**

Why would you add a delay between retry attempts rather than checking again immediately?

#### **Himanshu:**

- A transient issue like a service still starting up often needs real time to resolve itself
- Checking immediately without any delay wastes retries on a condition that has not had time to change
- A short delay gives the underlying condition a fair chance to recover between checks

#### **Interviewer:**

Would you use a fixed delay between retries or something like exponential backoff for a health check specifically?

#### **Himanshu:**

For a short health check loop a fixed delay is usually simple and sufficient given a bounded small number of retries.

Exponential backoff makes more sense for a longer running retry scenario rather than a quick bounded health check.

#### **Interviewer:**

What would you log when the health check exhausts all its retries and fails?

#### **Himanshu:**

The number of attempts made and the actual error or response from the last failed attempt for context.

That detail helps whoever investigates understand exactly what state the service was in when the check gave up.

#### **Interviewer:**

Have you built this kind of retrying health check script and did it prove useful in practice?

#### **Himanshu:**

Yes a deployment script performed a health check with retries after starting a service to confirm it came up correctly.

That retry logic avoided false failures during the brief window while the service was still legitimately starting up.

Without those retries the deployment script would have failed prematurely on a service that was about to become healthy.
