# How would you design a disaster recovery strategy across multiple Regions in GCP

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-how-would-you-design-a-disaster-recovery-strategy-across-multiple-regions-in-gcp

#### **Interviewer:**

How would you design a disaster recovery strategy across multiple Regions in GCP?

#### **Himanshu:**

Replicate critical data and infrastructure configuration to a secondary Region with a documented failover process for redirecting traffic.

The specific approach depends on the recovery time and recovery point objectives the business requires for that particular service.

#### **Interviewer:**

Why do recovery time and recovery point objectives matter so much for shaping the actual disaster recovery design chosen?

#### **Himanshu:**

- A tight recovery time objective demands a warm or hot standby ready to take over almost immediately
- A looser recovery time objective can tolerate a slower cold standby rebuilt only when disaster strikes
- Matching the design to those objectives avoids overinvesting in readiness the business does not truly need

#### **Interviewer:**

What would happen if a team built a cold standby disaster recovery plan for a service with a very tight recovery time objective?

#### **Himanshu:**

The service would remain down far longer than the business could tolerate while the cold standby was manually brought online.

That mismatch between the plan and the real objective would fail the business need despite technically having a disaster recovery plan.

#### **Interviewer:**

Would every service in an organization need the same level of disaster recovery investment applied uniformly?

#### **Himanshu:**

No critical customer facing services typically justify a much higher investment than an internal tool with a looser tolerance for downtime.

Matching investment to each service's real business impact avoids overspending on recovery capability that is rarely if ever needed.

#### **Interviewer:**

Have you designed and tested a disaster recovery plan across multiple Regions for a real critical service?

#### **Himanshu:**

Yes a critical service replicated its data continuously to a secondary Region with a documented failover runbook the team practiced regularly.

A scheduled failover drill confirmed the process worked within the required recovery time before ever needing it during a real incident.

That regular practice was what gave the team real confidence the plan would work rather than just assuming it would.
