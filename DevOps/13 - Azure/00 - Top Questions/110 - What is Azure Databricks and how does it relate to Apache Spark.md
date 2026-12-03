# What is Azure Databricks and how does it relate to Apache Spark

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-databricks-and-how-does-it-relate-to-apache-spark

#### **Interviewer:**

What is Azure Databricks and how does it relate to Apache Spark?

#### **Himanshu:**

Azure Databricks is a managed analytics platform built on Apache Spark handling cluster management and providing collaborative notebooks.

It relates to Spark by managing the underlying Spark clusters automatically rather than requiring you to provision and tune them yourself.

#### **Interviewer:**

Why does having Spark cluster management handled automatically matter compared to running Spark yourself on raw infrastructure?

#### **Himanshu:**

- Manually provisioning and tuning Spark clusters requires deep infrastructure expertise beyond just Spark knowledge
- Databricks removes that operational burden letting teams focus on data engineering rather than cluster management
- That tradeoff significantly reduces the specialized expertise required to run Spark workloads reliably at scale

#### **Interviewer:**

What collaborative features does Databricks provide beyond just managing the underlying Spark infrastructure?

#### **Himanshu:**

Shared notebooks version control integration and collaborative development environments for data teams working together.

Those features matter significantly for teams doing iterative data exploration and collaborative development work.

#### **Interviewer:**

Would you recommend Databricks for every Spark workload or are there scenarios where raw Spark on other infrastructure makes more sense?

#### **Himanshu:**

Databricks suits most teams well though an organization with very specific infrastructure requirements might reasonably run Spark differently.

Most teams benefit from Databricks's managed experience unless a very particular customization need truly demands otherwise.

#### **Interviewer:**

Have you adopted Databricks for a team previously managing their own Spark infrastructure and seen a real operational benefit?

#### **Himanshu:**

Yes a team manually operating their own Spark clusters had suffered more than one incident from cluster configuration and scaling issues.

Migrating to Databricks removed that entire category of operational risk since the platform now handled cluster management directly.

That migration freed up significant engineering time the team then redirected toward actual data engineering work instead.
