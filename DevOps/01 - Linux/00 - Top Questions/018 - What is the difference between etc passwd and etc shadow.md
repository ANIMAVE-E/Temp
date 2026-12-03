# What is the difference between etc passwd and etc shadow

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-etc-passwd-and-etc-shadow

#### **Interviewer:**

So what is different between passwd and shadow?

#### **Himanshu:**

Passwd is readable by everyone.

It has the basic account information. But no real secrets in it anymore.

Shadow holds the actual password hashes and it is only readable by root.

#### **Interviewer:**

Why does that separation matter so much for security?

#### **Himanshu:**

Because regular users cannot even read the hashes to try cracking them offline.

If passwd still held the hashes directly and anyone on the system could copy them out and attempt to crack them at their own pace and without root access.

Splitting it into two files closed off that entire attack path.

#### **Interviewer:**

What else does shadow store and besides the password hash itself?

#### **Himanshu:**

A few other useful fields.

- When the password was last changed
- Minimum and maximum password age
- A warning period before expiry
- An account expiration date

This is where password aging policies live.

Passwd itself has no concept of expiry at all.

#### **Interviewer:**

If you found a user account with an empty password field in shadow and what would that mean?

#### **Himanshu:**

That would be a serious red flag.

An empty password field usually means the account has no password required at all. This is a major security hole if it applies to a real login account.

On some systems it can also mean the account is locked in a specific way. So context matters. But it is always worth investigating immediately rather than assuming it is fine.
