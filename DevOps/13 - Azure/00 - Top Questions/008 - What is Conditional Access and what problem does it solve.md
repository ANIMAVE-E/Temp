# What is Conditional Access and what problem does it solve

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-conditional-access-and-what-problem-does-it-solve

#### **Interviewer:**

What is Conditional Access and what problem does it solve?

#### **Himanshu:**

Conditional Access enforces additional authentication requirements based on context like location device or risk level.

It solves the problem of applying uniform authentication rules regardless of how risky or unusual a specific sign in attempt looks.

#### **Interviewer:**

Why does context aware authentication matter more than simply requiring the same strong authentication for every single sign in attempt?

#### **Himanshu:**

- Requiring maximum friction on every sign in regardless of risk creates unnecessary burden for low risk everyday access
- Conditional Access applies stronger requirements specifically when the context signals elevated real risk
- That targeted approach balances security and user experience better than a uniform blanket policy

#### **Interviewer:**

What kind of contextual signal would typically trigger a stricter Conditional Access requirement for a sign in attempt?

#### **Himanshu:**

An unfamiliar location an unmanaged device or a sign in flagged as risky by Entra ID's threat intelligence all commonly trigger it.

Those signals collectively help distinguish a routine sign in from one that truly warrants additional scrutiny.

#### **Interviewer:**

Would you apply the same Conditional Access policy uniformly across every application in an organization?

#### **Himanshu:**

Not necessarily a highly sensitive application might warrant stricter policy than a low risk internal tool with different exposure.

Matching policy strictness to each application's actual sensitivity avoids either under protecting critical systems or over restricting low risk ones.

#### **Interviewer:**

Have you designed a Conditional Access policy that caught a real risky sign in attempt before it caused a security incident?

#### **Himanshu:**

Yes a policy flagging sign ins from unfamiliar locations caught what turned out to be a compromised credential being used from an unusual location.

The additional authentication challenge that policy triggered stopped that access attempt before it could cause any real damage.

It was a clear demonstration of how context aware policy can catch risk a uniform authentication requirement would have missed entirely.
