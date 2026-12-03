# How would you list all EC2 instances in a region using Boto3

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-list-all-ec2-instances-in-a-region-using-boto3

#### **Interviewer:**

How would you list all EC2 instances in a region using Boto3?

#### **Himanshu:**

Creating a EC2 client or resource scoped to the target region and calling describe instances against it.

Then iterating through the returned reservations and instances to extract the actual details needed.

#### **Interviewer:**

Why would the response be nested under reservations rather than a flat list of instances directly?

#### **Himanshu:**

- AWS groups instances by the reservation request that originally launched them
- A single reservation can contain multiple instances launched together
- The nested structure is just how the underlying EC2 API models that grouping

#### **Interviewer:**

What would you do if the account had thousands of EC2 instances across that region?

#### **Himanshu:**

Using Boto3's paginator for describe instances so results stream in pages rather than trying to fetch everything in one massive call.

That pagination avoids hitting API limits and keeps memory usage reasonable even against a large account.

#### **Interviewer:**

Would you filter instances at the API level or fetch everything and filter afterward in Python?

#### **Himanshu:**

Filtering at the API level whenever possible since it reduces the actual data transferred and processed by the script.

Boto3 supports filters like instance state directly in the describe instances call rather than pulling everything blindly.

#### **Interviewer:**

Have you written this kind of EC2 listing script for a real operational task?

#### **Himanshu:**

Yes I wrote a script listing every running EC2 instance across regions to build a cost visibility report.

Using the paginator and filtering by running state kept the script fast even against an account with several thousand instances.

That report helped the team spot forgotten instances that were still running and costing money unnecessarily.
