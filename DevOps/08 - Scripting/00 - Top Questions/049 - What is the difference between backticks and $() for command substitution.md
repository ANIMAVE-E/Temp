# What is the difference between backticks and $() for command substitution

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-backticks-and-for-command-substitution

#### **Interviewer:**

What is the actual difference between backticks and dollar parentheses for command substitution in Bash?

#### **Himanshu:**

Both capture a command's output as a value but the dollar parentheses form is the modern preferred syntax.

Backticks become hard to read and nest correctly once a command substitution needs another one inside it.

#### **Interviewer:**

Why would nesting command substitutions be so much harder with backticks specifically?

#### **Himanshu:**

- Backticks require escaping the inner backticks which quickly becomes visually confusing
- The dollar parentheses form nests cleanly without any special escaping needed
- Readability suffers badly with nested backticks even for a fairly short expression

#### **Interviewer:**

Would you still encounter backticks in real scripts today or are they obsolete at this point?

#### **Himanshu:**

They still show up in older scripts and some style guides but modern scripts should prefer the newer syntax.

I would update backticks to the modern form whenever I touch a legacy script for an unrelated reason anyway.

#### **Interviewer:**

Is there any functional difference beyond readability between the two forms?

#### **Himanshu:**

Mostly it is about readability and nesting though some subtle escaping edge cases behave differently between the two forms.

Those edge cases are rare enough that readability is really the dominant practical reason to prefer one over the other.

#### **Interviewer:**

Have you run into a real script using backticks that caused confusion because of nesting?

#### **Himanshu:**

Yes a old script used nested backticks that were nearly impossible to read correctly at a glance.

Rewriting it with the dollar parentheses form immediately made the actual logic clear without changing any real behavior.

It reinforced why I default to the modern syntax even in scripts that otherwise still use fairly old conventions.
