# What is the difference between $1 $@ and $* in a Bash script

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-1-and-in-a-bash-script

#### **Interviewer:**

What is the actual difference between the first positional argument all arguments as a list and all arguments as a single string in Bash?

#### **Himanshu:**

The first positional variable holds just the very first argument passed to the script.

The all arguments as list form preserves each argument separately while the all arguments as string form joins them into one single value.

#### **Interviewer:**

Why would that distinction between preserving separate arguments versus joining them into one matter in practice?

#### **Himanshu:**

- An argument containing a space would get split incorrectly if arguments were joined into one string
- The list preserving form correctly keeps each argument intact even with embedded spaces
- Choosing the wrong form can silently break a script handling arguments with spaces in them

#### **Interviewer:**

Would you recommend always using the list preserving form over the joined string form?

#### **Himanshu:**

Yes almost always. The list preserving form correctly quoted is the safer default for passing arguments onward reliably.

I would reach for the joined string form only in the rare case where combining everything into one value was intended.

#### **Interviewer:**

What would go wrong if a script used the joined string form to pass arguments to another command?

#### **Himanshu:**

An argument containing a space would get incorrectly split into multiple separate arguments by the receiving command.

That mistake could cause the receiving command to misinterpret what should have been a single combined argument.

#### **Interviewer:**

Have you debugged a real bug caused by using the wrong form when forwarding arguments in Bash?

#### **Himanshu:**

Yes a wrapper script used the joined string form to forward arguments and broke whenever an argument contained a space.

Switching to the properly quoted list preserving form fixed it immediately without any other changes needed.

It was a small fix but the kind of subtle bug that only shows up once someone passes an unusual argument.
