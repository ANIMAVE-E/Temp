# What is the difference between Hot Cool and Archive storage tiers

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-hot-cool-and-archive-storage-tiers

#### **Interviewer:**

What is the difference between Hot Cool and Archive storage tiers?

#### **Himanshu:**

Hot is optimized for frequently accessed data with the highest storage cost but lowest access cost.

Cool suits infrequently accessed data with lower storage cost while Archive offers the lowest storage cost with much slower retrieval requiring rehydration.

#### **Interviewer:**

Why does Archive's rehydration requirement matter so much for what kind of data should be placed in that tier?

#### **Himanshu:**

- Archive data cannot be accessed instantly and requires an explicit rehydration process taking hours to complete
- That delay makes Archive completely unsuitable for any data that might need urgent unplanned access
- Data placed in Archive should be truly rarely needed with tolerance for that retrieval delay when it is

#### **Interviewer:**

What kind of data would be a poor fit for the Archive tier despite its attractive low storage cost?

#### **Himanshu:**

Compliance data that might need urgent retrieval during an audit or legal request is a poor fit given Archive's slow rehydration delay.

Choosing the wrong tier for that kind of data could create a real problem if urgent access is ever needed unexpectedly.

#### **Interviewer:**

Would you move data directly from Hot to Archive or step it through Cool first as it ages?

#### **Himanshu:**

A staged transition through Cool before Archive often matches gradually declining access patterns better than jumping straight to Archive.

That staged approach avoids prematurely locking data into Archive's slow retrieval before access frequency has truly dropped enough.

#### **Interviewer:**

Have you had to explain the tradeoff of Archive's slow rehydration to a team considering it for data that might need urgent access?

#### **Himanshu:**

Yes a team wanted to move compliance data to Archive purely for cost savings without considering the retrieval delay implications.

Explaining that an urgent audit request could face hours of delay convinced them to keep that specific data in Cool instead.

That conversation prevented a real operational problem that would only have surfaced during an actual urgent retrieval need.
