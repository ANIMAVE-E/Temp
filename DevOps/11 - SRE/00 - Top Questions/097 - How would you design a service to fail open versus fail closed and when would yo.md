# How would you design a service to fail open versus fail closed and when would you pick each

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-design-a-service-to-fail-open-versus-fail-closed-and-when-would-you-pick-each

#### **Interviewer:**

How would you design a service to fail open versus fail closed and when would you pick each?

#### **Himanshu:**

Fail open allows the request through by default when a check fails while fail closed blocks the request by default.

The right choice depends entirely on whether availability or strict correctness matters more for that specific check.

#### **Interviewer:**

Why would a team ever choose to fail open rather than always defaulting to the safer sounding fail closed option?

#### **Himanshu:**

- Fail closed on every check risks blocking all legitimate traffic during an unrelated outage of the checking system
- Some checks are non critical enough that letting a request through briefly poses little real risk
- Availability sometimes matters more than perfect enforcement for lower stakes checks

#### **Interviewer:**

Could you give an example of a check that should almost always fail closed rather than fail open?

#### **Himanshu:**

An authentication check should fail closed since letting unauthenticated requests through poses a serious security risk.

The cost of blocking legitimate users briefly is far lower than the cost of a security bypass during an outage.

#### **Interviewer:**

How would you communicate the tradeoff of a fail open design choice to stakeholders who might assume fail closed is always safer?

#### **Himanshu:**

Walk through the specific failure scenario and its real impact rather than relying on the general assumption alone.

Concrete scenarios usually clarify why the seemingly less safe option is the more appropriate choice here.

#### **Interviewer:**

Have you had to defend a fail open design decision that initially seemed risky to others on the team?

#### **Himanshu:**

Yes a feature flag check was set to fail open so an outage in that service would not block core checkout functionality.

Explaining that the flag check was non critical compared to checkout availability made the reasoning clear to the team.

That decision paid off months later when the flag service did have a brief outage with zero impact on checkout.
