# What is the difference between a launch template and a launch configuration

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-a-launch-template-and-a-launch-configuration

#### **Interviewer:**

What is the difference between a launch template and a launch configuration?

#### **Himanshu:**

A launch configuration is the older immutable way to define instance launch settings for an Auto Scaling Group.

A launch template is the newer more flexible option supporting versioning and a broader range of EC2 features.

#### **Interviewer:**

Why does versioning support in launch templates matter so much compared to the older launch configuration approach?

#### **Himanshu:**

- A launch configuration cannot be modified once created requiring a brand new one for any change
- Launch template versioning lets you update settings while keeping a clear history of every prior version
- That history makes rollback to a known good configuration far simpler than managing separate configuration objects

#### **Interviewer:**

What newer EC2 features does a launch template support that a launch configuration simply cannot?

#### **Himanshu:**

Features like mixed instance types and newer instance purchasing options are only available through launch templates.

Launch configurations have effectively stopped receiving support for newer EC2 capabilities as they get released.

#### **Interviewer:**

Would you recommend migrating an existing Auto Scaling Group still using a launch configuration to a launch template?

#### **Himanshu:**

Yes since launch templates are the current recommended approach and configurations are considered a legacy option now.

That migration also unlocks newer features and versioning benefits the legacy option was never designed to support.

#### **Interviewer:**

Have you migrated an Auto Scaling Group from a launch configuration to a launch template and gained real benefit from it?

#### **Himanshu:**

Yes a group stuck on an old launch configuration could not use mixed instance types for better spot capacity availability.

Migrating to a launch template unlocked that mixed instance strategy and meaningfully improved capacity reliability during spikes.

That migration is a good example of a seemingly small technical change unlocking real operational flexibility.
