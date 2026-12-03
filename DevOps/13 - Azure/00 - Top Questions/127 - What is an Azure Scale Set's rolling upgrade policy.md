# What is an Azure Scale Set's rolling upgrade policy

*Azure › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-an-azure-scale-sets-rolling-upgrade-policy

#### **Interviewer:**

What is an Azure Scale Set's rolling upgrade policy?

#### **Himanshu:**

A rolling upgrade policy updates instances within a Scale Set gradually rather than all at once to minimize service disruption.

It defines settings like the batch size and pause duration between batches controlling how gradually the update rolls out.

#### **Interviewer:**

Why does rolling instances gradually rather than all at once matter so much for maintaining service availability during an update?

#### **Himanshu:**

- Updating every instance simultaneously would briefly remove all serving capacity from the pool at once
- A gradual rollout keeps most instances serving traffic normally while only a small batch updates at a time
- That approach maintains availability throughout the entire update process rather than risking a full outage

#### **Interviewer:**

What would you configure for the batch size and pause duration to balance update speed against safety?

#### **Himanshu:**

A smaller batch size with a meaningful pause between batches gives more caution while a larger batch speeds up the overall rollout.

The right balance depends on how much risk tolerance the specific service has for a faster but slightly less cautious rollout.

#### **Interviewer:**

Would you use the same rolling upgrade configuration for every Scale Set regardless of the workload it hosts?

#### **Himanshu:**

No a critical production service might warrant a more cautious slower rollout than a lower stakes internal tool.

Matching rollout caution to the workload's actual criticality avoids either unnecessary slowness or excessive risk.

#### **Interviewer:**

Have you configured a rolling upgrade policy that successfully prevented a bad update from causing a full outage?

#### **Himanshu:**

Yes a rolling upgrade caught a bad configuration change within the first batch before it ever reached the rest of the fleet.

Without that gradual rollout the bad change would likely have hit every instance simultaneously causing a much larger outage.

That incident is a clear example of why rolling upgrades matter beyond just theoretical best practice.
