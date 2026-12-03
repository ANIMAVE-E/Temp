# What is the risk of using shell=True with subprocess and how would you avoid it

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-risk-of-using-shell-true-with-subprocess-and-how-would-you-avoid-it

#### **Interviewer:**

What is the actual risk of using shell true with subprocess and how would you avoid it?

#### **Himanshu:**

Shell true passes the command through an actual shell which can interpret special characters from untrusted input dangerously.

Avoiding it means using the list based argument form which does not invoke a shell to interpret anything.

#### **Interviewer:**

Can you give a concrete example of how shell true could be exploited with untrusted input?

#### **Himanshu:**

- A filename containing a semicolon could chain in an entirely unintended second command
- That chained command would execute with whatever real permissions the script itself has
- This is a classic command injection vulnerability rather than a theoretical edge case

#### **Interviewer:**

Would you ever accept the risk of shell true for a specific legitimate reason?

#### **Himanshu:**

Only when the script needs actual shell features like pipes and the input is fully controlled and never untrusted.

Even then I would prefer restructuring the logic in Python itself to avoid needing shell true entirely if at all possible.

#### **Interviewer:**

What would you do if you inherited a script already using shell true with untrusted input?

#### **Himanshu:**

Treating it as a real security vulnerability requiring an actual fix rather than a stylistic preference to eventually clean up.

I would prioritize rewriting it to use the safer list based form as soon as reasonably possible.

#### **Interviewer:**

Have you found a real script using shell true dangerously and what did you do about it?

#### **Himanshu:**

Yes an internal tool used shell true while passing a user supplied value directly into the command string.

That was a real command injection vulnerability which I flagged and fixed immediately by switching to list based arguments.

It became a standard thing I now specifically look for whenever reviewing any script calling external commands.
