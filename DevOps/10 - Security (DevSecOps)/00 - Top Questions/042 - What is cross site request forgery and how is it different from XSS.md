# What is cross site request forgery and how is it different from XSS

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-cross-site-request-forgery-and-how-is-it-different-from-xss

#### **Interviewer:**

What is cross site request forgery and how is it different from XSS?

#### **Himanshu:**

CSRF tricks a logged in user's browser into sending an unwanted request to a site where they are already authenticated.

XSS injects and runs malicious script directly inside the target site while CSRF abuses the user's existing trusted session instead.

#### **Interviewer:**

Why does CSRF specifically rely on the victim already being logged into the target site?

#### **Himanshu:**

- The attack works by riding along on the browser's automatically sent session cookie
- Without an active session there would be nothing for the forged request to exploit
- That dependency is exactly why logging out of unused sessions reduces this specific risk

#### **Interviewer:**

How would you defend against CSRF given that the browser automatically sends session cookies?

#### **Himanshu:**

Requiring a separate unique token with each state changing request that an attacker's forged request cannot guess.

The server then rejects any request missing that expected token even if the session cookie itself looks valid.

#### **Interviewer:**

Would you apply CSRF protection to every request or only certain ones?

#### **Himanshu:**

Primarily to state changing requests since a read only request typically causes no real harm if forged.

Focusing protection there avoids unnecessary overhead on requests that pose little practical risk.

#### **Interviewer:**

Have you found a real endpoint missing CSRF protection and what was the actual impact?

#### **Himanshu:**

Yes an internal admin action endpoint lacked a CSRF token letting a forged request trigger it unexpectedly.

Adding proper token validation closed that gap before it was ever exploited against a real logged in admin.

It reinforced why every state changing endpoint deserves this specific protection by default.
