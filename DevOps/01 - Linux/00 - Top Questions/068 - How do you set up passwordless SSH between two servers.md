# How do you set up passwordless SSH between two servers

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-set-up-passwordless-ssh-between-two-servers

#### **Interviewer:**

How would you set up passwordless SSH between two servers?

#### **Himanshu:**

Generate a key pair on the source machine and using ssh-keygen.

Then copy the public key over to the target server's authorized_keys file and usually with ssh-copy-id. This handles that copying step for you.

#### **Interviewer:**

Does it work immediately after that?

#### **Himanshu:**

Yes. After that and SSH from the source to the target just works and without ever asking for a password.

#### **Interviewer:**

What permissions does the authorized_keys file need?

#### **Himanshu:**

Pretty strict permissions.

SSH will flatly reject the key if the file is too open and group or world writable for example.

Usually 600 on the authorized_keys file itself and 700 on the surrounding.ssh directory.

#### **Interviewer:**

What is the most common mistake people make setting this up?

#### **Himanshu:**

Wrong permissions is a big one and exactly what I just mentioned.

Copying the private key instead of the public key by accident is another.

That simply does not work and it is also a real security mistake. Since the private key should never leave the machine it was generated on in the first place.

#### **Interviewer:**

If passwordless SSH suddenly stops working after previously working fine and what would you check first?

#### **Himanshu:**

Permissions on authorized_keys or the.ssh directory are the first thing I would check. Since those can get accidentally changed by another process or a careless chmod.

After that and I would check whether the key itself is still present in authorized_keys at all and in case something overwrote that file during a deployment or a configuration management run.
