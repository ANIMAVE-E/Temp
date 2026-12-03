# What is the difference between a shared and a specific GitLab Runner

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-a-shared-and-a-specific-gitlab-runner

#### **Interviewer:**

What is the actual difference between a shared and a specific GitLab Runner?

#### **Himanshu:**

A shared runner is available to any project on that GitLab instance. A specific runner is registered against and only usable by a particular project or group.

That scoping difference matters for both access control and for guaranteeing dedicated capacity to the projects that need it.

#### **Interviewer:**

Why would a team want a specific runner rather than just using the shared pool for everything?

#### **Himanshu:**

- Guaranteed dedicated capacity not shared with other unrelated projects
- Access to specific hardware or network resources only that project needs
- Tighter control over exactly what code can execute on that specific runner

#### **Interviewer:**

Does using a specific runner mean you lose the convenience of the shared pool entirely for that project?

#### **Himanshu:**

No not. A project can use both together. Routing specific jobs to its own dedicated runner while everything else still uses the shared pool.

That combination lets a team reserve dedicated resources only where justified rather than needing to maintain a fully dedicated runner for every single job.

#### **Interviewer:**

Would you recommend every project eventually move toward its own specific runner as it grows or is the shared pool sufficient long term for many teams?

#### **Himanshu:**

Depends on actual need. Many teams stay perfectly well served by the shared pool indefinitely. Specific runners earn their operational overhead only for real specific requirements.

Defaulting to the shared pool and only introducing a specific runner once a concrete need emerges avoids unnecessary operational burden.

#### **Interviewer:**

Have you moved a real project from the shared pool to its own specific runner and what need justified that move?

#### **Himanshu:**

Yes a project needing access to an internal database for integration testing could not use the shared pool since those runners had no route to our internal network at all.

Registering a specific runner with that internal network access resolved the problem while every other generic job for that project stayed on the shared pool.

That deliberate targeted move based on a concrete networking need was exactly the right call rather than moving the entire project to a dedicated runner unnecessarily.
