# What is the difference between a subshell and the main shell in Bash

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-a-subshell-and-the-main-shell-in-bash

#### **Interviewer:**

What is the actual difference between a subshell and the main shell in Bash?

#### **Himanshu:**

A subshell runs as a separate child process with its own copy of the environment inherited from the main shell.

Changes made inside a subshell like variable assignments do not propagate back to the main shell once it exits.

#### **Interviewer:**

Why would that isolation matter when writing a script relying on a variable set inside a loop?

#### **Himanshu:**

- A pipeline often runs its right hand side in a subshell
- A variable set inside that subshell would silently disappear once the pipeline finishes
- That silent disappearance is a common source of confusing bugs in Bash scripts

#### **Interviewer:**

Can you give a concrete example of a script accidentally losing a variable this way?

#### **Himanshu:**

A while loop reading from a pipe runs in a subshell so a counter incremented inside it resets after the loop ends.

The script's author expects that counter to reflect the total processed but it silently stays at its original starting value.

#### **Interviewer:**

How would you rewrite that example to avoid losing the counter's value?

#### **Himanshu:**

Using process substitution instead of a pipe so the loop runs in the main shell rather than a subshell.

That change keeps the counter's updates visible after the loop finishes rather than losing them to subshell isolation.

#### **Interviewer:**

Have you debugged a real script that lost state due to this exact subshell behavior?

#### **Himanshu:**

Yes a script counting processed lines through a piped while loop always reported zero regardless of actual input size.

Tracing it back revealed the classic subshell issue and switching to process substitution fixed the counter immediately.

It taught me to watch for this exact pattern anytime a script pipes into a while loop expecting state to persist afterward.
