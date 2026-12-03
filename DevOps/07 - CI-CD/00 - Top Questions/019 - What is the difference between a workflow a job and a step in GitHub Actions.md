# What is the difference between a workflow a job and a step in GitHub Actions

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-a-workflow-a-job-and-a-step-in-github-actions

#### **Interviewer:**

What is the actual difference between a workflow a job and a step in GitHub Actions?

#### **Himanshu:**

A workflow is the top level automated process. A job is a set of steps that run together on the same runner. A step is a single individual action within a job.

This is a nested hierarchy. Workflows contain jobs. Jobs contain steps. Each level serving a distinct organizational purpose.

#### **Interviewer:**

Why does GitHub Actions need three distinct levels of this hierarchy rather than a simpler flat structure?

#### **Himanshu:**

- Jobs can run truly in parallel on separate runners while steps within one job run sequentially
- This lets you express parallelism at the job level while keeping ordered logic within each job
- A flat structure could not cleanly express both of these different execution patterns together

#### **Interviewer:**

Can different jobs within the exact same workflow run on different operating systems or environments?

#### **Himanshu:**

Yes each job independently specifies its own runner. Different jobs within one workflow can target completely different operating systems.

This is exactly what makes a build matrix testing across multiple platforms practical within a single coherent workflow definition.

#### **Interviewer:**

Do steps within a job share any state with each other as they execute in sequence?

#### **Himanshu:**

Yes. Steps within the same job share the same runner's filesystem so files created by one step are visible to later steps in that same job.

Jobs themselves though run on separate runners and do not automatically share that same filesystem state unless you explicitly pass data between them.

#### **Interviewer:**

Have you structured a real workflow leveraging this three level hierarchy for parallelism across jobs?

#### **Himanshu:**

Yes we split our test suite into separate jobs for unit tests and integration tests running truly in parallel on separate runners rather than sequentially within one single job.

Each job's own internal steps ran sequentially as needed while the two jobs themselves overlapped in time. Meaningfully reducing our overall workflow completion time.

That structure took advantage of exactly the kind of parallelism this three level hierarchy was designed to support.
