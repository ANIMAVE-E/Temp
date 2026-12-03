# How would you structure error messages in a script so they are actionable for whoever reads them

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-structure-error-messages-in-a-script-so-they-are-actionable-for-whoever-reads-them

#### **Interviewer:**

How would you structure error messages in a script so they are actionable for whoever reads them?

#### **Himanshu:**

Including what failed why it likely failed and a suggested next step whenever that is knowable.

A vague message like operation failed forces the reader to dig for context the script already had available.

#### **Interviewer:**

Why would that suggested next step matter so much for an error message?

#### **Himanshu:**

- A clear next step turns confusion into immediate actionable direction
- Without that guidance the reader has to figure out the fix entirely on their own
- That guidance is especially valuable for someone unfamiliar with the script's actual internals

#### **Interviewer:**

Would you include the same level of detail in every single error message regardless of severity?

#### **Himanshu:**

Scaling detail with severity makes sense. A critical failure deserves more actual context than a minor recoverable warning.

Over explaining every minor message risks burying the truly critical ones in unnecessary noise.

#### **Interviewer:**

What would you avoid including in an error message even though it might seem helpful at first glance?

#### **Himanshu:**

Sensitive data like credentials or secrets should never appear in an error message regardless of how helpful it seems.

That restriction matters even more when error messages might end up in a shared or persisted log somewhere.

#### **Interviewer:**

Have you improved a real script's error messages and did it reduce time spent debugging?

#### **Himanshu:**

Yes a script's error messages used to be vague generic strings giving almost no actual useful context.

Rewriting them to include specific context and suggested next steps measurably reduced debugging time for the whole team.

That investment in clearer errors paid off every single time the script failed for anyone afterward.
