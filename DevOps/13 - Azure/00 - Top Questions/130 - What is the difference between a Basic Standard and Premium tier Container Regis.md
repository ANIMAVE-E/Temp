# What is the difference between a Basic Standard and Premium tier Container Registry

*Azure › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-a-basic-standard-and-premium-tier-container-registry

#### **Interviewer:**

What is the difference between a Basic Standard and Premium tier Container Registry?

#### **Himanshu:**

Basic offers cost effective storage and throughput suited to development or small scale usage.

Standard offers increased storage and throughput for typical production use while Premium adds geo replication and higher performance for demanding scenarios.

#### **Interviewer:**

Why would a team choose Premium's added cost over Standard given that Standard already covers typical production needs?

#### **Himanshu:**

- Premium's geo replication feature is not available at all on the lower tiers
- Higher throughput and storage limits matter for registries serving heavy pull volume across many deployments
- That combination of features specifically suits organizations with truly demanding multi region registry needs

#### **Interviewer:**

What kind of registry usage pattern would be a poor fit for Premium given its added cost relative to Standard?

#### **Himanshu:**

A single region deployment with modest pull volume gets little value from Premium's geo replication and higher throughput ceiling.

Paying Premium's cost premium for that kind of modest usage wastes money without any real corresponding benefit.

#### **Interviewer:**

Would you recommend starting a new registry on Basic and upgrading later or starting directly on the tier matching expected scale?

#### **Himanshu:**

Starting on Basic and upgrading as real usage grows avoids unnecessary upfront cost for a registry that may never need the higher tiers.

Azure makes upgrading tiers straightforward so there is little downside to starting conservative and scaling up as real need emerges.

#### **Interviewer:**

Have you upgraded a registry's tier after real usage outgrew what the original tier could comfortably support?

#### **Himanshu:**

Yes a registry started on Basic during early development and needed to upgrade to Standard once production pull volume grew significantly.

That upgrade was a simple configuration change once the real usage pattern made clear the original tier was no longer sufficient.

It reflected letting real operational data drive the tier decision rather than guessing at the right tier from the very start.
