# How do environment variables get inherited by child processes

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-environment-variables-get-inherited-by-child-processes

#### **Interviewer:**

How do environment variables get passed down to child processes?

#### **Himanshu:**

When a process spawns a child and the child receives a copy of the parent's environment automatically.

Only the exported variables though and not every shell variable that happens to exist.

#### **Interviewer:**

Is that inheritance a two way thing or strictly one direction?

#### **Himanshu:**

Strictly one direction.

The child can change its own copy of a variable however it wants.

None of that flows back up to the parent process at all.

#### **Interviewer:**

Why does that direction matter when debugging a script?

#### **Himanshu:**

People often expect setting a variable inside a subshell or a called script to affect the parent script that called it and it simply does not work that way.

That is a common source of confusion and especially in scripts that call other scripts and expect shared state between them.

#### **Interviewer:**

How would you pass a value back from a child process to its parent. If you needed to?

#### **Himanshu:**

You cannot do it directly through environment variables. Since that inheritance only flows downward.

You would need another mechanism entirely and writing the value to a temporary file and using the child's exit code for a simple signal or some other explicit communication method.

#### **Interviewer:**

Does every child process always get a full copy of the parent's environment or can that be controlled?

#### **Himanshu:**

It can be controlled.

Tools like env allow you to run a command with a completely different and controlled environment and rather than the normal inherited one.

That is useful for testing how a program behaves under a specific minimal environment and without needing to change your own shell's variables to do it.
