# What is Ansible and what problem does it solve

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-ansible-and-what-problem-does-it-solve

#### **Interviewer:**

What is Ansible and what problem does it solve?

#### **Himanshu:**

A configuration management and automation tool that applies consistent configuration across many machines through simple YAML playbooks.

It solves the problem of manually configuring servers one at a time or relying on inconsistent ad hoc scripts that drift apart over time.

#### **Interviewer:**

What does that manual server configuration approach break down on as infrastructure grows?

#### **Himanshu:**

- No consistent record of exactly what configuration was applied to which machine
- Configuration drift between servers that were supposed to be identical
- Repetitive manual work that does not scale past a handful of machines

#### **Interviewer:**

How does Ansible apply configuration to remote machines under the hood?

#### **Himanshu:**

It connects over SSH by default and pushes small Python modules to the remote host to execute the actual configuration task.

No persistent agent needs to be installed beforehand. The control node just needs SSH access and Python available on the target.

#### **Interviewer:**

Why would a team choose Ansible over just writing shell scripts to configure their servers?

#### **Himanshu:**

Because Ansible's playbooks are declarative and idempotent by design. Running the same playbook twice does not cause unintended side effects the way a poorly written shell script might.

It also gives you a consistent structured way to express configuration that a team can read and review. Not a pile of ad hoc scripts scattered across different servers.

#### **Interviewer:**

Have you replaced manual or shell script based configuration with Ansible for a real team and what changed?

#### **Himanshu:**

Yes a team previously configured new servers by manually running a checklist of shell commands that occasionally got skipped or run out of order.

Moving that same checklist into an Ansible playbook meant every new server got configured identically every single time regardless of who ran it.

It also meant the checklist itself lived in version control as reviewable code rather than as a document that could quietly go stale without anyone noticing.
