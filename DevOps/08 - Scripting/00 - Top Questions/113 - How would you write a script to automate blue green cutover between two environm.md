# How would you write a script to automate blue green cutover between two environments

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-automate-blue-green-cutover-between-two-environments

#### **Interviewer:**

How would you write a script to automate blue green cutover between two environments?

#### **Himanshu:**

Deploying the new version fully into the idle environment and validating it thoroughly before switching traffic over.

Switching traffic at the routing layer only once the idle environment passes every defined health check.

#### **Interviewer:**

Why would you validate the idle environment fully before switching traffic rather than switching and then checking?

#### **Himanshu:**

- Switching first would expose real users to a potentially broken environment immediately
- Validating beforehand catches a problem while it is still isolated from real traffic
- That order keeps the cutover itself as the safe final step rather than the risky first one

#### **Interviewer:**

What would you do if the script detected a problem shortly after switching traffic to the new environment?

#### **Himanshu:**

Switching traffic back to the previous environment immediately since it is still fully intact and ready.

That instant rollback is exactly the core advantage blue green deployment offers over other deployment strategies.

#### **Interviewer:**

Would you automate that rollback decision or require a human to confirm it first?

#### **Himanshu:**

For clear cut health check failures automating the rollback reacts far faster than waiting on a human to notice and decide.

For a more ambiguous signal I would lean toward alerting a human rather than automatically rolling back on uncertain data.

#### **Interviewer:**

Have you built and used this kind of automated blue green cutover script for a real deployment?

#### **Himanshu:**

Yes a script deployed to the idle environment ran a full health check suite then switched traffic only once everything passed.

It once caught a failing health check and automatically rolled back before any real user traffic was affected.

That automated safety net turned what could have been a real incident into a completely invisible non event for users.
