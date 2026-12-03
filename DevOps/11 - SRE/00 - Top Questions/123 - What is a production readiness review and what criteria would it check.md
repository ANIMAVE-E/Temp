# What is a production readiness review and what criteria would it check

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-production-readiness-review-and-what-criteria-would-it-check

#### **Interviewer:**

What is a production readiness review and what criteria would it check?

#### **Himanshu:**

A production readiness review is a formal check confirming a service meets a defined bar before serving real traffic.

Criteria typically include monitoring alerting capacity testing security review and a clearly assigned on call owner.

#### **Interviewer:**

Why does a service need this formal review rather than trusting the building team's own confidence that it is ready?

#### **Himanshu:**

- Teams building a new service can overlook gaps that feel obvious to an outside reviewer
- A formal review creates a consistent bar applied across every service rather than varying by team
- Independent review catches blind spots the builders are too close to the work to notice themselves

#### **Interviewer:**

How would you handle a service that fails several criteria but faces strong pressure to launch on schedule?

#### **Himanshu:**

Separate criteria into hard blockers versus items that can reasonably follow shortly after launch with a clear commitment.

Not every gap needs to block launch but critical ones like missing alerting almost always should.

#### **Interviewer:**

Who should own the production readiness review process for an organization with many teams launching new services?

#### **Himanshu:**

A centralized SRE function typically owns the criteria and process to keep the bar consistent across every team.

Individual teams can still tailor specific details but the core review structure should remain the same everywhere.

#### **Interviewer:**

Have you run a production readiness review that caught a serious gap before a service launched?

#### **Himanshu:**

Yes a review caught that a new service had zero alerting configured just days before its planned production launch.

Fixing that gap before launch avoided what would have been a completely blind response to the service's very first incident.

That catch is a big reason I treat this review as a mandatory step rather than an optional formality.
