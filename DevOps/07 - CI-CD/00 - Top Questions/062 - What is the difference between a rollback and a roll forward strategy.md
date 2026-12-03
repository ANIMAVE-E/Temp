# What is the difference between a rollback and a roll forward strategy

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-a-rollback-and-a-roll-forward-strategy

#### **Interviewer:**

What is the actual difference between a rollback and a roll forward strategy?

#### **Himanshu:**

A rollback reverts to a previous known good version. A roll forward pushes a fix ahead rather than reverting anything backward.

Both address a broken deployment. They differ in whether you go back to something already proven or push forward with a new corrected version.

#### **Interviewer:**

Why would a team choose roll forward over the seemingly simpler rollback option?

#### **Himanshu:**

- A rollback might not be safe if the new version already made an irreversible change like a database migration
- Roll forward lets you fix the specific issue directly rather than losing any other good changes bundled in that same release
- Some teams prefer always moving forward as a consistent operational principle

#### **Interviewer:**

What would make a rollback unsafe in that database migration scenario?

#### **Himanshu:**

If the new version's migration already altered the database schema reverting the application code alone without also reverting that schema change could leave things in a broken inconsistent state.

This is exactly why understanding what a specific deployment changed matters before blindly choosing rollback as the default automatic response.

#### **Interviewer:**

Would you recommend defaulting to rollback for most situations and reserving roll forward for specific cases like this?

#### **Himanshu:**

Yes a reasonable default. Rollback is typically faster and simpler for most problems. Roll forward becomes necessary specifically when rollback is not safe.

Having a clear understanding of which specific deployments carry this kind of irreversible risk helps a team know in advance when roll forward will be the required approach instead.

#### **Interviewer:**

Have you had to choose roll forward over rollback for a real deployment because a rollback would have been unsafe?

#### **Himanshu:**

Yes a release included a irreversible database migration and a bug discovered afterward could not safely be addressed through a simple rollback.

We pushed a fix forward instead. Correcting the specific issue directly while preserving the already applied migration rather than risking an inconsistent state from reverting it.

That experience reinforced why understanding a deployment's actual reversibility before it even goes out matters for planning your real incident response options in advance.
