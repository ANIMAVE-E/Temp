# What is redirection in the shell

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-redirection-in-the-shell

#### **Interviewer:**

What does redirection mean in the shell?

#### **Himanshu:**

It means sending output somewhere other than the screen and usually to a file.

The greater than symbol overwrites the target file completely.

Two greater than symbols append to it instead and without wiping out what was already there.

#### **Interviewer:**

What about redirecting input and not just output?

#### **Himanshu:**

You can do that too and using the less than symbol.

That feeds a file into a command as input and instead of you typing it manually.

It is less common than output redirection in day to day use. But it does still show up and especially in scripting.

#### **Interviewer:**

Can you give a real example of when input redirection is useful?

#### **Himanshu:**

Sure. Feeding a SQL file into a database client is a classic one.

Something like mysql database name less than file dot sql runs every statement in that file and without needing to paste it in manually or open an interactive session.

#### **Interviewer:**

What is the difference between overwriting a file accidentally with a single greater than symbol and versus appending?

#### **Himanshu:**

A single greater than completely replaces the file's existing content and with no warning at all.

If you meant to append log output but used a single arrow by mistake and you would lose everything that was previously in that file.

That is a easy mistake to make and it has definitely bitten people before and especially when writing a script in a hurry.

Some shells offer a noclobber setting that blocks accidental overwrites like that and refusing to redirect over an existing file unless you explicitly force it.
