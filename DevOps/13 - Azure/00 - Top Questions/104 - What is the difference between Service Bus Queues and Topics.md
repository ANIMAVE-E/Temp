# What is the difference between Service Bus Queues and Topics

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-service-bus-queues-and-topics

#### **Interviewer:**

What is the difference between Service Bus Queues and Topics?

#### **Himanshu:**

A Queue delivers each message to exactly one consumer following a point to point messaging pattern.

A Topic broadcasts a message to multiple independent subscriptions following a publish subscribe pattern instead.

#### **Interviewer:**

Why does this broadcast versus point to point distinction matter for how you would design a messaging architecture?

#### **Himanshu:**

- Topics naturally fit scenarios where multiple independent systems need to react to the same event
- Queues naturally fit scenarios where work needs to be reliably processed by exactly one consumer
- Confusing these two purposes leads to an architecture poorly matched to its actual communication pattern

#### **Interviewer:**

Could you give an example scenario that clearly calls for a Topic's broadcast model over a Queue's single consumer model?

#### **Himanshu:**

An order placed event that needs to trigger inventory update shipping and email notification simultaneously fits a Topic naturally.

Each of those independent systems can subscribe to the same event without needing to coordinate with each other directly.

#### **Interviewer:**

Would you ever use both Queues and Topics together within the same overall messaging architecture?

#### **Himanshu:**

Yes a common pattern uses Topics for broadcasting events while individual downstream processing uses Queues for reliable point to point handling.

That combination captures Topic's broadcast reach alongside Queue's reliable per consumer message handling guarantees.

#### **Interviewer:**

Have you designed a messaging architecture combining Queues and Topics to solve a real communication need?

#### **Himanshu:**

Yes an event needed to reach three separate downstream systems each with their own independent processing pace and failure handling.

Publishing to a Topic and having each system consume from its own dedicated subscription gave exactly that independence for all three.

It was a clean pattern that avoided coupling the three downstream systems to each other's processing speed or availability.
