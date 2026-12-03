# How would you design a pipeline that supports zero downtime schema changes

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-design-a-pipeline-that-supports-zero-downtime-schema-changes

#### **Interviewer:**

How would you design a pipeline that supports zero downtime schema changes?

#### **Himanshu:**

Structuring breaking schema changes into multiple smaller backward compatible steps rather than one single risky change.

Each step deployed and verified independently before proceeding to the next. Never breaking either the old or new application version during the transition.

#### **Interviewer:**

What would this multi step process look like for something like renaming a column?

#### **Himanshu:**

- Add the new column alongside the old one without removing anything yet
- Update the application to write to both columns while still reading from the old one
- Backfill existing data into the new column
- Switch the application to read from the new column and eventually remove the old one

#### **Interviewer:**

Why does this gradual multi step approach matter more than simply renaming the column directly in one single migration?

#### **Himanshu:**

Because a direct rename would break the old application version instantly the moment the migration runs. Even before the new application code deploys.

This gradual approach ensures every single step remains safe for both old and new application versions to coexist with throughout the entire transition.

#### **Interviewer:**

Does this kind of multi step schema change take longer than a simple direct migration?

#### **Himanshu:**

Yes takes real additional time and coordination across multiple separate deployments rather than one single change.

That added time is a real tradeoff you accept specifically in exchange for avoiding any actual downtime during the transition.

#### **Interviewer:**

Have you executed a real multi step zero downtime schema change and how long did the full transition take?

#### **Himanshu:**

Yes we executed exactly this pattern for renaming a critical column. Spreading it across four separate deployments over roughly two weeks to give each step time to fully verify before proceeding.

That gradual careful pace meant our production traffic never experienced any downtime or errors throughout the entire multi step transition.

It reinforced why patient careful schema evolution is worth the extra coordination time for anything touching a table our production traffic depended on continuously.
