# How would you write a Python script to automatically tag untagged AWS resources

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-to-automatically-tag-untagged-aws-resources

#### **Interviewer:**

How would you write a Python script to automatically tag untagged AWS resources?

#### **Himanshu:**

Listing resources of a type through Boto3 then checking each one's tags for whatever is required.

Any resource missing that required tag gets a default value applied through the appropriate tagging API call.

#### **Interviewer:**

What default values would you apply when automatically tagging a resource missing information like an owner?

#### **Himanshu:**

- A clear placeholder like unknown owner so it stands out for manual review later
- The account or team that owns the automation itself as a fallback contact
- A timestamp tag showing exactly when the automated tagging happened

#### **Interviewer:**

Why would you want that automated tag to stand out rather than looking like a normal manually applied tag?

#### **Himanshu:**

So someone reviewing resources later knows this tag was auto applied rather than deliberately set by whoever created the resource.

That distinction prevents the automated placeholder from being mistaken for actual accurate ownership information.

#### **Interviewer:**

Would you run this tagging script automatically on a schedule or only manually when needed?

#### **Himanshu:**

Running it on a schedule catches new untagged resources continuously rather than letting them accumulate between manual runs.

A scheduled run paired with a report of what got tagged keeps the team aware of ongoing tagging gaps.

#### **Interviewer:**

Have you built and run this kind of auto tagging script for a real account?

#### **Himanshu:**

Yes our account accumulated untagged resources faster than anyone could track manually across multiple teams.

I built a scheduled script tagging anything missing an owner tag with a placeholder and a creation timestamp.

That surfaced which teams needed reminders about tagging discipline rather than resources silently staying unidentified forever.
