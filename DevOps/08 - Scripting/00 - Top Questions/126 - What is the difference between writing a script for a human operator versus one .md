# What is the difference between writing a script for a human operator versus one meant to run unattended

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-writing-a-script-for-a-human-operator-versus-one-meant-to-run-unattended

#### **Interviewer:**

What is the actual difference between writing a script for a human operator versus one meant to run unattended?

#### **Himanshu:**

A human operated script can prompt for input and pause for confirmation before a risky action proceeds.

An unattended script must make every decision automatically since no human is there to confirm anything.

#### **Interviewer:**

Why would that lack of a human confirmation step change how carefully you design an unattended script?

#### **Himanshu:**

- An unattended script needs far stronger built in safety checks since nobody can catch a mistake in the moment
- Error handling has to be more comprehensive since there is no human to intervene mid run
- The bar for testing and validation rises significantly for anything running without oversight

#### **Interviewer:**

Would you add a dry run or confirmation flag to an unattended script anyway for the rare manual invocation?

#### **Himanshu:**

Yes supporting both modes lets the same script run safely unattended while still allowing a manual confirmed run when needed.

That flexibility avoids maintaining two separate scripts for what is fundamentally the same underlying actual logic.

#### **Interviewer:**

What would you do differently about logging between these two kinds of scripts?

#### **Himanshu:**

An unattended script needs far more thorough logging since that log becomes the only actual record of what happened.

A human operated script can rely partly on the operator's own observation during the run rather than needing exhaustive logs.

#### **Interviewer:**

Have you converted a real human operated script into one meant to run unattended and what changed?

#### **Himanshu:**

Yes a script originally requiring manual confirmation at each step needed a full rework to run unattended on a schedule.

Adding comprehensive logging and stronger safety checks replaced the human judgment the script previously relied on.

That rework took real effort but was necessary before trusting the script to run without any actual human oversight.
