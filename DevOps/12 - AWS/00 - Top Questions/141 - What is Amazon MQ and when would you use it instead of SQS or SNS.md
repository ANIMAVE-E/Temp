# What is Amazon MQ and when would you use it instead of SQS or SNS

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-amazon-mq-and-when-would-you-use-it-instead-of-sqs-or-sns

#### **Interviewer:**

What is Amazon MQ and when would you use it instead of SQS or SNS?

#### **Himanshu:**

Amazon MQ is a managed message broker supporting standard protocols like AMQP and MQTT rather than AWS's own proprietary messaging model.

You would use it when migrating an existing application built on a traditional message broker without wanting to rewrite its messaging code.

#### **Interviewer:**

Why would protocol compatibility matter enough to justify choosing MQ over the more AWS native SQS or SNS?

#### **Himanshu:**

- An existing application built against a standard protocol would need significant rewriting to use SQS's proprietary API instead
- MQ lets that application migrate to AWS managed infrastructure without changing its existing messaging code at all
- That compatibility significantly reduces the migration effort compared to adopting AWS's own native messaging services

#### **Interviewer:**

What tradeoff comes with choosing MQ's broader compatibility over SQS or SNS's more AWS native design?

#### **Himanshu:**

MQ generally does not scale as elastically or cost as efficiently as SQS for a brand new application with no legacy protocol requirement.

That tradeoff makes MQ specifically valuable for migration scenarios rather than being the default choice for new application development.

#### **Interviewer:**

Would you recommend MQ for a brand new application with no existing protocol dependency to preserve?

#### **Himanshu:**

No a new application without that legacy constraint is usually better served by SQS or SNS's more scalable AWS native design.

MQ's value is specifically unlocking migration compatibility rather than offering advantages for greenfield application development.

#### **Interviewer:**

Have you used Amazon MQ to migrate a legacy application without rewriting its existing messaging protocol integration?

#### **Himanshu:**

Yes a legacy application built on a traditional AMQP broker migrated to AWS using MQ without touching its existing messaging code at all.

That compatibility saved significant engineering effort compared to what a full rewrite toward SQS's proprietary API would have required.

It was a clear example of MQ solving exactly the migration problem it was specifically designed to address.
