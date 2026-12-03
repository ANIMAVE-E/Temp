# How would you enforce MFA for infrastructure access across an organization

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-enforce-mfa-for-infrastructure-access-across-an-organization

#### **Interviewer:**

How would you enforce MFA for infrastructure access across an organization?

#### **Himanshu:**

Requiring MFA at the identity provider level so every connected system inherits the requirement automatically.

That centralized enforcement avoids needing to configure MFA separately and inconsistently across each individual system.

#### **Interviewer:**

Why does enforcing MFA centrally at the identity provider matter more than configuring it per individual system?

#### **Himanshu:**

- Per system configuration risks one forgotten system left without the requirement
- Centralized enforcement applies consistently the moment a new system connects to that identity provider
- That consistency closes gaps a decentralized approach would likely leave somewhere

#### **Interviewer:**

What would you do about a legacy system unable to integrate with centralized identity and MFA enforcement?

#### **Himanshu:**

Treating it as a known exception requiring compensating controls until it can be migrated or retired properly.

Documenting that exception explicitly keeps it visible rather than becoming a silent unmonitored gap.

#### **Interviewer:**

Would you roll out mandatory MFA all at once across an entire organization or gradually?

#### **Himanshu:**

Gradually usually works better giving teams time to adjust and catching integration issues before full mandatory enforcement.

A sudden mandatory rollout risks real disruption if some teams were not adequately prepared for the change.

#### **Interviewer:**

Have you rolled out mandatory MFA across a real organization and what challenge came up during that rollout?

#### **Himanshu:**

Yes rolling out mandatory MFA revealed several legacy systems that could not integrate with our centralized identity provider.

Those systems needed compensating controls and a migration plan rather than being forced into immediate full compliance.

That gradual approach let us reach full coverage without breaking access for teams still depending on those legacy systems.
