# What is a Revision in Cloud Run and how does traffic splitting work between revisions

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-revision-in-cloud-run-and-how-does-traffic-splitting-work-between-revisions

#### **Interviewer:**

What is a Revision in Cloud Run and how does traffic splitting work between revisions?

#### **Himanshu:**

A Revision is an immutable snapshot of a Cloud Run service's configuration and container image created each time you deploy a new version.

Traffic splitting lets you route a percentage of incoming requests to different revisions simultaneously rather than switching all traffic at once.

#### **Interviewer:**

Why does this immutable revision model matter for how safely a team can deploy new versions of an application?

#### **Himanshu:**

- Each revision remains a stable unchanging reference point you can route traffic to or roll back to instantly
- That immutability means a bad deployment never corrupts a previous known good revision
- Traffic splitting between revisions enables gradual rollout patterns that reduce deployment risk

#### **Interviewer:**

What would a typical gradual rollout look like using traffic splitting between an old and a new revision?

#### **Himanshu:**

Route a small percentage like five percent to the new revision while the rest continues to the proven existing one.

Gradually increasing that percentage over time mirrors a canary deployment but implemented purely through Cloud Run's native traffic splitting.

#### **Interviewer:**

Would you always route one hundred percent of traffic to a new revision immediately or use gradual traffic splitting by default?

#### **Himanshu:**

Gradual splitting is safer for anything with real deployment risk while a trivial low risk change might reasonably skip that caution.

The added safety of gradual splitting rarely comes with meaningful downside worth avoiding for most real deployments.

#### **Interviewer:**

Have you used traffic splitting between Cloud Run revisions to catch a bad deployment before it reached all users?

#### **Himanshu:**

Yes a new revision caused elevated error rates at a small traffic percentage and was rolled back before wider exposure ever happened.

Without traffic splitting that same bug would have hit every user simultaneously with far greater impact.

It remains one of the clearest examples I have of a simple deployment pattern preventing real damage.
