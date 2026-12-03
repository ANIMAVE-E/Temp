# How would you manage the Vault password securely in a CI pipeline

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-manage-the-vault-password-securely-in-a-ci-pipeline

#### **Interviewer:**

How would you manage the Vault password securely within a CI pipeline?

#### **Himanshu:**

Storing it as a properly protected secret within the CI system itself rather than anywhere in the actual repository.

The pipeline then references that secret at run time to decrypt Vault content without the password ever appearing in logs or code.

#### **Interviewer:**

What would go wrong if the Vault password was stored directly in the repository alongside the encrypted content it protects?

#### **Himanshu:**

- Anyone with read access to the repository would also have the key to decrypt everything protected by Vault
- This defeats the entire purpose of using Vault encryption in the first place
- Vault's protection is only as strong as how carefully its password is kept separate

#### **Interviewer:**

Does the CI pipeline need to expose that password anywhere visible during its execution?

#### **Himanshu:**

No a properly configured pipeline references the secret through the CI system's own secret management. Never printing it to logs or exposing it in any visible output.

Ansible itself reads it through a password file or environment variable the pipeline sets up transparently without that value ever appearing in plain text anywhere in the actual logs.

#### **Interviewer:**

Would you recommend rotating this Vault password periodically the same way you would rotate other credentials?

#### **Himanshu:**

Yes for the same reasons any long lived credential should be rotated periodically. Reducing the impact if it were ever somehow compromised.

Rotating it does require re encrypting existing Vault content with the new password though. Which is a operational step worth planning for rather than treating rotation as trivial.

#### **Interviewer:**

Have you set up this kind of secure Vault password handling in a real CI pipeline?

#### **Himanshu:**

Yes we stored our Vault password as a properly protected secret in our CI system and configured our playbook runs to reference it through an environment variable at execution time.

Nothing about that password ever appeared in our CI logs or in the repository itself which meant our Vault encrypted secrets stayed protected throughout the entire automated pipeline.

We also established a periodic rotation schedule for that password treating it with the same seriousness as any other sensitive credential our team managed.
