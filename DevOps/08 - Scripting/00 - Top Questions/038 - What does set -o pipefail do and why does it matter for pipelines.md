# What does set -o pipefail do and why does it matter for pipelines

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-does-set-o-pipefail-do-and-why-does-it-matter-for-pipelines

#### **Interviewer:**

What does set -o pipefail do and why does it matter for pipelines?

#### **Himanshu:**

Pipefail makes a pipeline's exit status reflect the last command that failed rather than only the final command.

Without it a failing command earlier in a pipeline could be masked by a later command that succeeded.

#### **Interviewer:**

Why would that masking be dangerous specifically in an automation pipeline?

#### **Himanshu:**

- A failed step earlier in the pipeline could go completely unnoticed
- The script would report success even though real work failed silently
- Pipefail ensures that failure surfaces rather than getting hidden behind a later success

#### **Interviewer:**

Can you give a concrete example of a pipeline where this masking would happen?

#### **Himanshu:**

A command that fails piped into grep that happens to still succeed would report an overall success without pipefail.

With pipefail enabled that earlier failure would be reflected correctly in the overall exit status instead.

#### **Interviewer:**

Would you enable pipefail alongside set -e and set -u as a standard combination?

#### **Himanshu:**

Yes combining all three as set -euo pipefail has become a common defensive standard for serious automation scripts.

Together they catch a much broader range of silent failures than any single one of them alone would catch.

#### **Interviewer:**

Have you caught a real masked pipeline failure specifically because pipefail was enabled?

#### **Himanshu:**

Yes a backup script piped a failing compression command into a logging command that always succeeded.

Without pipefail the script reported success even though the actual backup had silently failed to compress correctly.

Enabling pipefail surfaced that failure immediately and we caught the broken backup before it became a real problem.
