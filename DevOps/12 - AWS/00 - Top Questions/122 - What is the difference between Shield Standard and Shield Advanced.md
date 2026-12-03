# What is the difference between Shield Standard and Shield Advanced

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-shield-standard-and-shield-advanced

#### **Interviewer:**

What is the difference between Shield Standard and Shield Advanced?

#### **Himanshu:**

Shield Standard provides automatic free baseline DDoS protection for every AWS account without any configuration.

Shield Advanced adds enhanced detection dedicated response support and cost protection for larger scale sophisticated attacks.

#### **Interviewer:**

Why would a business pay for Shield Advanced when Shield Standard already provides free baseline protection?

#### **Himanshu:**

- Larger more sophisticated attacks need more advanced detection and mitigation Standard does not provide
- Dedicated support during an active attack matters enormously for a business critical service
- Cost protection against scaling charges during an attack can save significant unexpected expense

#### **Interviewer:**

What kind of business would specifically justify the added cost of Shield Advanced over the free Standard tier?

#### **Himanshu:**

A business where downtime from a sophisticated DDoS attack carries significant revenue or reputational risk justifies that investment.

Smaller lower stakes applications might reasonably rely on Standard's baseline protection without the added Advanced cost.

#### **Interviewer:**

Would you recommend Shield Advanced for every production application regardless of its criticality?

#### **Himanshu:**

No the added cost should be weighed against the specific application's actual criticality and realistic attack risk profile.

Applying it universally without that consideration means paying for protection some applications simply do not need.

#### **Interviewer:**

Have you had to justify the cost of Shield Advanced for a specific critical application to stakeholders?

#### **Himanshu:**

Yes a revenue critical service faced a real DDoS attempt and Shield Advanced's dedicated response support proved its value immediately.

That incident made the ongoing cost easy to justify compared to the potential revenue loss from extended downtime during an attack.

It reinforced why the decision should be based on real risk assessment rather than either blanket adoption or blanket avoidance.
