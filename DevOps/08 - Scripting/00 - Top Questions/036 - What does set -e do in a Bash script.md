# What does set -e do in a Bash script

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-does-set-e-do-in-a-bash-script

#### **Interviewer:**

What does set -e do in a Bash script?

#### **Himanshu:**

Set -e makes the script exit immediately if any command returns a nonzero exit status.

Without it a failing command would just continue on to the next line as if nothing had gone wrong.

#### **Interviewer:**

Why would that silent continuation be dangerous in an automation script?

#### **Himanshu:**

- A failed step could leave the script continuing on top of a broken or incomplete state
- Later steps might assume the failed step succeeded and behave incorrectly
- Set -e turns a silent failure into an immediate stop before further damage happens

#### **Interviewer:**

Are there situations where set -e would not catch a failing command the way you might expect?

#### **Himanshu:**

Yes a failing command inside a conditional or as part of a pipeline can slip past set -e depending on the actual context.

That is exactly why additional safeguards like pipefail often get combined alongside set -e for fuller actual coverage.

#### **Interviewer:**

Would you always enable set -e for every script you write?

#### **Himanshu:**

For almost every automation script yes since silent failures are far more dangerous than a script stopping too eagerly.

A interactive script meant to keep going despite individual failures might be the rare exception where I would skip it.

#### **Interviewer:**

Have you seen a real script cause damage specifically because it lacked set -e?

#### **Himanshu:**

Yes a deployment script lacked set -e and a failed step midway did not stop the rest of the script from running.

It left the environment in a broken half deployed state that took real effort to manually clean up afterward.

Adding set -e to every deployment script became a hard requirement on that team immediately after that incident.
