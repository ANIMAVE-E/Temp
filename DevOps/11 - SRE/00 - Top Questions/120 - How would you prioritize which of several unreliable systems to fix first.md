# How would you prioritize which of several unreliable systems to fix first

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-prioritize-which-of-several-unreliable-systems-to-fix-first

#### **Interviewer:**

How would you prioritize which of several unreliable systems to fix first?

#### **Himanshu:**

Rank systems by combining business impact incident frequency and how close each one is to further degrading.

A system with high business criticality and a rising incident trend should typically take priority over a stable low impact one.

#### **Interviewer:**

Why is combining these different factors together better than ranking systems by just one dimension like incident count alone?

#### **Himanshu:**

- A high incident count on a low impact system matters far less than a lower count on a critical one
- Business impact and technical severity do not always move together in the same direction
- A combined ranking better reflects where fixing effort would deliver the most real value

#### **Interviewer:**

How would you handle a situation where the highest priority system is also the most expensive and slowest to fix?

#### **Himanshu:**

Look for incremental improvements that reduce risk in the short term while the larger fix is planned and executed.

A partial mitigation now combined with a longer term fix often beats waiting entirely for the full solution.

#### **Interviewer:**

Would you ever deprioritize the technically most broken system in favor of a less broken but more critical one?

#### **Himanshu:**

Yes if the more critical system carries far greater business risk that priority should generally win regardless of technical severity.

Prioritization based purely on technical severity without considering business context often leads to the wrong sequencing.

#### **Interviewer:**

Have you had to defend a prioritization decision where the most technically broken system was not fixed first?

#### **Himanshu:**

Yes I deprioritized a frequently failing internal tool in favor of a less frequently failing but revenue critical service.

Explaining the business impact difference made that prioritization decision clear even though it initially seemed counterintuitive.

That decision reinforced why prioritization needs business context and not just a raw count of technical incidents.
