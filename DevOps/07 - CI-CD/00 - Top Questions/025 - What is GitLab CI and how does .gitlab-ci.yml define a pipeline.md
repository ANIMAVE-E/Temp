# What is GitLab CI and how does .gitlab-ci.yml define a pipeline

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-gitlab-ci-and-how-does-gitlab-ci-yml-define-a-pipeline

#### **Interviewer:**

What is GitLab CI and how does the gitlab-ci.yml file define a pipeline?

#### **Himanshu:**

GitLab's own built in continuous integration and delivery system. Deeply integrated with GitLab's version control platform itself.

The gitlab-ci.yml file sitting at your repository's root defines the entire pipeline. Its stages jobs and the specific rules controlling when each job runs.

#### **Interviewer:**

Why does GitLab CI being built directly into the same platform as version control matter compared to a separate standalone CI tool?

#### **Himanshu:**

- No separate integration setup is needed between version control and the CI system
- Pipeline status and results show up natively within the same interface as code review
- This tight integration reduces friction compared to configuring a separate external tool

#### **Interviewer:**

What are the actual basic building blocks you would define within a gitlab-ci.yml file?

#### **Himanshu:**

Stages defining the overall phases and jobs assigned to those stages defining the actual work each one performs.

Each job also specifies which specific runner it needs and any rules controlling exactly when it should execute.

#### **Interviewer:**

Does GitLab CI require you to explicitly list your pipeline's stages or does it infer them automatically from the jobs you define?

#### **Himanshu:**

You explicitly define the stages list yourself. Jobs then reference which specific stage they belong to.

That explicit ordering is exactly what determines the sequence stages run in. Jobs within the same stage run in parallel with each other by default.

#### **Interviewer:**

Have you written a real gitlab-ci.yml file from scratch and what structure did you settle on?

#### **Himanshu:**

Yes we structured ours with build test and deploy stages. Each stage containing several jobs that ran in parallel within that same stage.

That structure meant our overall pipeline stayed fast since independent jobs within each stage never had to wait unnecessarily on each other.

Getting the stage ordering and job dependencies exactly right took some initial iteration but once correct it became a reliable template we reused across several other projects.
