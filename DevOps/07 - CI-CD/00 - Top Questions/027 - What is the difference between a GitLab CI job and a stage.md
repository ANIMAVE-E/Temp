# What is the difference between a GitLab CI job and a stage

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-a-gitlab-ci-job-and-a-stage

#### **Interviewer:**

What is the actual difference between a GitLab CI job and a stage?

#### **Himanshu:**

A stage is a named phase grouping related work together. A job is the actual unit of work executed within that stage.

Multiple jobs can belong to the same stage and run in parallel with each other. Stages themselves run sequentially one after another.

#### **Interviewer:**

What does a job's own definition specify beyond just which stage it belongs to?

#### **Himanshu:**

- The actual script or commands the job should run
- Which specific runner or tags it needs to match
- Rules controlling exactly when that job should execute

#### **Interviewer:**

Why would you want several jobs within the same stage rather than combining them into one single larger job?

#### **Himanshu:**

Because independent pieces of work like separate test suites benefit from running truly in parallel rather than sequentially within one combined job.

Splitting them into separate jobs within the same stage is exactly what unlocks that real parallelism GitLab CI provides by default.

#### **Interviewer:**

Does splitting work into more jobs always improve your overall pipeline speed or is there a tradeoff to consider?

#### **Himanshu:**

Generally yes for independent work but each job does carry some real startup overhead. Tiny jobs might not be worth splitting out separately.

Finding the right granularity that balances real parallelism benefit against that per job overhead is worth thinking through rather than splitting everything as finely as theoretically possible.

#### **Interviewer:**

Have you restructured a real pipeline's jobs within a stage to find that right balance between parallelism and per job overhead?

#### **Himanshu:**

Yes we initially split our test suite into many tiny individual jobs which added more overhead from job startup than it saved through parallelism.

Consolidating those into a smaller number of more substantial jobs while still keeping parallelism where it mattered struck a much better balance for our overall pipeline time.

It was a good lesson that more parallelism is not automatically always better once the per job overhead starts outweighing the actual time saved.
