# What is a GitLab CI stage

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-gitlab-ci-stage

#### **Interviewer:**

What is a GitLab CI stage?

#### **Himanshu:**

A named phase in a pipeline that groups related jobs together. Stages run sequentially. Jobs within the same stage run in parallel by default.

This mirrors the same stage and job relationship discussed for GitHub Actions. Just using GitLab's own specific terminology.

#### **Interviewer:**

What would a typical sequence of stages look like for a real pipeline?

#### **Himanshu:**

- A build stage compiling or packaging the application
- A test stage running automated tests against that build
- A deploy stage delivering the tested build to a target environment

#### **Interviewer:**

Why does GitLab CI require every stage to complete successfully before the next one starts?

#### **Himanshu:**

Because each stage typically depends on the previous one's successful completion. Deploying something that failed testing would obviously be a real mistake.

That sequential dependency between stages is exactly what makes a pipeline a trustworthy gate rather than just a loose collection of independent unordered jobs.

#### **Interviewer:**

What would happen if a job within one stage failed while other jobs in that same stage were still running?

#### **Himanshu:**

By default the pipeline would mark that stage as failed and stop progressing to the next stage. Even if other jobs within that same stage were still in progress or had already succeeded.

Some configuration options let you tune this behavior. Like allowing a stage to continue despite one specific job's failure if that job is marked as allowed to fail.

#### **Interviewer:**

Have you configured a real job to be allowed to fail without blocking the overall pipeline's progress?

#### **Himanshu:**

Yes a optional code quality check job was configured to allow failure without blocking the pipeline. Since it was informational rather than a hard requirement.

That configuration let us surface useful information about code quality trends without letting a non critical check block deployments the way a real test failure should.

It was a good example of distinguishing between checks that must pass versus ones that are simply useful signal worth surfacing without blocking anything.
