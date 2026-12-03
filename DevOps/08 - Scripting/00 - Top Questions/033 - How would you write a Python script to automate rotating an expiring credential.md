# How would you write a Python script to automate rotating an expiring credential

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-to-automate-rotating-an-expiring-credential

#### **Interviewer:**

How would you write a Python script to automate rotating an expiring credential?

#### **Himanshu:**

Generating a new credential first then updating whatever consumes it before revoking the old one.

That order avoids a gap where nothing valid exists between revoking the old credential and the new one taking effect.

#### **Interviewer:**

Why would that ordering of create then update then revoke matter so much?

#### **Himanshu:**

- Revoking first would break anything still using the old credential immediately
- Creating the new one first ensures a valid credential always exists
- That ordering avoids any actual downtime during the rotation process itself

#### **Interviewer:**

What would you do if updating every consumer of the credential could not happen atomically all at once?

#### **Himanshu:**

Keeping the old credential valid until every consumer has confirmed using the new one successfully.

Only after that confirmation would the script revoke the old credential safely without breaking anything still using it.

#### **Interviewer:**

Would you automate the full rotation including revocation or keep revocation as a manual step for safety?

#### **Himanshu:**

For well tested rotation flows full automation including revocation makes sense once confidence is high.

For a newer or riskier rotation flow keeping revocation manual initially adds a real safety check before fully trusting automation.

#### **Interviewer:**

Have you automated credential rotation for a real system and did the ordering matter in practice?

#### **Himanshu:**

Yes I automated rotating a database credential used by several services sharing the same secret.

The create update revoke ordering let every service pick up the new credential before the old one stopped working.

Getting that ordering right avoided what would have otherwise been a service outage during every single rotation cycle.
