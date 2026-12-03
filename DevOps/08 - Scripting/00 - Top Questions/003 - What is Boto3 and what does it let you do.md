# What is Boto3 and what does it let you do

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-boto3-and-what-does-it-let-you-do

#### **Interviewer:**

What is Boto3 and what does it let you do?

#### **Himanshu:**

Boto3 is the official AWS SDK for Python letting a script call AWS services directly through Python code.

It covers nearly every AWS service so a script can create list update or delete resources programmatically.

#### **Interviewer:**

Why would you use Boto3 instead of just shelling out to the AWS CLI from a script?

#### **Himanshu:**

- Boto3 returns structured Python objects instead of parsing raw CLI text output
- Error handling becomes real Python exceptions rather than parsing exit codes
- It integrates naturally with the rest of a Python automation codebase

#### **Interviewer:**

Would you ever still prefer the AWS CLI over Boto3 for certain tasks?

#### **Himanshu:**

Yes for a quick interactive check the CLI is often faster than writing even a short Python script.

Boto3 earns its place once the task becomes part of a larger repeatable automation rather than a one off manual check.

#### **Interviewer:**

What would you watch out for when using Boto3 in a long running automation script?

#### **Himanshu:**

Rate limiting from AWS APIs needs handling through retries since Boto3 does not fully manage that on its own by default.

Credential expiration also matters for long running scripts using temporary session tokens that could expire mid execution.

#### **Interviewer:**

Have you built a real automation tool around Boto3 and what did it handle?

#### **Himanshu:**

Yes I built a script auditing every S3 bucket in an account for public access misconfigurations using Boto3.

It iterated through every bucket checked policies and flagged anything exposed incorrectly for review.

Boto3's structured responses made that audit logic much cleaner than parsing raw CLI output would have been.
