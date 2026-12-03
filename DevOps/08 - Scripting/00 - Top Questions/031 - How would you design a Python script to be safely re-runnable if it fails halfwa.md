# How would you design a Python script to be safely re-runnable if it fails halfway

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-design-a-python-script-to-be-safely-re-runnable-if-it-fails-halfway

#### **Interviewer:**

How would you design a Python script to be safely re-runnable if it fails halfway through?

#### **Himanshu:**

Making each step check current state before acting rather than blindly assuming nothing has been done yet.

That state check means rerunning the script after a partial failure skips already completed work rather than repeating it.

#### **Interviewer:**

Why would you want the script to skip already completed work rather than simply starting over from the beginning?

#### **Himanshu:**

- Starting over wastes time repeating work that already succeeded
- Repeating a already completed destructive action could cause harm
- Skipping completed steps makes recovery from a partial failure fast and safe

#### **Interviewer:**

How would the script know which steps had already completed before the failure occurred?

#### **Himanshu:**

Checking actual state like whether a resource already exists rather than relying on some separate internal progress tracker.

Checking real state directly is more reliable than a tracker that could itself become stale or inconsistent after a crash.

#### **Interviewer:**

Would you still keep some form of progress log even while relying primarily on checking real state?

#### **Himanshu:**

Yes a log still helps with visibility into exactly what happened even if the actual safety comes from checking real state.

That log becomes useful context for debugging without ever being the sole source of truth about what completed.

#### **Interviewer:**

Have you designed a real script this way and did it save you during an actual failure?

#### **Himanshu:**

Yes a multi step provisioning script failed partway through due to a transient API error on one of its later steps.

Because every step checked state first rerunning the script skipped the already completed steps and finished cleanly.

Without that design rerunning it blindly could have tried to recreate resources that already existed successfully.
