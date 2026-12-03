# What is the difference between Dedicated and Partner Interconnect

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-dedicated-and-partner-interconnect

#### **Interviewer:**

What is the difference between Dedicated and Partner Interconnect?

#### **Himanshu:**

Dedicated Interconnect provides a direct physical connection between your infrastructure and Google's network at a shared facility.

Partner Interconnect connects through a supported service provider useful when your infrastructure is not located at a facility offering Dedicated Interconnect.

#### **Interviewer:**

Why would an organization choose Partner Interconnect over Dedicated Interconnect despite Dedicated offering a more direct connection?

#### **Himanshu:**

- Dedicated Interconnect requires physical presence at a specific Google supported colocation facility
- Partner Interconnect works through a provider's existing network reaching organizations without that direct facility presence
- That flexibility makes Partner Interconnect accessible to organizations that Dedicated Interconnect's facility requirement would otherwise exclude

#### **Interviewer:**

What constraint would prevent an organization from using Dedicated Interconnect even if they wanted its more direct connection?

#### **Himanshu:**

Not having infrastructure physically located at one of the specific colocation facilities Dedicated Interconnect requires.

Partner Interconnect removes that constraint by routing through a provider's network instead of requiring that direct facility presence.

#### **Interviewer:**

Would you choose Partner Interconnect purely for convenience even if your organization did have access to a Dedicated Interconnect facility?

#### **Himanshu:**

Dedicated Interconnect generally offers better performance and lower cost per unit of bandwidth when that direct facility access is available.

Choosing Partner Interconnect without that constraint would trade away those benefits without a real corresponding reason to do so.

#### **Interviewer:**

Have you chosen between Dedicated and Partner Interconnect for a real organization based on their actual facility location constraints?

#### **Himanshu:**

Yes an organization's infrastructure was not located at any Google supported colocation facility ruling out Dedicated Interconnect entirely.

Partner Interconnect through a supported provider gave that organization the connectivity it needed despite lacking direct facility access.

That choice was driven directly by the organization's real physical infrastructure location rather than a general preference.
