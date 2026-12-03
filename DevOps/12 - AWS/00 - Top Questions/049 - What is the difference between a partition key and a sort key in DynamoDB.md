# What is the difference between a partition key and a sort key in DynamoDB

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-a-partition-key-and-a-sort-key-in-dynamodb

#### **Interviewer:**

What is the difference between a partition key and a sort key in DynamoDB?

#### **Himanshu:**

The partition key determines which physical partition an item lives on while the sort key orders items within that same partition.

Together they form a composite primary key letting multiple related items share a partition while staying uniquely identifiable.

#### **Interviewer:**

Why does combining these two keys enable data modeling patterns a partition key alone could not support?

#### **Himanshu:**

- A sort key lets you store multiple related items under the same partition key efficiently
- Range queries within a partition become possible by filtering on the sort key
- That combination enables modeling one to many relationships within a single table design

#### **Interviewer:**

Could you give an example of a data model that benefits from this partition and sort key combination?

#### **Himanshu:**

An order history table using customer ID as partition key and order timestamp as sort key groups each customer's orders together.

That design lets you efficiently query all orders for one customer sorted chronologically in a single request.

#### **Interviewer:**

Would every DynamoDB table need a sort key or is a partition key alone sometimes sufficient?

#### **Himanshu:**

A partition key alone is sufficient when each item is independently accessed without needing to group related items together.

Adding a sort key only makes sense when the access pattern truly benefits from grouping and ordering related data.

#### **Interviewer:**

Have you designed a DynamoDB table using a sort key to solve a real one to many data access pattern?

#### **Himanshu:**

Yes a table needed to store multiple events per user and querying all of one user's events efficiently was the core requirement.

Using user ID as partition key and event timestamp as sort key made that exact access pattern fast and simple to implement.

It was a clean example of how choosing the right key structure upfront shapes what queries stay efficient later.
