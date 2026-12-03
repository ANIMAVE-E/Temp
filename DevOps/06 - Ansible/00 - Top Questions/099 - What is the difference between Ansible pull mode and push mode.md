# What is the difference between Ansible pull mode and push mode

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-ansible-pull-mode-and-push-mode

#### **Interviewer:**

What is the actual difference between Ansible pull mode and push mode?

#### **Himanshu:**

Push mode is the standard model. A control node actively connects out to managed hosts and pushes configuration to them.

Pull mode reverses that. Each managed host actively fetches and applies its own configuration from a shared repository rather than waiting to be pushed to.

#### **Interviewer:**

What does a host running in pull mode do to fetch and apply its own configuration?

#### **Himanshu:**

- It runs ansible-pull typically on a scheduled interval like a cron job
- That command clones or updates a git repository containing the playbook
- It then applies that playbook against itself locally rather than through remote SSH from elsewhere

#### **Interviewer:**

Why would push mode remain the standard default model rather than pull mode being more commonly used?

#### **Himanshu:**

Because push mode gives you centralized control over exactly when and against which hosts a change gets applied.

Pull mode decentralizes that control. Each host decides for itself when to check in and apply updates rather than a central operator deciding.

#### **Interviewer:**

Does pull mode scale differently than push mode for a very large fleet of hosts?

#### **Himanshu:**

Yes differently. Push mode's performance depends on the control node's own capacity to reach out to every host. Pull mode distributes that work since each host independently pulls on its own.

For a enormous fleet pull mode can avoid the control node becoming a real bottleneck. Though it trades away some of that centralized coordination push mode naturally provides.

#### **Interviewer:**

Have you used pull mode for a real use case and what specifically motivated that choice over the standard push model?

#### **Himanshu:**

Yes for a large fleet of ephemeral worker nodes we used pull mode so each new node could configure itself immediately on boot without needing our control node to actively reach out to it.

That self service bootstrapping approach fit our specific autoscaling pattern much better than trying to have a central control node keep pace with nodes constantly launching and terminating on their own.

For our more stable long lived infrastructure though we stuck with the standard push model since the centralized control it provided was more valuable there.
