# What is a postmortem and how does it relate to security incidents

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-a-postmortem-and-how-does-it-relate-to-security-incidents

#### **Interviewer:**

What is a postmortem and how does it relate to security incidents?

#### **Himanshu:**

A postmortem is a structured review conducted after an incident to understand what happened and prevent it recurring.

For security incidents it specifically examines both the technical failure and any process gaps that allowed it.

#### **Interviewer:**

Why does a security postmortem need to cover process gaps in addition to the technical root cause?

#### **Himanshu:**

- A technical fix alone does not address a broken review or approval process that let the issue through
- Process gaps often allow the exact same category of mistake to happen again in a different form
- Addressing both together closes the issue more completely than a purely technical fix alone

#### **Interviewer:**

Would you conduct a postmortem for every security incident regardless of how minor it seemed?

#### **Himanshu:**

Even a minor incident often reveals a small gap worth understanding before it compounds into something larger.

Scaling the depth of the postmortem to the incident's severity keeps the practice sustainable without becoming excessive.

#### **Interviewer:**

Would you focus a security postmortem on blame or on the underlying systemic factors instead?

#### **Himanshu:**

Systemic factors always. Blaming an individual discourages honest reporting of future incidents and mistakes.

A blameless approach truly encourages people to surface problems early rather than hiding them out of fear.

#### **Interviewer:**

Have you conducted a real security postmortem that led to a meaningful process change?

#### **Himanshu:**

Yes a postmortem after a near miss incident revealed our code review process had a real gap around sensitive changes.

Adding a mandatory security review step for that specific category of change came directly out of that postmortem.

It reinforced why postmortems matter even for incidents that never caused real customer facing harm at all.
