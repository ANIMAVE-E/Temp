# What is the difference between using set -e alone and combining set -euo pipefail

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-using-set-e-alone-and-combining-set-euo-pipefail

#### **Interviewer:**

What is the actual difference between using set -e alone and combining set -euo pipefail together?

#### **Himanshu:**

Set -e alone only catches a command failing directly. It misses undefined variables and masked pipeline failures entirely.

Combining all three closes those specific gaps giving the script much broader real protection against silent failure.

#### **Interviewer:**

Why would relying on only set -e alone still leave a script vulnerable to real bugs?

#### **Himanshu:**

- An undefined variable would still silently evaluate to empty without set -u
- A failing command inside a pipeline could still be masked without pipefail
- Set -e alone covers only the simplest and most obvious failure case

#### **Interviewer:**

Would you ever deliberately choose to use only set -e without the other two flags?

#### **Himanshu:**

Rarely and only for a trivial script with no pipelines and no chance of an undefined variable mattering.

For anything running against real infrastructure I would default to the full combination rather than the partial protection.

#### **Interviewer:**

Is there ever a downside to enabling all three flags together on every script by default?

#### **Himanshu:**

Occasionally a intentional pattern like checking a command's exit code without exiting needs a small explicit workaround.

That tradeoff is usually worth it since the added strictness catches far more real bugs than it gets in the way.

#### **Interviewer:**

Have you standardized set -euo pipefail across a real team's scripts and did it reduce incidents?

#### **Himanshu:**

Yes after a few incidents caused by silent failures we made set -euo pipefail a mandatory line at the top of every script.

That standard measurably reduced the number of silent failure incidents the team dealt with over the following months.

It became one of the simplest highest leverage changes we made to our overall script reliability practices.
