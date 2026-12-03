# What is the difference between rotating a leaked secret and just deleting the commit

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-rotating-a-leaked-secret-and-just-deleting-the-commit

#### **Interviewer:**

What is the difference between rotating a leaked secret and just deleting the commit?

#### **Himanshu:**

Rotating invalidates the actual secret value making it useless to anyone who copied it.

Deleting the commit only removes it from the repository's current view without touching the secret's real validity.

#### **Interviewer:**

Why would deleting the commit alone leave real risk unaddressed?

#### **Himanshu:**

- The secret itself is unchanged and still works wherever it grants access
- Anyone who already copied the value before deletion still has a fully working credential
- Deletion only hides the value going forward and does nothing about what already happened

#### **Interviewer:**

Would you ever skip rotation and rely only on deleting the commit as a fix?

#### **Himanshu:**

No that would leave a real working credential valid indefinitely just because it is no longer visible in the repository.

Rotation is the actual fix while commit deletion is purely cosmetic cleanup on top of it.

#### **Interviewer:**

What order would you perform these two actions in during a real response?

#### **Himanshu:**

Rotating first immediately then cleaning up the repository afterward once the real danger has already been neutralized.

Reversing that order leaves the working secret exposed for longer than necessary while cleanup happens first.

#### **Interviewer:**

Have you seen a team mistakenly treat commit deletion as sufficient without rotating the actual secret?

#### **Himanshu:**

Yes a team once deleted a commit containing a leaked key and considered the incident closed without rotating it.

That key remained fully valid the entire time leaving real exposure nobody had properly addressed.

Catching that gap during a later review led to properly rotating it and updating our incident response checklist.
