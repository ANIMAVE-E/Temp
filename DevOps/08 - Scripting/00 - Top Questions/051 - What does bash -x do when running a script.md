# What does bash -x do when running a script

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-does-bash-x-do-when-running-a-script

#### **Interviewer:**

What does running bash with the trace flag do when running a script?

#### **Himanshu:**

It prints every command to standard error right before executing it along with its expanded variable values.

That visibility makes it easy to see exactly what the script is doing step by step during execution.

#### **Interviewer:**

Why would you want to see expanded variable values rather than just the literal command as written in the script?

#### **Himanshu:**

- A bug often comes from a variable holding an unexpected value at runtime
- Seeing the expanded command reveals exactly what gets executed
- The literal source code alone cannot show what a variable's actual runtime value was

#### **Interviewer:**

Would you enable this trace flag for the entire script or only around a specific suspected section?

#### **Himanshu:**

For a short script the whole thing is fine. For a longer script wrapping just the suspected section keeps output more manageable.

Bash supports toggling trace mode on and off mid script which lets you scope it precisely to where it is needed.

#### **Interviewer:**

What would you watch out for regarding sensitive data when using this trace flag?

#### **Himanshu:**

Any secret or credential value would get printed in plain text as part of the trace output.

I would avoid using trace mode on any section of a script handling real secrets to prevent leaking them into logs.

#### **Interviewer:**

Have you used this trace flag to solve a real bug in a Bash script?

#### **Himanshu:**

Yes a script behaved unexpectedly and trace mode revealed a variable held an actual empty value rather than what was expected.

That visibility immediately pointed to an earlier step that had silently failed to set the variable correctly.

Without trace mode that bug would have taken much longer to track down through code reading alone.
