# How would you test a destructive script safely before running it against production

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-test-a-destructive-script-safely-before-running-it-against-production

#### **Interviewer:**

How would you test a destructive script safely before running it against production?

#### **Himanshu:**

Running it first in dry run mode to preview exactly what actions it would take without performing them.

Then running it against an isolated test environment mirroring production before ever touching the real one.

#### **Interviewer:**

Why would you want both a dry run preview and a separate test environment run rather than relying on just one?

#### **Himanshu:**

- A dry run catches logic mistakes without any actual risk of real damage
- A real test environment run catches issues a dry run alone might miss like real API behavior
- Together they cover both the planning logic and the actual execution behavior

#### **Interviewer:**

What would you look for specifically when reviewing dry run output before trusting it?

#### **Himanshu:**

Confirming the scope of affected resources matches what was intended and nothing unexpected is included.

An unexpectedly large scope in the dry run output is often the first sign something is wrong with the logic.

#### **Interviewer:**

Would you still add a manual confirmation step even after both a dry run and a test environment validation?

#### **Himanshu:**

Yes for a truly destructive action a manual confirmation adds one final actual safeguard against a careless mistake.

That extra step costs very little and meaningfully reduces the risk of an accidental real production run.

#### **Interviewer:**

Have you caught a real bug in a destructive script using this dry run and test environment approach?

#### **Himanshu:**

Yes a dry run once revealed a cleanup script would have matched far more resources than intended due to a filter bug.

Catching that in dry run mode avoided what would have been a significant accidental deletion in a real environment.

It reinforced why I never skip dry run and test environment validation for anything destructive.
