# What is AWS Config and what problem does it solve

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-aws-config-and-what-problem-does-it-solve

#### **Interviewer:**

What is AWS Config and what problem does it solve?

#### **Himanshu:**

AWS Config continuously tracks the configuration state of your resources and records how that configuration changes over time.

It solves the problem of not knowing what a resource's configuration looked like at a specific past point in time.

#### **Interviewer:**

Why does tracking configuration history matter beyond simply knowing the current state of a resource?

#### **Himanshu:**

- Debugging a regression often requires knowing exactly what configuration changed and when
- Compliance auditing needs proof that resources have consistently met required configuration standards over time
- That historical record turns a vague suspicion about a configuration drift into concrete verifiable evidence

#### **Interviewer:**

How would Config rules help enforce configuration standards across a large AWS environment?

#### **Himanshu:**

Config rules continuously evaluate resources against defined standards and flag any that drift out of compliance.

That continuous evaluation catches drift proactively rather than only discovering it during a periodic manual audit.

#### **Interviewer:**

Would you rely on Config alone for compliance or combine it with other governance tooling?

#### **Himanshu:**

Config is a strong foundation but most mature governance setups combine it with organization wide policies and automated remediation.

Detection alone from Config still needs a process for correcting drift once it has been flagged.

#### **Interviewer:**

Have you used AWS Config to identify or resolve a real configuration drift problem in production?

#### **Himanshu:**

Yes Config flagged a security group that had drifted from its intended baseline configuration without any documented change record.

Reviewing the configuration history helped trace exactly when and how that unauthorized drift had occurred.

It was a clear demonstration of why continuous configuration tracking matters beyond a one time initial audit.
