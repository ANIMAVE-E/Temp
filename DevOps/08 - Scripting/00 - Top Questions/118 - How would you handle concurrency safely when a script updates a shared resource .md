# How would you handle concurrency safely when a script updates a shared resource from multiple runs

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-handle-concurrency-safely-when-a-script-updates-a-shared-resource-from-multiple-runs

#### **Interviewer:**

How would you handle concurrency safely when a script updates a shared resource from multiple runs?

#### **Himanshu:**

Using a lock or a conditional update mechanism ensuring only one run modifies the shared resource at a time.

Without that safeguard two concurrent runs could race and produce an inconsistent final result.

#### **Interviewer:**

Why would you prefer a conditional update mechanism over a simple lock file for coordinating concurrent runs?

#### **Himanshu:**

- A conditional update built into the resource itself avoids relying on external coordination that could fail
- Lock files risk becoming stale if a process crashes without releasing them properly
- A conditional update naturally fails safely if the resource has already changed underneath it

#### **Interviewer:**

What would you do if a script's conditional update failed because another run had already modified the resource?

#### **Himanshu:**

Retrying with the latest actual state rather than blindly overwriting whatever the other run had just changed.

That retry with fresh state avoids silently discarding a legitimate concurrent update from another script run.

#### **Interviewer:**

Would you design the script to avoid concurrent runs entirely rather than handling concurrency directly?

#### **Himanshu:**

Where feasible avoiding concurrent runs through scheduling constraints simplifies things significantly.

For a distributed system where concurrent runs are unavoidable proper concurrency handling becomes necessary.

#### **Interviewer:**

Have you dealt with a real race condition caused by concurrent script runs and how did you fix it?

#### **Himanshu:**

Yes two scheduled runs of the same script overlapped once and both attempted to update the same shared resource simultaneously.

That race caused an inconsistent result until we added a conditional update mechanism to handle the concurrency safely.

Since then the script retries safely on a conflict rather than silently producing a corrupted or inconsistent result.
