# What would you do if a secret was accidentally pushed to a public repository

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-would-you-do-if-a-secret-was-accidentally-pushed-to-a-public-repository

#### **Interviewer:**

What would you do if a secret was accidentally pushed to a public repository?

#### **Himanshu:**

Rotating the secret immediately since a public repository means it could already be scraped by an automated bot.

Only after rotation would removing it from the repository and its history become the next real priority.

#### **Interviewer:**

Why does rotation need to happen before worrying about cleaning up the repository itself?

#### **Himanshu:**

- Automated bots scan public repositories constantly looking for exactly this kind of exposed credential
- The exposure window could already be measured in seconds rather than hours
- Cleaning history first while the secret is still valid leaves the real danger completely unaddressed

#### **Interviewer:**

Would deleting the commit from the repository alone be enough after rotating the secret?

#### **Himanshu:**

No the value likely already exists in forks caches or scraped copies outside your control entirely.

Treating the original secret as permanently burned matters more than trying to fully scrub every trace.

#### **Interviewer:**

What would you check afterward to see if the exposed secret had been misused in any way?

#### **Himanshu:**

Reviewing access logs for that credential around the exposure window looking for any unexpected activity.

That review helps determine whether this was a near miss or an actual incident requiring a broader response.

#### **Interviewer:**

Have you dealt with a real secret pushed to a public repository and how did the response play out?

#### **Himanshu:**

Yes a credential was pushed publicly for a short window before anyone noticed the mistake.

We rotated it within minutes of discovery and reviewed access logs finding no evidence of actual misuse.

That close call reinforced why automated scanning on push matters far more than relying on someone noticing manually.
