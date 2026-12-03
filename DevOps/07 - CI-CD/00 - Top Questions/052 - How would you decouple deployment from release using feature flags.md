# How would you decouple deployment from release using feature flags

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-decouple-deployment-from-release-using-feature-flags

#### **Interviewer:**

How would you decouple deployment from release using feature flags?

#### **Himanshu:**

Deploying new code with its actual feature wrapped in a flag that defaults to off. Only later turning that flag on once you are ready for it to be visible.

This means the deployment itself and the actual release of that feature to users become two separate independent events.

#### **Interviewer:**

Why would a team want these two events separated rather than always releasing exactly when they deploy?

#### **Himanshu:**

- Deploying code frequently in small increments becomes safer without exposing incomplete features
- A feature can be fully tested in production behind the flag before being turned on
- Marketing or business timing for a feature's actual release no longer needs to align with a specific deployment

#### **Interviewer:**

Does this mean incomplete or unfinished code can safely sit in production as long as it stays behind a flag?

#### **Himanshu:**

Yes one of the real benefits. As long as the flag defaults to off that unfinished code has zero actual effect on real users until deliberately turned on.

This lets a team merge and deploy work incrementally rather than needing to hold an entire feature branch until it is fully complete before merging anything at all.

#### **Interviewer:**

What would you need to be careful about with code sitting behind a flag for a extended period?

#### **Himanshu:**

Making sure that flagged off code path is still exercised by your test suite. Otherwise it could silently break without anyone noticing until the flag is turned on.

This is exactly why testing both the flag on and flag off states matters. Not just assuming the off state stays safe simply because nobody is actively looking at it.

#### **Interviewer:**

Have you used this decoupled deploy then release pattern for a real feature and what benefit did it deliver?

#### **Himanshu:**

Yes we deployed a large new feature incrementally over several weeks behind a flag. Merging and deploying small pieces continuously rather than holding one large branch until completion.

Once the feature was complete and tested in production behind that flag we turned it on for a small percentage of users first before a full rollout.

That decoupled approach let us catch issues early through small incremental deployments rather than discovering problems only once a large batch of changes finally merged all at once.
