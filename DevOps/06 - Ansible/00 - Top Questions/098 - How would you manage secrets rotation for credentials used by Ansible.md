# How would you manage secrets rotation for credentials used by Ansible

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-manage-secrets-rotation-for-credentials-used-by-ansible

#### **Interviewer:**

How would you manage secrets rotation for credentials that Ansible itself needs to run?

#### **Himanshu:**

Storing those credentials in a proper secrets manager rather than hardcoding them and having Ansible fetch the current value at run time through a lookup plugin.

Rotating the credential in the secrets manager then automatically flows through on the next actual playbook run without any manual update needed.

#### **Interviewer:**

What kinds of credentials does Ansible itself typically need beyond just the secrets a playbook manages for target hosts?

#### **Himanshu:**

- SSH keys or passwords for connecting to managed hosts
- Cloud provider credentials for dynamic inventory and cloud module calls
- The Vault password itself for decrypting any Vault protected content

#### **Interviewer:**

Why does rotating the Vault password specifically require more care than rotating a credential fetched dynamically through a lookup plugin?

#### **Himanshu:**

Because rotating it requires re encrypting all existing Vault content with the new password. Not something that automatically happens on its own.

This is a real operational step worth planning and testing carefully rather than assuming Vault password rotation is as simple as any other dynamically fetched credential.

#### **Interviewer:**

Would you recommend rotating all of these different credential types on the same schedule or does that depend on each one?

#### **Himanshu:**

Depends on each credential's own actual sensitivity and how it is used. Not a one size fits all universal schedule.

SSH keys credentials fetched dynamically and the Vault password itself each carry different real risk profiles and different operational rotation processes.

#### **Interviewer:**

Have you established a real rotation schedule covering these different kinds of Ansible related credentials?

#### **Himanshu:**

Yes we rotated our cloud provider credentials on a quarterly schedule through our secrets manager with Ansible automatically picking up the new values on its next run.

Our Vault password followed a separate less frequent but more deliberately planned rotation process given the extra re encryption step it required.

That differentiated approach reflected the different operational realities of each credential type rather than forcing them all through one identical rotation process.
