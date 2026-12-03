# How would you handle pagination when listing a large number of AWS resources with Boto3

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-handle-pagination-when-listing-a-large-number-of-aws-resources-with-boto3

#### **Interviewer:**

How would you handle pagination when listing a large number of AWS resources with Boto3?

#### **Himanshu:**

Using Boto3's built in paginator for the API call rather than manually tracking the next token myself.

The paginator handles fetching each page automatically letting the script iterate through results as if it were one list.

#### **Interviewer:**

Why would you prefer the paginator over manually handling the next token yourself?

#### **Himanshu:**

- The paginator removes repetitive boilerplate for tracking tokens across calls
- It reduces the risk of a bug accidentally dropping or duplicating a page of results
- Boto3's paginator is already tested and consistent across every supported service

#### **Interviewer:**

What would go wrong if a script forgot to handle pagination at all for a large resource list?

#### **Himanshu:**

It would only ever see the first page of results silently missing everything beyond that first batch.

That silent truncation is dangerous since the script would appear to work correctly while processing incomplete data.

#### **Interviewer:**

Would you load every paginated result into memory at once or process each page as it arrives?

#### **Himanshu:**

Processing each page as it arrives whenever possible keeps memory usage low even against a massive result set.

Loading everything into memory first only makes sense if the script needs the full set before doing any real work.

#### **Interviewer:**

Have you hit a bug caused by missing pagination in a real script before?

#### **Himanshu:**

Yes an early script of mine listed S3 objects without using the paginator and silently stopped after the first thousand results.

It looked like it worked correctly until someone noticed objects were missing from a bucket with far more than a thousand items.

Switching to the paginator fixed it completely and I now default to it for every listing call regardless of expected size.
