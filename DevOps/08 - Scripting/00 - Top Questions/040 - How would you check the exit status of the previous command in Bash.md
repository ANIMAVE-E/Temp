# How would you check the exit status of the previous command in Bash

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-check-the-exit-status-of-the-previous-command-in-bash

#### **Interviewer:**

How would you check the exit status of the previous command in Bash?

#### **Himanshu:**

Reading the special variable holding the previous command's exit status immediately after that command runs.

Comparing it against zero tells whether the previous command succeeded or failed.

#### **Interviewer:**

Why would you check that immediately rather than after running another command in between?

#### **Himanshu:**

- That special variable updates after every single command that runs
- Running anything else overwrites it with that new command's own exit status
- Checking it immediately guarantees it reflects the actual command you care about

#### **Interviewer:**

Would you prefer checking that exit status explicitly or just relying on set -e to handle failures automatically?

#### **Himanshu:**

For most cases set -e handles it automatically without needing an explicit check cluttering the script.

An explicit check makes more sense when the script needs custom handling rather than simply exiting on failure.

#### **Interviewer:**

What would a custom handling scenario look like where an explicit exit status check makes sense?

#### **Himanshu:**

A health check command that might fail intentionally where the script wants to retry rather than exit immediately.

In that case explicitly checking the exit status lets the script decide its own next action rather than stopping outright.

#### **Interviewer:**

Have you used an explicit exit status check in a real script for this kind of custom retry handling?

#### **Himanshu:**

Yes a health check loop explicitly checked the previous command's exit status to decide whether to retry or give up.

Relying on set -e alone would have stopped the entire script on the first failed health check rather than retrying.

That explicit check gave the script the flexibility it needed for that specific retry behavior.
