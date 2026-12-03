# What is the difference between an EC2 instance type and an instance family

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-an-ec2-instance-type-and-an-instance-family

#### **Interviewer:**

What is the difference between an EC2 instance type and an instance family?

#### **Himanshu:**

An instance family groups instances by their intended use case like compute optimized or memory optimized workloads.

An instance type is the specific size within that family defining exact CPU memory and network specifications.

#### **Interviewer:**

Why does organizing instances into families before sizing matter for choosing the right infrastructure?

#### **Himanshu:**

- Choosing the right family first ensures the underlying hardware ratio matches the workload's actual needs
- A memory heavy workload on a compute optimized family wastes money on unused CPU capacity
- Picking family first narrows the decision before worrying about the specific size within it

#### **Interviewer:**

Could you give an example of matching a workload to the right instance family?

#### **Himanshu:**

A database heavy on memory usage fits a memory optimized family while a video encoding job fits a compute optimized one.

Matching the family to the dominant resource bottleneck avoids paying for capacity the workload will never fully use.

#### **Interviewer:**

Would you ever mix instance families within the same application's infrastructure?

#### **Himanshu:**

Yes different components of the same application often have very different resource profiles worth matching separately.

A web tier and a database tier commonly benefit from entirely different instance families within the same system.

#### **Interviewer:**

Have you switched a workload to a different instance family and seen a meaningful improvement as a result?

#### **Himanshu:**

Yes a data processing job running on general purpose instances moved to a compute optimized family and finished noticeably faster.

That same job also ended up costing less overall despite the per hour rate being similar for both families.

It was a clear demonstration of why family choice matters just as much as raw instance size.
