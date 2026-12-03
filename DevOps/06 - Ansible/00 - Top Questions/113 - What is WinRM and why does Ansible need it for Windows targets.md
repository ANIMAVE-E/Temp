# What is WinRM and why does Ansible need it for Windows targets

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-winrm-and-why-does-ansible-need-it-for-windows-targets

#### **Interviewer:**

What is WinRM and why does Ansible need it for Windows targets?

#### **Himanshu:**

Windows Remote Management. A Microsoft protocol for remotely managing and executing commands on Windows machines.

Ansible needs it because Windows does not support SSH natively the same way Linux does. WinRM is the equivalent native remote management channel for that platform.

#### **Interviewer:**

What needs to be configured on a Windows host before Ansible can successfully connect to it through WinRM?

#### **Himanshu:**

- WinRM itself must be enabled and properly configured on the target host
- Appropriate authentication like basic or Kerberos configured for the connection
- Firewall rules allowing that WinRM traffic through to reach the host

#### **Interviewer:**

Why would setting up WinRM feel like more upfront work compared to SSH which is often already enabled by default?

#### **Himanshu:**

Because SSH is already present and commonly enabled by default on most Linux distributions. WinRM often requires deliberate explicit configuration before it is usable at all.

This upfront setup difference is one of the practical reasons managing Windows hosts through Ansible can feel like more initial effort compared to Linux.

#### **Interviewer:**

Does Ansible support different authentication methods over WinRM the same way it supports different methods over SSH?

#### **Himanshu:**

Yes several options including basic authentication NTLM and Kerberos depending on your specific environment's own authentication infrastructure.

Choosing the right one depends on whether your Windows hosts are part of an Active Directory domain or standalone.

#### **Interviewer:**

Have you had to set up WinRM from scratch for a real fleet of Windows hosts and what was involved?

#### **Himanshu:**

Yes for a set of Windows servers we needed to explicitly enable and configure WinRM including setting up proper certificate based authentication rather than relying on less secure basic authentication.

Getting that initial setup correct took more upfront effort than our equivalent Linux SSH setup ever required.

Once properly configured though Ansible managed those Windows hosts reliably through their Windows specific modules just as smoothly as our Linux fleet through SSH.
