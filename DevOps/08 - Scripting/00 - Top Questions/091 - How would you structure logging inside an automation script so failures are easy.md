# How would you structure logging inside an automation script so failures are easy to diagnose later

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-structure-logging-inside-an-automation-script-so-failures-are-easy-to-diagnose-later

#### **Interviewer:**

How would you structure logging inside an automation script so failures are easy to diagnose later?

#### **Himanshu:**

Logging each significant step with enough context like what resource or value the script was operating on.

Using consistent log levels so a reviewer can quickly separate normal informational output from actual real errors.

#### **Interviewer:**

Why would you want that level of specific context in every log line rather than a generic message?

#### **Himanshu:**

- A generic message like operation failed gives almost no actual actionable information
- Specific context lets someone reproduce or understand the actual failure without needing to rerun anything
- That detail turns a vague log into something useful during a real investigation

#### **Interviewer:**

Would you log every single action a script takes or only the significant ones?

#### **Himanshu:**

Only significant actions at normal verbosity with an option to enable more detailed logging when needed.

Logging everything by default would create excessive noise making the actual important entries harder to find.

#### **Interviewer:**

What would you include when logging an error specifically to make it useful for diagnosis?

#### **Himanshu:**

The actual exception message what the script was attempting and any relevant identifiers for the affected resource.

That combination usually gives enough context to understand what went wrong without needing to reproduce the failure.

#### **Interviewer:**

Have you relied on well structured logging to diagnose a real script failure after the fact?

#### **Himanshu:**

Yes a scheduled script failed overnight and the structured logs immediately showed exactly which resource it was processing.

That specific context let me diagnose and fix the actual root cause without needing to reproduce the failure manually.

A vaguer log would have left me guessing rather than pointing directly at the actual problem.
