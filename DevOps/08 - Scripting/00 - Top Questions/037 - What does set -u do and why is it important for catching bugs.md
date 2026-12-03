# What does set -u do and why is it important for catching bugs

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-does-set-u-do-and-why-is-it-important-for-catching-bugs

#### **Interviewer:**

What does set -u do and why is it important for catching bugs?

#### **Himanshu:**

Set -u makes the script exit with an error if it references an undefined variable.

Without it a undefined variable silently evaluates as an empty string which can cause subtle broken behavior.

#### **Interviewer:**

Why would a undefined variable silently becoming empty cause a real bug?

#### **Himanshu:**

- A mistyped variable name would silently produce empty output instead of an actual error
- That empty value could propagate into a dangerous command like an unintended file deletion
- Set -u surfaces that mistake immediately instead of letting it fail silently downstream

#### **Interviewer:**

Can you give a concrete example of how a silently empty variable could cause real damage?

#### **Himanshu:**

A typo in a variable holding a target directory for cleanup could silently expand to nothing at all.

A command built around that empty value could then operate on the wrong path entirely without any warning.

#### **Interviewer:**

Would you always combine set -u with set -e or use them independently depending on the script?

#### **Himanshu:**

Combining them together as set -eu is the common pattern since both guard against different classes of silent failure.

Using them together gives much stronger protection than relying on just one of the two alone.

#### **Interviewer:**

Have you caught a real bug specifically because set -u was enabled in a script?

#### **Himanshu:**

Yes a typo in a variable name inside a cleanup script would have silently expanded to an empty path without set -u.

Set -u caught that immediately with a clear error rather than letting the script run against an empty path.

That single catch justified making set -u a mandatory standard across every script the team wrote after that.
