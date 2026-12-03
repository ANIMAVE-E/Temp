# What is pipelining in Ansible and how does it reduce SSH overhead

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-pipelining-in-ansible-and-how-does-it-reduce-ssh-overhead

#### **Interviewer:**

What is pipelining in Ansible and how does it reduce SSH overhead?

#### **Himanshu:**

A setting that reduces the number of separate SSH operations needed to execute a module on a remote host.

Without it Ansible opens multiple separate SSH connections per task. With it enabled that drops to fewer connections per task.

#### **Interviewer:**

Why does Ansible need multiple SSH operations per task without pipelining enabled in the first place?

#### **Himanshu:**

- Copying the module code to the remote host requires one connection
- Executing that module requires another separate connection
- Pipelining combines these into fewer round trips by streaming the module directly over one connection

#### **Interviewer:**

What would prevent pipelining from being enabled by default on every setup?

#### **Himanshu:**

Certain sudo configurations on the remote host can interfere with pipelining working correctly. Specifically ones requiring an interactive terminal for privilege escalation.

This is exactly why it is not simply enabled by default everywhere. It requires confirming your specific remote host configuration is compatible with it first.

#### **Interviewer:**

How would you verify pipelining is safe to enable for your specific environment before turning it on?

#### **Himanshu:**

Checking your sudo configuration for requiretty and testing a run with pipelining enabled against a non critical host first before rolling it out more broadly.

That careful verification avoids discovering an incompatibility only after enabling it broadly across your entire production fleet.

#### **Interviewer:**

Have you enabled pipelining for a real environment and what performance improvement did it deliver?

#### **Himanshu:**

Yes after confirming our sudo configuration was compatible we enabled pipelining across our fleet and saw a meaningful reduction in overall run time. Especially for playbooks with many individual tasks.

That reduction in SSH round trips per task added up significantly once multiplied across hundreds of tasks running against hundreds of hosts.

It was a simple configuration change that delivered real measurable performance benefit once we confirmed it was safe for our specific environment.
