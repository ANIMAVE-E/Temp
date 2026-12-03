# What is SNS and how is it different from SQS

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-sns-and-how-is-it-different-from-sqs

#### **Interviewer:**

What is SNS and how is it different from SQS?

#### **Himanshu:**

SNS is a publish subscribe messaging service broadcasting a message to many subscribers at once.

SQS is a queue holding messages for a single consumer to pull and process rather than broadcasting to multiple recipients.

#### **Interviewer:**

Why does this broadcast versus point to point distinction matter for how you would design a messaging architecture?

#### **Himanshu:**

- SNS naturally fits scenarios where multiple independent systems need to react to the same event
- SQS naturally fits scenarios where work needs to be reliably processed by exactly one consumer
- Confusing these two purposes leads to an architecture poorly matched to its actual communication pattern

#### **Interviewer:**

Could you give an example scenario that clearly calls for SNS's broadcast model over SQS's single consumer model?

#### **Himanshu:**

An order placed event that needs to trigger inventory update shipping and email notification simultaneously fits SNS naturally.

Each of those independent systems can subscribe to the same event without needing to coordinate with each other directly.

#### **Interviewer:**

Would you ever use SNS and SQS together in the same architecture rather than choosing one exclusively?

#### **Himanshu:**

Yes a common pattern fans out an SNS topic into multiple SQS queues giving each subscriber their own reliable processing queue.

That combination captures SNS's broadcast reach alongside SQS's reliable per consumer message handling guarantees.

#### **Interviewer:**

Have you designed a messaging architecture combining SNS and SQS to solve a real fan out communication need?

#### **Himanshu:**

Yes an event needed to reach three separate downstream systems each with their own independent processing pace and failure handling.

Publishing to SNS and having each system consume from its own dedicated SQS queue gave exactly that independence for all three.

It was a clean pattern that avoided coupling the three downstream systems to each other's processing speed or availability.
