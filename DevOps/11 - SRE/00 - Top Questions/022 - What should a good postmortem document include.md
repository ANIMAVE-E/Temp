# What should a good postmortem document include

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-should-a-good-postmortem-document-include

#### **Interviewer:**

What should a good postmortem document include?

#### **Himanshu:**

A timeline of events the root cause analysis the user impact and a list of concrete corrective actions.

It should also capture what went well during the response not just what went wrong.

#### **Interviewer:**

Why is capturing a detailed timeline so important compared to just summarizing the final root cause?

#### **Himanshu:**

- A timeline reveals exactly where detection or response was slow beyond just the technical cause
- It gives future readers context that a short summary alone would strip away
- Timelines often expose process gaps that a root cause section would never surface on its own

#### **Interviewer:**

Why include what went well during the incident rather than focusing purely on the failures?

#### **Himanshu:**

It reinforces good behavior worth repeating and keeps the document from feeling purely punitive to read.

Balance also gives a more accurate picture since most incidents include some parts handled well and some poorly.

#### **Interviewer:**

Who should own writing the postmortem document and who should review it before publishing?

#### **Himanshu:**

The incident commander or lead responder typically drafts it with input from everyone directly involved.

A peer review before publishing catches gaps and keeps the tone constructive rather than accusatory.

#### **Interviewer:**

Have you seen a postmortem document that was missing a key section and caused a problem later?

#### **Himanshu:**

Yes a postmortem skipped the corrective action list entirely and the same root cause repeated four months later.

After that we made the corrective action section mandatory with an owner and a due date for every single item.

That single template change stopped the same failures from quietly resurfacing over and over again.
