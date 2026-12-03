# What is Azure Service Bus and how does it differ from Storage Queues

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-service-bus-and-how-does-it-differ-from-storage-queues

#### **Interviewer:**

What is Azure Service Bus and how does it differ from Storage Queues?

#### **Himanshu:**

Service Bus is a full featured enterprise messaging service supporting topics sessions and transactions beyond basic queuing.

Storage Queues offer simpler basic queuing at lower cost without those advanced enterprise messaging features.

#### **Interviewer:**

Why would a workload need Service Bus's advanced features rather than simply using the simpler cheaper Storage Queue option?

#### **Himanshu:**

- Topics enable publish subscribe patterns that Storage Queues have no equivalent way to support
- Sessions and transactions support ordered and atomic message processing Storage Queues do not provide
- Those advanced capabilities matter for truly complex enterprise messaging scenarios

#### **Interviewer:**

What kind of workload would be a poor fit for Service Bus given its added cost relative to Storage Queues?

#### **Himanshu:**

A simple straightforward queuing need without any requirement for topics sessions or transactions gets little value from Service Bus.

Paying Service Bus's cost premium for that kind of simple workload wastes money without any real corresponding benefit.

#### **Interviewer:**

Would you default to Storage Queues for a new project or start with Service Bus given its richer feature set?

#### **Himanshu:**

Default to Storage Queues unless a specific known requirement like topics or transactions clearly points toward Service Bus instead.

Starting with the simpler option and upgrading only when truly needed avoids unnecessary cost and complexity upfront.

#### **Interviewer:**

Have you migrated a workload from Storage Queues to Service Bus after hitting a real limitation Storage Queues could not address?

#### **Himanshu:**

Yes a workload needed publish subscribe messaging to multiple independent consumers which Storage Queues simply could not support at all.

Migrating to Service Bus topics gave that exact capability the original simpler queue based design had never been able to provide.

That migration was driven by a concrete technical requirement rather than a preemptive guess about future needs.
