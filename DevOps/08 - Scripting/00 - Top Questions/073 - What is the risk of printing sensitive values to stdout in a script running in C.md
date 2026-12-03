# What is the risk of printing sensitive values to stdout in a script running in CI

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-risk-of-printing-sensitive-values-to-stdout-in-a-script-running-in-ci

#### **Interviewer:**

What is the actual risk of printing sensitive values to stdout in a script running in CI?

#### **Himanshu:**

CI logs often persist and are visible to a broader group of people than intended for a real secret value.

A secret printed to stdout could sit readable in build logs long after the actual script run has finished.

#### **Interviewer:**

Why would CI logs be a bigger risk than a secret briefly appearing in a local developer's terminal?

#### **Himanshu:**

- CI logs persist and are often accessible to the whole team or organization
- A local terminal session disappears once closed unlike a stored CI log
- That persistence and broader visibility multiplies the actual exposure of a leaked secret

#### **Interviewer:**

What would you do to prevent a script from accidentally printing a secret to CI logs?

#### **Himanshu:**

Using CI provided secret masking features and being deliberate about which variables the script echoes anywhere.

Avoiding broad debug output modes that could inadvertently print environment variables including sensitive ones.

#### **Interviewer:**

Would you trust CI's built in secret masking alone or add your own additional safeguards too?

#### **Himanshu:**

Trusting it alone is risky since masking can miss a secret embedded inside a larger string it does not recognize.

Adding explicit care in the script itself about what gets printed is a necessary additional layer of protection.

#### **Interviewer:**

Have you seen a real secret leak into CI logs and what happened as a result?

#### **Himanshu:**

Yes a debug statement accidentally printed an entire environment dump including a database credential into the CI log.

That credential had to be rotated immediately and the debug statement was removed as an urgent follow up fix.

It became a standard review point to check for overly broad debug output in any script running inside CI afterward.
