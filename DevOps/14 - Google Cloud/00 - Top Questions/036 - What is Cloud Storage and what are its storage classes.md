# What is Cloud Storage and what are its storage classes

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-cloud-storage-and-what-are-its-storage-classes

#### **Interviewer:**

What is Cloud Storage and what are its storage classes?

#### **Himanshu:**

Cloud Storage is GCP's object storage service designed for storing large amounts of unstructured data at scale.

Its storage classes include Standard Nearline Coldline and Archive each trading storage cost against retrieval cost and speed differently.

#### **Interviewer:**

Why does having multiple storage classes matter for controlling overall storage cost as data ages?

#### **Himanshu:**

- Data access patterns naturally shift as data ages with older data typically accessed far less frequently
- Storing infrequently accessed data in a cheaper class avoids paying a premium for capacity it rarely uses
- Matching class to real access pattern can meaningfully reduce total storage spend at scale

#### **Interviewer:**

How would you determine which storage class is appropriate for a given dataset rather than guessing at access patterns?

#### **Himanshu:**

Analyze actual access frequency through storage analytics rather than assuming based on how the data is generally described.

Real access data often reveals patterns that differ from what the team originally assumed about a specific dataset.

#### **Interviewer:**

Would you ever automate the transition of data between these classes over time?

#### **Himanshu:**

Yes lifecycle management rules can automatically move data to cheaper classes as it ages and becomes less frequently accessed.

That automation removes the need for manual intervention as access patterns naturally shift over an object's lifetime.

#### **Interviewer:**

Have you used storage class analysis to meaningfully reduce Cloud Storage costs for a real workload?

#### **Himanshu:**

Yes analyzing access patterns on an old logs bucket revealed most objects were never accessed after a month of being created.

Moving that aging data into the Archive class through a lifecycle rule cut storage cost for that bucket significantly.

It was a straightforward optimization once the real access data made the right storage class obvious.
