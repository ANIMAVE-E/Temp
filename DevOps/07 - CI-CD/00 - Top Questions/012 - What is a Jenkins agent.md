# What is a Jenkins agent

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-jenkins-agent

#### **Interviewer:**

What is a Jenkins agent?

#### **Himanshu:**

A machine or container that executes the work defined in a Jenkins pipeline.

The Jenkins controller coordinates and schedules work while agents do the actual heavy lifting of running builds and tests.

#### **Interviewer:**

Why does Jenkins separate the controller from the agents doing the work rather than running everything on one single machine?

#### **Himanshu:**

- It lets you scale build capacity by adding more agents without touching the controller itself
- Different agents can have different tooling or operating systems for different kinds of builds
- It keeps the controller focused purely on coordination rather than also bearing the load of every build

#### **Interviewer:**

Can different agents be configured with different capabilities for different kinds of pipelines?

#### **Himanshu:**

Yes a common pattern. One agent pool with Docker installed for container builds. Another with specific language runtimes for a different kind of project.

Jenkins can then automatically route a specific pipeline to an agent matching its required capabilities through labels.

#### **Interviewer:**

What would happen if a pipeline required a capability that no available agent had?

#### **Himanshu:**

The build would fail to start or stay queued waiting for a matching agent. Depending on your specific Jenkins configuration.

This is exactly why correctly labeling agents to accurately reflect their capabilities matters. A mismatch here causes real confusing failures or stuck builds.

#### **Interviewer:**

Have you managed a real Jenkins agent pool with different capabilities for different pipeline needs?

#### **Himanshu:**

Yes we maintained separate agent pools. One with Docker for container builds and another with specific language toolchains for our legacy application builds.

Labeling each pipeline to require the correct agent capability meant builds always landed on appropriate infrastructure without any manual routing needed.

It also let us scale each pool independently based on actual demand rather than needing every single agent to carry every possible tool our various projects might need.
