# How would you write a script to enforce that pull requests include a required label before merging

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-enforce-that-pull-requests-include-a-required-label-before-merging

#### **Interviewer:**

How would you write a script to enforce that pull requests include a required label before merging?

#### **Himanshu:**

Calling the source control platform's API to check the pull request's actual labels as part of a status check.

If the required label is missing the check fails and blocks the merge until someone adds it.

#### **Interviewer:**

Why would you enforce this through an automated status check rather than relying on reviewers to remember manually?

#### **Himanshu:**

- A manual reminder is easy to forget especially during a busy review cycle
- An automated check enforces the rule consistently without depending on human memory
- That consistency matters more as the team and number of pull requests grows

#### **Interviewer:**

What would you do if a pull request needed an exception from this required label rule?

#### **Himanshu:**

Supporting a clearly defined override label or process rather than just disabling the check entirely for that one case.

That explicit override keeps the exception visible and intentional rather than a silent bypass of the actual rule.

#### **Interviewer:**

Would you run this label check only once or continuously as the pull request's labels change over time?

#### **Himanshu:**

Continuously re-checking whenever labels change ensures the status accurately reflects the actual current state of the pull request.

A one time check at open time would miss a label removed later before the actual merge attempt happens.

#### **Interviewer:**

Have you built and used this kind of label enforcement check and did it improve process compliance?

#### **Himanshu:**

Yes a required label check blocked merges lacking a category label needed for our changelog automation.

Before that check people frequently forgot the label which broke the automated changelog generation downstream.

After enforcing it through an automated status check that category of mistake essentially stopped happening entirely.
