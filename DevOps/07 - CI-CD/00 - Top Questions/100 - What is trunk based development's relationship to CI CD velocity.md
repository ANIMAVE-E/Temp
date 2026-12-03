# What is trunk based development's relationship to CI CD velocity

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-trunk-based-developments-relationship-to-ci-cd-velocity

#### **Interviewer:**

What is trunk based development's actual relationship to CI CD velocity?

#### **Himanshu:**

Trunk based development keeps changes small and integrated frequently into a shared branch rather than living on long lived feature branches.

That small frequent integration is what lets a pipeline move fast since there is never a massive divergent branch waiting to merge.

#### **Interviewer:**

Why would a long lived feature branch slow down pipeline velocity?

#### **Himanshu:**

- A long lived branch accumulates a large pile of changes before it ever integrates
- That large pile creates painful merge conflicts and integration risk all at once
- Trunk based development spreads that integration cost out continuously instead

#### **Interviewer:**

Does trunk based development require any specific pipeline practices to work well?

#### **Himanshu:**

Yes it requires fast reliable automated tests since every small change needs quick feedback before the next one lands on top of it.

Feature flags also help since incomplete work can merge into trunk safely while staying hidden from real users until it is ready.

#### **Interviewer:**

What would happen if a team adopted trunk based development without investing in fast reliable pipelines first?

#### **Himanshu:**

Frequent integration without fast feedback would mean broken changes landing on trunk and blocking everyone else who depends on it.

The velocity benefit of trunk based development depends entirely on the pipeline being fast and trustworthy enough to catch problems immediately.

#### **Interviewer:**

Have you worked on a team that adopted trunk based development and did it improve velocity?

#### **Himanshu:**

Yes our team moved from long lived feature branches to trunk based development alongside investing heavily in faster pipeline feedback.

Integration pain dropped since changes were small and merged continuously rather than colliding all at once during a huge periodic merge.

Velocity improved because developers stopped losing days to resolving conflicts from branches that had drifted far from trunk.
