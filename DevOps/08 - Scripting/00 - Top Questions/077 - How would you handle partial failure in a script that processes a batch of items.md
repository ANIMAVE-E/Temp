# How would you handle partial failure in a script that processes a batch of items

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-handle-partial-failure-in-a-script-that-processes-a-batch-of-items

#### **Interviewer:**

How would you handle partial failure in a script that processes a batch of items?

#### **Himanshu:**

Wrapping each item's processing in its own error handling so one failure does not stop the rest of the batch.

Collecting successes and failures separately then reporting a clear summary once the batch has finished.

#### **Interviewer:**

Why would you want the script to continue processing remaining items rather than stopping on the first failure?

#### **Himanshu:**

- Most batch failures are isolated to a specific item rather than the whole batch
- Stopping early would leave many perfectly fine items unprocessed for no real reason
- Continuing maximizes actual progress while still capturing what specifically failed

#### **Interviewer:**

Would this continue on failure behavior always be the right choice for every batch script?

#### **Himanshu:**

Not always. Some batches need to stop immediately if an early failure signals a systemic problem affecting everything.

Choosing between failing fast and continuing depends on whether failures are independent per item or reflect a shared root cause.

#### **Interviewer:**

What would you include in the final summary report for a batch that had some partial failures?

#### **Himanshu:**

The total processed count how many succeeded how many failed and the actual specific reason for each failure.

That detailed summary lets someone quickly see the overall health of the batch run without digging through raw logs.

#### **Interviewer:**

Have you built a real batch script with this kind of partial failure handling and did it prove useful?

#### **Himanshu:**

Yes a script processing hundreds of resources continued past individual failures and reported a clear summary at the end.

That summary once revealed a handful of failures all sharing the same actual root cause across otherwise successful items.

Continuing past those isolated failures let the batch finish processing everything else rather than stopping prematurely.
