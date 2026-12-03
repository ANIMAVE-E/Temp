# What is the difference between a Managed and an Unmanaged Instance Group

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-a-managed-and-an-unmanaged-instance-group

#### **Interviewer:**

What is the difference between a Managed and an Unmanaged Instance Group?

#### **Himanshu:**

A Managed Instance Group maintains identical instances from a single template with automatic scaling healing and updates.

An Unmanaged Instance Group simply groups together existing dissimilar instances for load balancing purposes without any of that automation.

#### **Interviewer:**

Why would GCP offer both of these options rather than only providing the more capable Managed Instance Group?

#### **Himanshu:**

- Some scenarios need to group existing heterogeneous instances that were never created from a common template
- Unmanaged groups serve that narrow legacy or migration scenario the Managed model was never designed to address
- Most new workloads should default to Managed groups given their significantly greater automation capability

#### **Interviewer:**

What automation capability does a Managed Instance Group provide that an Unmanaged group completely lacks?

#### **Himanshu:**

Automatic healing autoscaling and rolling updates are all exclusive to Managed groups with no equivalent in Unmanaged ones.

An Unmanaged group requires manual intervention for anything beyond the basic load balancing it was designed to support.

#### **Interviewer:**

Would you recommend Unmanaged Instance Groups for any new workload being designed today?

#### **Himanshu:**

Rarely if ever since Managed groups provide meaningfully more capability for virtually any typical modern workload scenario.

Unmanaged groups today are mostly relevant for legacy migration scenarios rather than being a recommended starting point.

#### **Interviewer:**

Have you migrated a workload from an Unmanaged to a Managed Instance Group and gained real operational benefit from the automation?

#### **Himanshu:**

Yes a legacy Unmanaged group required manual replacement of any failed instance which had caused more than one prolonged outage.

Migrating to a Managed group with automatic healing eliminated that manual dependency and resolved outages far faster going forward.

That migration reflected the same operational maturity improvement that matters for any workload still relying on older less automated tooling.
