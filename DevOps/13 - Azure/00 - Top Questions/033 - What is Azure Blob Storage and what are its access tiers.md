# What is Azure Blob Storage and what are its access tiers

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-blob-storage-and-what-are-its-access-tiers

#### **Interviewer:**

What is Azure Blob Storage and what are its access tiers?

#### **Himanshu:**

Azure Blob Storage is Azure's object storage service designed for storing large amounts of unstructured data at scale.

Its access tiers include Hot Cool and Archive each trading storage cost against retrieval cost and speed differently.

#### **Interviewer:**

Why does having multiple access tiers matter for controlling overall storage cost as data ages?

#### **Himanshu:**

- Data access patterns naturally shift as data ages with older data typically accessed far less frequently
- Storing infrequently accessed data in a cheaper tier avoids paying a premium for capacity it rarely uses
- Matching tier to real access pattern can meaningfully reduce total storage spend at scale

#### **Interviewer:**

How would you determine which tier is appropriate for a given dataset rather than guessing at access patterns?

#### **Himanshu:**

Analyze actual access frequency through storage analytics rather than assuming based on how the data is generally described.

Real access data often reveals patterns that differ from what the team originally assumed about a specific dataset.

#### **Interviewer:**

Would you ever automate the transition of data between these tiers over time?

#### **Himanshu:**

Yes lifecycle management policies can automatically move data to cheaper tiers as it ages and becomes less frequently accessed.

That automation removes the need for manual intervention as access patterns naturally shift over an object's lifetime.

#### **Interviewer:**

Have you used tier analysis to meaningfully reduce Blob Storage costs for a real workload?

#### **Himanshu:**

Yes analyzing access patterns on an old logs container revealed most blobs were never accessed after a month of being created.

Moving that aging data into the Archive tier through a lifecycle policy cut storage cost for that container significantly.

It was a straightforward optimization once the real access data made the right tier assignment obvious.
