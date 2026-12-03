# How does Ansible Vault encrypt sensitive data

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-does-ansible-vault-encrypt-sensitive-data

#### **Interviewer:**

How does Ansible Vault encrypt sensitive data under the hood?

#### **Himanshu:**

Using AES256 symmetric encryption with a password you provide.

That same password is needed both to encrypt content initially and to decrypt it later during a playbook run.

#### **Interviewer:**

What does the actual encrypted content look like once Vault has processed it?

#### **Himanshu:**

- A text block with a Vault specific header identifying it as encrypted content
- Followed by the actual encrypted data represented as hex encoded text
- This format lets Ansible recognize and correctly decrypt it automatically during a run

#### **Interviewer:**

Why does Vault use symmetric encryption with a shared password rather than something like public key encryption?

#### **Himanshu:**

Because symmetric encryption is simpler to manage for this specific use case. One shared password needed by anyone who legitimately needs to encrypt or decrypt that content.

The tradeoff is that password distribution itself becomes the security concern to manage carefully rather than relying on separate public and private keys.

#### **Interviewer:**

What would happen if the Vault password was lost with no other copy anywhere?

#### **Himanshu:**

The encrypted content would become permanently unrecoverable. There is no backdoor or recovery mechanism built into Vault's own design.

This is exactly why securely storing that password somewhere reliable like a password manager is just as important as the encryption itself.

#### **Interviewer:**

Have you had to think carefully about Vault password management for a real team's workflow?

#### **Himanshu:**

Yes we stored our Vault password in our team's shared password manager with access carefully scoped to only those who needed it.

That deliberate approach meant we never risked losing access to our encrypted secrets even as team membership changed over time. Rather than relying on any single person's own personal knowledge of that password.

It was a important piece of process discipline that made the whole Vault based workflow trustworthy at a team level rather than depending on any one individual remembering something correctly.
