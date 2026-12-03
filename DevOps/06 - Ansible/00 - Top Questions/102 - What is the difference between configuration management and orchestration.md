# What is the difference between configuration management and orchestration

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-configuration-management-and-orchestration

#### **Interviewer:**

What is the actual difference between configuration management and orchestration?

#### **Himanshu:**

Configuration management focuses on ensuring individual hosts are correctly configured. Packages files and services in the desired state.

Orchestration focuses on coordinating actions across multiple systems in a specific sequence. Things like a multi step deployment involving several different services.

#### **Interviewer:**

Can Ansible do both of these things or is it specialized for just one?

#### **Himanshu:**

- Ansible started as a configuration management tool
- Its play and task ordering also makes it capable of real orchestration
- Many teams use it for both purposes within the same overall toolset

#### **Interviewer:**

Why does that distinction between the two concepts matter when designing a real automation strategy?

#### **Himanshu:**

Because understanding which concern a specific piece of automation addresses helps you structure it appropriately.

A configuration management task belongs at the host level. An orchestration step belongs at the level of coordinating multiple systems together.

#### **Interviewer:**

Would you recommend using a completely separate tool for orchestration rather than relying on Ansible for both concerns?

#### **Himanshu:**

Not necessarily. For simple orchestration needs Ansible's own play ordering handles it perfectly well without needing a separate dedicated tool.

For complex workflow orchestration spanning many systems and conditional branches a dedicated workflow orchestration tool might be a better fit.

#### **Interviewer:**

Have you used Ansible for orchestration beyond just basic configuration management for a real deployment?

#### **Himanshu:**

Yes a playbook coordinated draining traffic from a service updating it and then restoring traffic in a specific sequence across multiple related systems.

That coordinated multi step sequence was orchestration. Not just configuration management of any single host in isolation.

Ansible's own play and task ordering handled that coordination cleanly without needing us to reach for a separate dedicated orchestration tool for that specific relatively contained workflow.
