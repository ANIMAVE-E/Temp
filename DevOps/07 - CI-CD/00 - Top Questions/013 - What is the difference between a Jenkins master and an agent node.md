# What is the difference between a Jenkins master and an agent node

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-a-jenkins-master-and-an-agent-node

#### **Interviewer:**

What is the actual difference between a Jenkins master and an agent node?

#### **Himanshu:**

The master coordinates the whole system. Scheduling jobs managing configuration and hosting the web interface.

Agent nodes execute the real work. Running the build and test steps a pipeline defines.

#### **Interviewer:**

Why would running actual build work directly on the master rather than delegating it to agents be discouraged?

#### **Himanshu:**

- It competes for resources with the master's own coordination responsibilities
- A resource heavy build could degrade the entire system's responsiveness for everyone
- Keeping the master lightweight and dedicated to coordination is the recommended practice

#### **Interviewer:**

What would happen to a Jenkins system's overall stability if the master became overloaded running actual build work?

#### **Himanshu:**

Every pipeline depending on that master for scheduling and coordination could suffer. Not just the one build competing for resources.

This is exactly why the architectural separation between master and agents matters beyond just being a theoretical best practice.

#### **Interviewer:**

Would you recommend a small team with light build needs still bother separating master and agent roles?

#### **Himanshu:**

Yes even for light usage keeping that separation avoids painting yourself into a corner as your actual needs grow later.

Establishing the correct architecture early is easier than retrofitting it after builds have already grown heavy enough to strain a combined master and agent setup.

#### **Interviewer:**

Have you seen a real Jenkins system suffer from running builds directly on the master rather than properly delegating to agents?

#### **Himanshu:**

Yes an early small setup ran everything directly on the master which worked fine initially but started causing noticeable slowdowns as our build volume grew.

Migrating to a proper agent based setup with the master purely coordinating resolved that degradation completely and gave us real room to scale build capacity independently going forward.

It reinforced why establishing that proper separation early. Even when it feels like unnecessary complexity for a small initial setup. Pays off as things naturally grow.
