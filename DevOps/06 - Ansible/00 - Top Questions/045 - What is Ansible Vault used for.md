# What is Ansible Vault used for

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-ansible-vault-used-for

#### **Interviewer:**

What is Ansible Vault used for?

#### **Himanshu:**

Encrypting sensitive data like passwords and API keys so they can live safely in version control alongside the rest of your playbook.

Without it any secret needed by a playbook would either need to live outside version control entirely or sit there in plain readable text.

#### **Interviewer:**

Why does keeping secrets in version control at all matter compared to managing them completely separately?

#### **Himanshu:**

- It keeps secrets versioned alongside the exact configuration that uses them
- It avoids a separate out of band process for managing where secrets live
- Vault makes that co location safe rather than a security risk

#### **Interviewer:**

What happens when Ansible encounters a Vault encrypted file or variable during a playbook run?

#### **Himanshu:**

It prompts for or reads the Vault password and decrypts that content in memory just long enough to use it.

The decrypted value never gets written back to disk in plain form. It only exists transiently during that specific run's execution.

#### **Interviewer:**

Is Vault a good fit for every kind of secret or are there limitations to be aware of?

#### **Himanshu:**

It works well for playbook level secrets but is not a full replacement for a dedicated secrets manager handling rotation and fine grained access control.

For sophisticated secret management needs pairing Vault with an actual secrets manager often makes more sense than relying on Vault alone for everything.

#### **Interviewer:**

Have you adopted Ansible Vault for a real project and what problem did it solve?

#### **Himanshu:**

Yes we needed to store database credentials our playbooks depended on and previously kept them in a separate file excluded from version control entirely.

Encrypting them with Vault let us commit them safely alongside the rest of our playbook code. Giving us proper version history for those credentials just like everything else.

It simplified our workflow since there was no longer a separate manual step to distribute that excluded secrets file to every engineer who needed to run the playbook.
