# How would you design a fault tolerant architecture that uses Spot Instances

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-how-would-you-design-a-fault-tolerant-architecture-that-uses-spot-instances

#### **Interviewer:**

How would you design a fault tolerant architecture that uses Spot Instances?

#### **Himanshu:**

Diversify across multiple instance types and availability zones rather than depending on a single Spot capacity pool.

Design the application to checkpoint state regularly and handle interruption gracefully as a routine expected event.

#### **Interviewer:**

Why does diversifying across instance types and zones matter so much for Spot Instance reliability specifically?

#### **Himanshu:**

- Spot capacity availability varies independently across different instance types and zones
- Relying on just one pool risks losing all capacity simultaneously if that specific pool becomes constrained
- Diversification spreads that risk so losing one pool rarely affects the whole fleet at once

#### **Interviewer:**

What role would an Auto Scaling Group with mixed instance types play in this fault tolerant Spot design?

#### **Himanshu:**

It automatically replaces reclaimed capacity by pulling from whichever diversified pool still has availability at that moment.

That automation removes the need for manual intervention every time a specific Spot pool becomes temporarily constrained.

#### **Interviewer:**

Would you run every component of an application on Spot Instances or reserve some for guaranteed capacity?

#### **Himanshu:**

Reserve guaranteed capacity for stateful or latency critical components while Spot handles the fault tolerant stateless portion.

Mixing both captures Spot's savings where safe while protecting the parts of the system that truly cannot tolerate interruption.

#### **Interviewer:**

Have you built a fault tolerant Spot based architecture that survived a real capacity reclamation event smoothly?

#### **Himanshu:**

Yes a batch processing fleet spread across five instance types and three zones barely noticed when one pool was reclaimed.

Auto Scaling simply pulled replacement capacity from the remaining diversified pools without any manual intervention needed.

That smooth handling validated the diversification strategy far better than any theoretical design review could have.
