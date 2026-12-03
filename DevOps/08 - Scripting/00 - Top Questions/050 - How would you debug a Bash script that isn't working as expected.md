# How would you debug a Bash script that isn't working as expected

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-debug-a-bash-script-that-isnt-working-as-expected

#### **Interviewer:**

How would you debug a Bash script that isn't working as expected?

#### **Himanshu:**

Running it with trace mode enabled to see every command as it executes along with its expanded arguments.

Adding targeted echo statements around the specific section suspected of causing the incorrect behavior.

#### **Interviewer:**

Why would trace mode give more insight than simply reading through the script's source code carefully?

#### **Himanshu:**

- Trace mode shows the actual expanded values of variables rather than the literal code as written
- It reveals exactly which branch of a conditional executed during that specific run
- Reading source code alone cannot show what values a variable held at runtime

#### **Interviewer:**

Would you leave trace mode enabled permanently or only turn it on temporarily while debugging?

#### **Himanshu:**

Only temporarily. Trace mode produces a lot of verbose output that would clutter normal runs unnecessarily.

I would enable it just for the debugging session and remove it once the actual root cause was found and fixed.

#### **Interviewer:**

What would you do if the bug only appeared intermittently rather than every single time the script ran?

#### **Himanshu:**

Adding detailed logging that persists across runs so the next occurrence leaves enough evidence to investigate.

An intermittent bug often points toward a timing or environment dependent issue rather than a straightforward logic error.

#### **Interviewer:**

Have you debugged a real intermittent Bash bug using this kind of approach?

#### **Himanshu:**

Yes a script failed intermittently and trace mode alone did not catch it since the failure was timing dependent.

Adding persistent logging around the suspected section eventually captured the exact conditions during a real failure occurrence.

That log revealed a race condition with a background process the script had assumed would already be finished.
