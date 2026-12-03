# How would you write a script to diff two versions of a configuration and highlight changes

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-diff-two-versions-of-a-configuration-and-highlight-changes

#### **Interviewer:**

How would you write a script to diff two versions of a configuration and highlight the actual changes?

#### **Himanshu:**

Parsing both configuration versions into structured data then comparing them field by field rather than as raw text.

Reporting which fields were added removed or changed rather than just showing a raw line based text diff.

#### **Interviewer:**

Why would you prefer a structured field level diff over a simple raw text diff?

#### **Himanshu:**

- A text diff could show noisy differences from reordered fields that carry no actual meaning
- A structured diff highlights actual meaningful changes rather than cosmetic formatting differences
- It makes the actual important changes much easier to review at a glance

#### **Interviewer:**

What would you do if a field's value changed type between the two configuration versions?

#### **Himanshu:**

Flagging that explicitly as a distinct kind of change since a type change often signals something significant.

That explicit flag draws extra attention compared to a simple value change within the same expected type.

#### **Interviewer:**

Would you run this diff script automatically as part of a review process before a configuration change gets applied?

#### **Himanshu:**

Yes running it automatically in a pull request or review step surfaces the actual changes clearly before anyone approves them.

That automated diff removes the need for a reviewer to manually compare two configuration files by eye.

#### **Interviewer:**

Have you built this kind of configuration diff script and did it help a real review process?

#### **Himanshu:**

Yes I built a script producing a clear field level diff for configuration changes submitted through pull requests.

It made reviews faster since reviewers could see exactly what changed rather than scanning a raw text diff manually.

That clarity once caught an accidental unrelated field change that would have been easy to miss in a raw text diff.
