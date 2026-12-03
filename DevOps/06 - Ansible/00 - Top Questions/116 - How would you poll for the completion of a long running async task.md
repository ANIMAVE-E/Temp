# How would you poll for the completion of a long running async task

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-poll-for-the-completion-of-a-long-running-async-task

#### **Interviewer:**

How would you poll for the completion of a long running async task?

#### **Himanshu:**

Setting a nonzero poll interval on the async task itself. Ansible then automatically checks back at that interval until the task finishes or the async timeout is reached.

For a task that used poll zero instead you would explicitly use the async_status module later to manually check on it.

#### **Interviewer:**

What happens if the async timeout is reached before the task finishes?

#### **Himanshu:**

- The task is reported as failed due to timing out
- The actual underlying operation may still be running in the background on the remote host
- You would need to separately check on or manage that still running operation outside of Ansible's own awareness at that point

#### **Interviewer:**

Why does that last point about the operation potentially still running matter for how you set the async timeout value?

#### **Himanshu:**

Because a timeout set too short could report a false failure for a task that was still progressing normally in the background.

Setting the timeout to a realistic value based on the task's actual expected duration avoids that misleading false failure signal.

#### **Interviewer:**

Would you recommend setting a generous timeout by default to avoid this false failure risk?

#### **Himanshu:**

Within reason yes. Generous but not unlimited. An overly long timeout could mask a task that has hung rather than just taking longer than typical.

Balancing a realistic expected duration against enough margin for normal variance is the goal rather than picking an arbitrarily large value just to avoid ever seeing a timeout.

#### **Interviewer:**

Have you had to tune an async task's timeout after seeing a false failure from setting it too aggressively short?

#### **Himanshu:**

Yes a data processing async task occasionally reported as failed due to timeout even though checking manually afterward confirmed it had completed successfully just slightly later than our original timeout allowed.

Increasing that timeout to reflect the task's actual typical duration with reasonable margin eliminated those false failures completely.

It was a good reminder to base async timeouts on real observed behavior rather than an initial guess that turned out to be slightly too conservative for that specific task's actual normal variance.
