# What is mean time to recovery and how does pipeline design affect it

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-mean-time-to-recovery-and-how-does-pipeline-design-affect-it

#### **Interviewer:**

What is mean time to recovery and how does actual pipeline design affect it?

#### **Himanshu:**

Mean time to recovery measures how quickly a team restores service after an incident or failed deployment.

Pipeline design affects it directly since a fast reliable rollback path lets a team recover in minutes rather than hours.

#### **Interviewer:**

What specific pipeline capabilities would you build to improve mean time to recovery?

#### **Himanshu:**

- A fast one command rollback to the last known good deployment
- Feature flags letting a team disable a problematic change without a full redeploy
- Good observability so the actual root cause is found quickly rather than guessed at

#### **Interviewer:**

Why would feature flags help recovery time more than relying purely on a rollback?

#### **Himanshu:**

A flag can disable just the problematic behavior instantly. A full rollback might take longer and could undo other good changes bundled with it.

Having both options available gives a team flexibility to choose whichever recovers service fastest for a given incident.

#### **Interviewer:**

Would you invest equally in preventing failures and in recovering from them quickly?

#### **Himanshu:**

Both matter but recovery speed deserves real investment too since no amount of prevention eliminates every possible failure.

A team that recovers fast turns an incident into a minor blip rather than a prolonged outage even when prevention efforts occasionally fail.

#### **Interviewer:**

Have you improved mean time to recovery on a real team through pipeline design changes?

#### **Himanshu:**

Yes our rollback process used to involve several manual steps that could take over half an hour to complete during an incident.

We built a automated one command rollback tied directly into the pipeline which cut that recovery time down to just a few minutes.

The next real incident we had was resolved so quickly that most users never noticed anything had gone wrong at all.
