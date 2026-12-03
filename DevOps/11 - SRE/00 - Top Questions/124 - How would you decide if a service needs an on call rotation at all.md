# How would you decide if a service needs an on call rotation at all

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-decide-if-a-service-needs-an-on-call-rotation-at-all

#### **Interviewer:**

How would you decide if a service needs an on call rotation at all?

#### **Himanshu:**

Weigh the business impact of an outage against how tolerable it would be to leave the issue until normal working hours.

A service where an outage causes real revenue or trust damage needs coverage while a low stakes internal tool often does not.

#### **Interviewer:**

Why is business impact a better basis for this decision than simply defaulting every service into an on call rotation?

#### **Himanshu:**

- Putting every service on call spreads limited on call capacity too thin across low value coverage
- Unnecessary on call burden causes burnout without providing meaningful business benefit
- Reserving on call for services that truly need it protects both engineer wellbeing and coverage quality

#### **Interviewer:**

What would you do for a lower impact service that still occasionally needs urgent attention outside working hours?

#### **Himanshu:**

A lighter weight best effort response model can work rather than a formal strict rotation with guaranteed response times.

That middle ground avoids both full on call burden and complete lack of coverage for truly rare urgent situations.

#### **Interviewer:**

Would you revisit this decision over time as a service's importance to the business changes?

#### **Himanshu:**

Yes a service that starts low stakes can grow into something business critical that clearly warrants formal on call coverage.

Reviewing that classification periodically keeps coverage aligned with the service's current real importance.

#### **Interviewer:**

Have you decided a service did not need formal on call coverage and had that decision hold up over time?

#### **Himanshu:**

Yes an internal reporting tool never received formal on call and its rare issues were handled fine during normal business hours.

That decision freed up on call capacity for services where real urgency justified the coverage burden.

It reinforced why on call should be a deliberate decision rather than a default applied blindly to every service.
