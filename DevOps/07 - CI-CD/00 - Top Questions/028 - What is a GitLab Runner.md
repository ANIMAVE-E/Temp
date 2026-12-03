# What is a GitLab Runner

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-gitlab-runner

#### **Interviewer:**

What is a GitLab Runner?

#### **Himanshu:**

The actual agent that executes the jobs defined in a GitLab CI pipeline. The equivalent concept to a Jenkins agent or a GitHub Actions runner.

GitLab offers shared runners hosted by GitLab itself or you can register your own specific runners.

#### **Interviewer:**

What are the actual practical reasons a team would register their own specific runner rather than relying purely on GitLab's shared ones?

#### **Himanshu:**

- Needing specific hardware or software not available on the shared runner pool
- Wanting to reduce queue time during periods of high shared runner demand
- Needing access to internal network resources the shared runners cannot reach

#### **Interviewer:**

Does registering your own specific runner mean you lose access to GitLab's shared runners entirely?

#### **Himanshu:**

No not. You can use both together. Routing specific jobs to your own runner through tags while other generic jobs still use the shared pool.

That flexibility lets you reserve your own dedicated capacity for jobs that need it while still benefiting from the shared pool for everything else.

#### **Interviewer:**

How would you control which specific jobs land on your own registered runner versus the shared pool?

#### **Himanshu:**

Through tags. Your runner registers with specific tags and a job specifies matching tags to require running on that specific runner.

Jobs without any specific tag requirement fall back to the shared pool by default. Giving you fine grained control over exactly where each job runs.

#### **Interviewer:**

Have you registered a real specific runner and used tags to route particular jobs to it?

#### **Himanshu:**

Yes we registered a runner with access to our internal network specifically for jobs needing to reach an internal artifact cache the shared pool could not reach.

Tagging those specific jobs to require that runner while leaving every other generic job on the shared pool gave us exactly the routing control we needed.

It meant we only maintained the operational burden of our own runner for the narrow set of jobs that required it. Not our entire pipeline.
