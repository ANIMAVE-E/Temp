# What is the difference between a Project owner and a Project editor role

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-a-project-owner-and-a-project-editor-role

#### **Interviewer:**

What is the difference between a Project owner and a Project editor role?

#### **Himanshu:**

A Project Owner has full control including the ability to manage IAM permissions and delete the project itself.

A Project Editor can modify most resources but cannot manage IAM permissions or delete the project.

#### **Interviewer:**

Why does that distinction between managing IAM and simply editing resources matter for keeping access appropriately scoped?

#### **Himanshu:**

- Editor access lets someone do their day to day resource work without also being able to grant others broader access
- Owner access should stay limited to those who truly need control over who else can access the project
- That separation keeps IAM management concentrated among a smaller trusted group rather than spread widely

#### **Interviewer:**

What risk would granting Owner access broadly instead of Editor access create for a team that only needs day to day resource work?

#### **Himanshu:**

Every person with Owner access could independently grant others access or even delete the project entirely without any additional check.

Scoping most team members to Editor access limits that risk while still letting them do their actual day to day work.

#### **Interviewer:**

Would you grant Owner access to every engineer on a team or reserve it for a smaller trusted group?

#### **Himanshu:**

Reserve Owner access for a small trusted group responsible for IAM and project lifecycle decisions rather than granting it broadly.

Most engineers only need Editor access to do their actual work without also carrying that broader administrative responsibility.

#### **Interviewer:**

Have you tightened a project's access from broad Owner grants down to more appropriately scoped Editor roles on a real project?

#### **Himanshu:**

Yes a project had granted Owner access broadly to every team member early on without much consideration for the distinction.

Reviewing actual usage and scoping most members down to Editor while keeping Owner limited to a small group closed a real access gap.

That change reflected matching each person's actual role rather than defaulting everyone to the most permissive option available.
