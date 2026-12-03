# What is the difference between using environment variables and a credentials file for Boto3 auth

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-using-environment-variables-and-a-credentials-file-for-boto3-auth

#### **Interviewer:**

What is the actual difference between using environment variables and a credentials file for Boto3 authentication?

#### **Himanshu:**

Environment variables set credentials for the current process only and disappear once that process ends.

A credentials file persists on disk and can define multiple named profiles a script chooses between.

#### **Interviewer:**

When would you prefer environment variables over a credentials file?

#### **Himanshu:**

- A short lived CI job where the environment is set up fresh each run
- A container that receives credentials injected at runtime rather than baked into an image
- Situations where a persistent file on disk is undesirable

#### **Interviewer:**

When would a credentials file make more sense instead?

#### **Himanshu:**

A local development machine juggling multiple AWS accounts through named profiles switched between as needed.

The file persists across sessions so a developer does not have to re-export variables every single time.

#### **Interviewer:**

Would you ever commit a credentials file into a script's repository for convenience?

#### **Himanshu:**

No never. That file contains real secrets and committing it would expose credentials to anyone with repository access.

Credentials files belong outside version control entirely regardless of how convenient it might seem in the moment.

#### **Interviewer:**

Have you run into a real problem from mixing up environment variables and a credentials file on the same machine?

#### **Himanshu:**

Yes I once had stale environment variables overriding a correctly configured credentials file without realizing it.

Boto3 prioritizes environment variables over the file which caused a script to silently use the wrong account for a while.

Clearing those stale environment variables fixed it and taught me to check which credential source was active first.
