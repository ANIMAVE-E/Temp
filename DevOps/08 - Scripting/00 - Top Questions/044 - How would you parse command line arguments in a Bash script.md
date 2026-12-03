# How would you parse command line arguments in a Bash script

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-parse-command-line-arguments-in-a-bash-script

#### **Interviewer:**

How would you parse command line arguments in a Bash script?

#### **Himanshu:**

Using getopts for simple flag based arguments or manually looping through the positional parameters for more complex parsing.

Getopts handles common patterns like single character flags cleanly without needing to write that loop logic by hand.

#### **Interviewer:**

Why would you reach for a manual loop instead of getopts for more complex argument parsing needs?

#### **Himanshu:**

- Getopts only supports single character flags rather than longer named options
- A manual loop gives full control over parsing logic for more unusual argument patterns
- Complex scripts often need long form flags that getopts alone cannot handle

#### **Interviewer:**

How would you validate that required arguments were provided rather than silently missing?

#### **Himanshu:**

Checking after parsing whether each required variable got set and exiting with a clear error message if not.

That explicit check catches a missing argument immediately rather than letting the script fail confusingly further down.

#### **Interviewer:**

Would you write a usage help message alongside the argument parsing logic?

#### **Himanshu:**

Yes always. A clear usage message makes the script self documenting for anyone running it without prior context.

That help output usually gets triggered by an explicit help flag or shown automatically when a required argument is missing.

#### **Interviewer:**

Have you written a real Bash script with proper argument parsing and a clear usage message?

#### **Himanshu:**

Yes a deployment script parsed a required environment flag and an optional dry run flag with a clear usage message.

That usage message once helped a new team member figure out the correct invocation without needing to ask anyone.

It reinforced how much a small amount of upfront parsing effort improves a script's usability for everyone else.
