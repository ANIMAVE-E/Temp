# What is the difference between encrypting a whole file and a single variable with Vault

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-encrypting-a-whole-file-and-a-single-variable-with-vault

#### **Interviewer:**

What is the actual difference between encrypting a whole file and encrypting a single variable with Vault?

#### **Himanshu:**

Encrypting a whole file makes every single line of that file unreadable until decrypted.

Encrypting a single variable only encrypts that specific value inline. The rest of the surrounding file stays readable plain YAML.

#### **Interviewer:**

Why would you prefer encrypting just a single variable rather than an entire file?

#### **Himanshu:**

- It lets you keep most of a file's content readable and reviewable in plain text
- Only the sensitive specific values get hidden away
- Reviewing a pull request stays meaningful since most of the file is still visible

#### **Interviewer:**

What would be lost if you encrypted an entire file that only had one or two sensitive values in it?

#### **Himanshu:**

Every non sensitive value in that file would also become unreadable in a diff. Making a pull request review harder for anyone without the Vault password.

Encrypting just the specific sensitive values keeps the vast majority of a review meaningful without needing to decrypt anything at all.

#### **Interviewer:**

Is there ever a good reason to encrypt a whole file despite that reviewability tradeoff?

#### **Himanshu:**

Yes when most or all of a file's content is sensitive. Encrypting the whole thing is simpler than trying to encrypt many individual values one by one.

It depends on the actual ratio of sensitive to non sensitive content within that specific file.

#### **Interviewer:**

Have you made this choice deliberately for a real file based on its actual content mix?

#### **Himanshu:**

Yes a variables file mostly holding non sensitive configuration with just two sensitive database credentials was a clear case for encrypting just those two specific values.

A separate file dedicated entirely to secrets management credentials made more sense to encrypt as a whole file since nearly everything in it was sensitive anyway.

Making that call based on each specific file's actual content mix rather than applying one blanket policy everywhere kept our reviews as meaningful as possible while still protecting everything that needed protection.
