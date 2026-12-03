# What is multi factor authentication and why is it critical for privileged accounts

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-multi-factor-authentication-and-why-is-it-critical-for-privileged-accounts

#### **Interviewer:**

What is multi factor authentication and why is it critical for privileged accounts?

#### **Himanshu:**

It requires more than one form of proof to authenticate typically something you know combined with something you have.

It matters most for privileged accounts because a compromised password alone should never be enough to gain elevated access.

#### **Interviewer:**

Why would password alone protection specifically be insufficient for a privileged account?

#### **Himanshu:**

- Passwords get reused phished or leaked far more often than most people assume
- A privileged account compromised through just a password causes disproportionately severe damage
- A second independent factor makes that single point of failure much harder to exploit

#### **Interviewer:**

Would you require the same multi factor authentication for a low privilege account as a highly privileged one?

#### **Himanshu:**

Requiring it broadly makes sense but enforcing it without exception for privileged accounts matters most of all.

Some organizations accept weaker protection for low risk accounts while never compromising on privileged account protection.

#### **Interviewer:**

What second factor would you consider strongest for protecting a truly critical privileged account?

#### **Himanshu:**

A hardware security key tends to resist phishing far better than a code sent through text message.

Choosing the strongest practical factor for the most sensitive accounts reflects how much is really at stake.

#### **Interviewer:**

Have you enforced multi factor authentication for real privileged accounts and did it prevent a real compromise?

#### **Himanshu:**

Yes an attacker obtained a valid privileged password through phishing but multi factor authentication blocked the login attempt.

Without that second factor the compromised password alone would have granted full privileged access immediately.

That near miss reinforced why multi factor authentication for privileged accounts is non negotiable in any real security posture.
