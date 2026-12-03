# What is the difference between a synchronous and an asynchronous script for calling many APIs

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-a-synchronous-and-an-asynchronous-script-for-calling-many-apis

#### **Interviewer:**

What is the actual difference between a synchronous and an asynchronous script for calling many APIs?

#### **Himanshu:**

A synchronous script waits for each API call to finish before starting the next one in sequence.

An asynchronous script kicks off multiple calls concurrently and processes results as each one completes.

#### **Interviewer:**

Why would that concurrency matter for a script calling many independent APIs?

#### **Himanshu:**

- Most of the time spent waiting on an API call is idle network waiting rather than actual computation
- Running calls concurrently lets that idle waiting overlap instead of stacking up sequentially
- Total script runtime drops dramatically once calls no longer wait on each other unnecessarily

#### **Interviewer:**

Would you always choose asynchronous over synchronous given that speed benefit?

#### **Himanshu:**

Not always. A small number of calls or a simple script might not be worth the added complexity async introduces.

Synchronous code is easier to read and debug which sometimes outweighs the speed benefit for simple cases.

#### **Interviewer:**

What risk does an asynchronous script introduce that a synchronous one does not have?

#### **Himanshu:**

Hitting rate limits faster since many calls fire off nearly simultaneously rather than naturally spaced out sequentially.

An asynchronous script needs its own concurrency limits and backoff logic to avoid overwhelming the API it is calling.

#### **Interviewer:**

Have you converted a slow synchronous script into an asynchronous one and seen a speed improvement?

#### **Himanshu:**

Yes a script checking health across hundreds of internal services took many minutes running synchronously one at a time.

Converting it to async with a concurrency limit cut that runtime down to under a minute for the same set of checks.

The speed gain was dramatic but I did have to add rate limiting to avoid overwhelming any single service being checked.
