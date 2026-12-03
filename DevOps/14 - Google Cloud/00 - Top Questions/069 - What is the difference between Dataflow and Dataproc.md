# What is the difference between Dataflow and Dataproc

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-dataflow-and-dataproc

#### **Interviewer:**

What is the difference between Dataflow and Dataproc?

#### **Himanshu:**

Dataflow is a fully managed serverless service using Apache Beam without requiring you to manage any underlying cluster infrastructure.

Dataproc is a managed Hadoop and Spark service still requiring some cluster management even though Google handles much of the underlying provisioning.

#### **Interviewer:**

Why would a team choose Dataproc's Hadoop and Spark compatibility over Dataflow's more abstracted serverless model?

#### **Himanshu:**

- Existing Hadoop or Spark workloads can migrate to Dataproc without needing to be rewritten for a different framework
- Teams with existing Spark expertise can directly apply that knowledge without learning Apache Beam's different programming model
- That compatibility significantly reduces the migration effort compared to adopting Dataflow's different underlying framework

#### **Interviewer:**

What operational responsibility does Dataproc still require that Dataflow removes entirely?

#### **Himanshu:**

Some cluster sizing and management still exists on Dataproc even though Google manages the underlying provisioning of the machines.

Dataflow removes that responsibility entirely by abstracting away the underlying infrastructure completely from the user.

#### **Interviewer:**

Would you recommend Dataflow or Dataproc for a brand new data pipeline with no existing Hadoop or Spark dependency?

#### **Himanshu:**

Dataflow generally for a brand new pipeline given its fully managed serverless model without needing any cluster management at all.

Dataproc's value is specifically preserving Hadoop and Spark compatibility rather than being the preferred choice for greenfield development.

#### **Interviewer:**

Have you chosen between Dataflow and Dataproc for a real project based on its actual existing framework dependency?

#### **Himanshu:**

Yes an existing Spark based pipeline migrated to Dataproc without needing to be rewritten for a different processing framework.

A separate new pipeline with no existing framework dependency used Dataflow given its fully managed serverless model instead.

Both choices reflected matching the platform to the real existing dependency rather than defaulting to one option for everything.
