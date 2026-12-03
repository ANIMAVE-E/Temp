# What is the difference between export and a plain shell variable

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-export-and-a-plain-shell-variable

#### **Interviewer:**

What is the difference between a regular shell variable and an exported one?

#### **Himanshu:**

A plain variable only exists inside your current shell.

Run a script or launch another program from that shell and it will not see that variable at all.

#### **Interviewer:**

And export changes that?

#### **Himanshu:**

Yes. Export marks a variable to be passed into the environment of any child process you launch after that point.

That is really the entire difference between the two.

#### **Interviewer:**

Would a variable set before being exported still take effect once you export it later?

#### **Himanshu:**

Yes.

Export VARNAME and without assigning a new value and just marks an existing variable as exported going forward.

It does not need to be set and exported in the same single line. Though people often write it that way for convenience.

#### **Interviewer:**

Is there a way to see which variables in your current shell are exported and versus just local?

#### **Himanshu:**

Export -p lists every currently exported variable.

Comparing that against the full output of just running set. This shows every variable including non exported ones and shows you the difference clearly.

That is a handy way to confirm whether a variable a script depends on will be visible to a subprocess or not.
