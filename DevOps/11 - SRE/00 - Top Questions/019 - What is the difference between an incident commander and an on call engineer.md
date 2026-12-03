# What is the difference between an incident commander and an on call engineer

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-an-incident-commander-and-an-on-call-engineer

#### **Interviewer:**

What is the difference between an incident commander and an on call engineer?

#### **Himanshu:**

The on call engineer investigates and fixes the technical problem while the incident commander coordinates the response.

A small incident might only need the on call engineer but a major one needs a dedicated commander too.

#### **Interviewer:**

Why would a major incident specifically need both roles filled separately rather than combining them?

#### **Himanshu:**

- Debugging under pressure already consumes full attention without adding coordination duties on top
- Stakeholders need consistent updates that a deeply focused engineer cannot reliably provide mid investigation
- Splitting the roles lets each person do their job well instead of doing both poorly

#### **Interviewer:**

How would you decide when an incident is small enough that one person can handle both roles?

#### **Himanshu:**

If the impact is contained and a single engineer can both investigate and communicate without much strain.

Once more than one team or a wider audience needs updates it is time to bring in a separate commander.

#### **Interviewer:**

Could the same person hold both roles across different incidents on different days?

#### **Himanshu:**

Yes many engineers rotate between being on call and serving as commander depending on the incident and schedule.

Training a broad pool in both skill sets keeps the response flexible rather than depending on one specific person.

#### **Interviewer:**

Have you played both roles yourself and noticed how differently they demand you think?

#### **Himanshu:**

Yes as on call I focus narrowly on the technical trail while as commander I have to constantly zoom out.

Switching between those two mindsets mid incident is hard which is why I now try to avoid holding both at once.

That experience is exactly why I push teams to keep the roles separate whenever the incident is big enough.
