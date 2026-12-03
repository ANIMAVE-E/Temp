# What is agentless architecture and why does Ansible use it

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-agentless-architecture-and-why-does-ansible-use-it

#### **Interviewer:**

What is agentless architecture and why does Ansible use it?

#### **Himanshu:**

An approach where no persistent software needs to be installed on managed machines ahead of time.

Ansible uses it so it can manage a new server immediately over plain SSH without any prior setup step required on that target machine.

#### **Interviewer:**

What would be required to manage a server with a tool that does use a persistent agent instead?

#### **Himanshu:**

- Installing and configuring that agent software on every single managed machine beforehand
- Keeping that agent software updated across the entire fleet over time
- Managing the agent's own configuration and potential failure modes separately from the actual task at hand

#### **Interviewer:**

Why does removing that agent installation step matter for how quickly a team can start managing a new server?

#### **Himanshu:**

Because as long as SSH access and Python exist on the target Ansible can start managing it immediately without any separate bootstrap step.

That immediacy lowers the barrier to bringing a new or even a temporary machine under configuration management.

#### **Interviewer:**

Does agentless architecture come with any real tradeoff compared to an agent based approach?

#### **Himanshu:**

Yes an agent based tool can often react to changes continuously in the background. Ansible only applies configuration when you run it.

For continuous drift correction an agent based approach has a real advantage. For most configuration management needs though the agentless simplicity is usually worth that tradeoff.

#### **Interviewer:**

Have you appreciated this agentless nature in a real situation where installing an agent would have been inconvenient?

#### **Himanshu:**

Yes we needed to quickly configure a handful of temporary machines for a short lived load testing exercise.

Being able to just point Ansible at their IPs over SSH without installing anything persistent on them first meant we were running configuration within minutes rather than needing a separate agent bootstrap step first.

Once the load test finished those machines were simply torn down without leaving any lingering agent software behind to clean up either.
