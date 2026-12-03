# How would you write a Python script to bulk update DNS records via an API

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-to-bulk-update-dns-records-via-an-api

#### **Interviewer:**

How would you write a Python script to bulk update DNS records via an API?

#### **Himanshu:**

Reading the list of records and their target values from a source file then calling the DNS provider's API for each one.

Running it in dry run mode first to preview exactly what would change before applying any real updates.

#### **Interviewer:**

Why would that dry run preview matter so much specifically for DNS record changes?

#### **Himanshu:**

- A mistake in DNS could break traffic routing for an entire domain
- DNS changes propagate and can take time to reverse if something goes wrong
- A preview catches an obvious mistake before it reaches production DNS

#### **Interviewer:**

Would you update every record in one large batch or process them incrementally with verification between batches?

#### **Himanshu:**

Incrementally makes more sense for a large batch since verifying a smaller batch first limits actual blast radius if something is wrong.

Once a smaller batch succeeds cleanly proceeding with the rest becomes much lower risk than one massive all at once update.

#### **Interviewer:**

What would you do if one record in the batch failed to update while the rest succeeded?

#### **Himanshu:**

Logging that specific failure clearly and continuing with the remaining records rather than stopping the entire batch.

That partial failure handling avoids letting one bad record block updates to every other unrelated record in the batch.

#### **Interviewer:**

Have you built and run this kind of bulk DNS update script for a real domain migration?

#### **Himanshu:**

Yes I built a script bulk updating DNS records during a provider migration for a large set of domains.

The dry run preview caught a formatting mistake in our source file before any real DNS records were touched.

Processing incrementally with verification between batches let us catch and fix issues before they affected every domain.
