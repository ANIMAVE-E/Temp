# What is argparse used for in a Python CLI script

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-argparse-used-for-in-a-python-cli-script

#### **Interviewer:**

What is argparse used for in a Python CLI script?

#### **Himanshu:**

Argparse handles parsing command line arguments including flags options and positional values passed to the script.

It also generates a helpful usage message automatically so a script becomes self documenting for anyone running it.

#### **Interviewer:**

Why would you use argparse instead of manually parsing sys argv yourself?

#### **Himanshu:**

- Argparse handles validation type conversion and error messages automatically
- Manual parsing reinvents logic argparse already handles reliably and consistently
- The automatic help message saves time explaining usage to whoever runs the script

#### **Interviewer:**

What kinds of arguments would you make required versus optional in a real automation script?

#### **Himanshu:**

Anything essential to the script's core operation like a target environment should be required.

Anything tweaking behavior like verbosity or a dry run flag makes sense as optional with a sensible default.

#### **Interviewer:**

Would you add a dry run flag by default to any script performing destructive actions?

#### **Himanshu:**

Yes any script that deletes or modifies real infrastructure should support a dry run flag as standard practice.

That flag lets someone preview exactly what the script would do before committing to running it for real.

#### **Interviewer:**

Have you built a CLI script with argparse including a dry run flag and did it prevent a mistake?

#### **Himanshu:**

Yes our resource cleanup script used argparse with a required environment flag and an optional dry run flag defaulting to on.

Someone once ran the script without realizing dry run defaulted differently and the clear argparse help output caught that immediately.

That safeguard prevented what could have been an accidental deletion against the wrong environment entirely.
