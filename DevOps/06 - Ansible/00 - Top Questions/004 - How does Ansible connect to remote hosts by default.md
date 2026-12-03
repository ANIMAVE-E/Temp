# How does Ansible connect to remote hosts by default

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-does-ansible-connect-to-remote-hosts-by-default

#### **Interviewer:**

How does Ansible connect to remote hosts by default?

#### **Himanshu:**

Over SSH using whatever credentials or key based authentication you have configured.

It then transfers small Python modules to the remote host and executes them there to perform the actual configuration task.

#### **Interviewer:**

What needs to already exist on the remote host for this connection method to work at all?

#### **Himanshu:**

- An SSH server accepting connections
- Python installed so the transferred modules can execute
- Valid credentials or SSH keys the control node can authenticate with

#### **Interviewer:**

Does Ansible support connecting to hosts through anything other than SSH?

#### **Himanshu:**

Yes through different connection plugins. WinRM for Windows hosts and a local connection plugin for running tasks directly on the control node itself.

The connection method is pluggable which is what lets Ansible manage such a wide variety of target types beyond just plain Linux over SSH.

#### **Interviewer:**

Why does Ansible transfer and run Python modules rather than just executing raw commands directly over SSH?

#### **Himanshu:**

Because those modules provide structured idempotent behavior. Checking current state before making any change rather than blindly executing a command every single time.

A raw command has no inherent awareness of whether something already matches the desired state. A proper module does check that before deciding whether any change is even needed.

#### **Interviewer:**

Have you had to troubleshoot a connection issue related to this default SSH based mechanism?

#### **Himanshu:**

Yes a batch of new servers failed every single Ansible task with a connection error that turned out to be missing SSH key distribution during their initial provisioning.

Tracing it back to the actual connection layer rather than assuming it was a problem with our playbook logic itself saved real debugging time once we understood where to look first.

Fixing the key distribution process for newly provisioned servers resolved it and became a checklist item for every future server provisioning step after that.
