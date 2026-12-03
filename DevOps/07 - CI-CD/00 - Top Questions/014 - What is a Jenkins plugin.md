# What is a Jenkins plugin

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-jenkins-plugin

#### **Interviewer:**

What is a Jenkins plugin?

#### **Himanshu:**

An extension adding capability to Jenkins beyond its own core feature set. Things like integration with a specific version control system or a specific notification service.

Jenkins relies heavily on its plugin ecosystem. Much of its real functionality comes from plugins rather than its own bare core.

#### **Interviewer:**

Why does Jenkins rely so heavily on plugins rather than building broad functionality directly into its own core?

#### **Himanshu:**

- It keeps the core lightweight and focused
- Teams only install the specific plugins their own actual needs require
- The plugin ecosystem can evolve independently and much faster than the core itself

#### **Interviewer:**

What is the actual real risk of relying heavily on a large number of plugins for a production Jenkins system?

#### **Himanshu:**

Plugin compatibility issues becoming a real maintenance burden. Especially when upgrading Jenkins itself or upgrading one specific plugin that others depend on.

A large plugin footprint also expands your overall security surface. Each plugin is its own separate piece of code that could contain its own vulnerabilities.

#### **Interviewer:**

Would you recommend a team be deliberate about which plugins they install rather than adding them freely whenever convenient?

#### **Himanshu:**

Yes. Installing only plugins with a real clear ongoing need and periodically reviewing whether each one is still necessary keeps that maintenance burden manageable.

A large accumulated set of rarely used plugins is a common source of upgrade pain and unnecessary security exposure over time.

#### **Interviewer:**

Have you dealt with a real plugin compatibility issue that caused problems during a Jenkins upgrade?

#### **Himanshu:**

Yes upgrading Jenkins itself once broke a specific plugin our pipelines depended on since that plugin had not yet been updated for compatibility with the newer Jenkins version.

We had to hold off on that upgrade until the plugin maintainer released a compatible update. Which taught us to check plugin compatibility before attempting any future Jenkins core upgrade.

It reinforced why keeping our plugin footprint minimal and only using actively maintained plugins mattered for avoiding this exact kind of upgrade friction going forward.
