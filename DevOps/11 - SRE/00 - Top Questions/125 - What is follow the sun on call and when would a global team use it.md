# What is follow the sun on call and when would a global team use it

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-follow-the-sun-on-call-and-when-would-a-global-team-use-it

#### **Interviewer:**

What is follow the sun on call and when would a global team use it?

#### **Himanshu:**

Follow the sun on call hands off responsibility between teams in different time zones so nobody responds during their own night.

A global team would use it when they have enough geographic distribution to cover every hour without anyone working overnight.

#### **Interviewer:**

Why is avoiding overnight response such a valuable goal that justifies the added coordination complexity of this model?

#### **Himanshu:**

- Overnight response causes disproportionate fatigue and burnout compared to daytime incident response
- Response quality tends to be sharper when the responder is fully awake and alert
- The coordination cost is often worth it for teams large enough to fully support the model

#### **Interviewer:**

What would a team need in place before this follow the sun model could work well in practice?

#### **Himanshu:**

Clear handoff documentation and enough overlap between regions to transfer context without losing important details.

Without solid handoff practices this model risks losing critical information at every regional transition point.

#### **Interviewer:**

Would follow the sun on call make sense for a smaller team without much geographic distribution?

#### **Himanshu:**

Not really since it requires enough people across enough time zones to fully cover each shift without gaps.

A smaller team would likely need a traditional rotation instead until they grow into the geographic distribution needed.

#### **Interviewer:**

Have you worked on a team that used follow the sun on call and seen how it affected responder wellbeing?

#### **Himanshu:**

Yes a globally distributed team switched from overnight rotations to follow the sun and reported noticeably less fatigue afterward.

The handoff process took real effort to get right but the wellbeing improvement made that investment clearly worthwhile.

It was a strong example of how organizational scale can directly translate into a better on call experience.
