# What is the difference between Standard Nearline Coldline and Archive storage classes

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-standard-nearline-coldline-and-archive-storage-classes

#### **Interviewer:**

What is the difference between Standard Nearline Coldline and Archive storage classes?

#### **Himanshu:**

Standard is optimized for frequently accessed data with the highest storage cost but lowest access cost.

Nearline suits monthly access Coldline suits quarterly access and Archive offers the lowest storage cost for data accessed at most once a year.

#### **Interviewer:**

Why does matching access frequency to the right storage class matter so much beyond just picking the cheapest option available?

#### **Himanshu:**

- Each class charges a minimum storage duration and retrieval fee that penalizes accessing data more often than intended
- Choosing a class cheaper than the real access pattern warrants can significantly increase total cost through those retrieval fees
- Matching the class accurately to real access frequency is what truly delivers the intended cost savings

#### **Interviewer:**

What would happen if data with monthly access was mistakenly placed in the Archive class meant for yearly access?

#### **Himanshu:**

Frequent retrieval fees on Archive class data would likely make the total cost higher than if it had stayed on a more appropriate class.

That miscalculation is exactly why understanding real access frequency matters before choosing a storage class based purely on price.

#### **Interviewer:**

Would you move data directly from Standard to Archive or step it through Nearline and Coldline first as it ages?

#### **Himanshu:**

A staged transition through Nearline and Coldline before Archive often matches gradually declining access patterns better than jumping straight to Archive.

That staged approach avoids prematurely locking data into Archive's stricter terms before access frequency has truly dropped enough.

#### **Interviewer:**

Have you had to correct a storage class choice after discovering the real access pattern did not match the assumed one?

#### **Himanshu:**

Yes a team placed frequently referenced compliance data in Coldline assuming it was rarely accessed which turned out to be incorrect.

Moving it back to a more appropriate class eliminated the unexpected retrieval fees that had been accumulating under the mismatched assignment.

That correction reinforced why validating real access patterns matters before committing data to a specific storage class.
