# How would you use the subprocess module in Python to safely call external commands

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-use-the-subprocess-module-in-python-to-safely-call-external-commands

#### **Interviewer:**

How would you use the subprocess module in Python to safely call external commands?

#### **Himanshu:**

Passing command arguments as an actual list rather than a single combined string to avoid shell interpretation issues.

Explicitly checking the return code and capturing output rather than assuming the command succeeded silently.

#### **Interviewer:**

Why would you prefer passing arguments as a list rather than a single string?

#### **Himanshu:**

- A list based call avoids the shell parsing arguments in unexpected ways
- It removes an entire class of injection risk from unsanitized input
- List based calls handle special characters or spaces in arguments correctly

#### **Interviewer:**

What would you do if the external command needed to run inside an actual shell for something like pipes?

#### **Himanshu:**

Explicitly opting into shell mode only when necessary and being extremely careful about what input reaches it.

That explicit opt in keeps the safer default behavior everywhere else the script does not need shell features.

#### **Interviewer:**

How would you handle a subprocess call that hangs indefinitely without ever completing?

#### **Himanshu:**

Setting an explicit timeout on the call so the script fails clearly rather than hanging forever.

Without timeout handling one stuck external command could silently block the entire automation script indefinitely.

#### **Interviewer:**

Have you used subprocess this way in a real script and did the list based approach avoid a real issue?

#### **Himanshu:**

Yes a script calling an external tool with a filename argument once received a filename containing spaces from user input.

Using the list based call form handled that correctly where a naive string based shell call would have broken.

It reinforced why I default to list based subprocess calls unless shell features are explicitly required.
