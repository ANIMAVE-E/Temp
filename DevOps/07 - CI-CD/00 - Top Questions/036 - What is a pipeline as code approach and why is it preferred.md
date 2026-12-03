# What is a pipeline as code approach and why is it preferred

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-pipeline-as-code-approach-and-why-is-it-preferred

#### **Interviewer:**

What is a pipeline as code approach and why is it preferred?

#### **Himanshu:**

Defining your entire pipeline configuration as a file committed alongside your project source rather than configured separately through a UI.

It is preferred because it gets version history code review and travels naturally with the project the exact same way any other code change does.

#### **Interviewer:**

What are the actual practical benefits this approach delivers beyond just following a general best practice?

#### **Himanshu:**

- Every pipeline change gets a reviewable diff before it takes effect
- The pipeline definition stays consistent across every branch that carries it
- Rolling back a bad pipeline change is as simple as reverting the actual commit

#### **Interviewer:**

Why does that last point about rolling back matter more than it might initially seem?

#### **Himanshu:**

Because a bad pipeline change configured through a UI with no version history would require someone to manually remember and undo the exact change.

A committed pipeline file lets you revert to any previous known good state with a simple git revert. The same safety net your application code already benefits from.

#### **Interviewer:**

Does adopting pipeline as code require every team member to become comfortable reading and writing that pipeline configuration?

#### **Himanshu:**

Ideally yes to some degree. Though not every engineer needs to be a expert. Basic literacy in reading the pipeline file helps everyone understand what happens to their code after they push it.

Teams that treat the pipeline as some mysterious black box configured by one specific person tend to lose much of the transparency this approach was meant to provide.

#### **Interviewer:**

Have you seen a real team benefit from this transparency once pipeline as code became understood across the whole team?

#### **Himanshu:**

Yes once our pipeline configuration lived as a readable committed file rather than hidden inside a UI several engineers started proposing useful improvements to it themselves.

That kind of broad ownership would have been much harder if the pipeline had remained something only one specific person understood and could modify.

It reinforced why pipeline as code is not just a technical best practice but a cultural one. Spreading understanding and ownership across the whole team rather than concentrating it in one person.
