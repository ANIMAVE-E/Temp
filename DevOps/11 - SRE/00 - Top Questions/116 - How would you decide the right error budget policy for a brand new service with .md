# How would you decide the right error budget policy for a brand new service with no history

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-decide-the-right-error-budget-policy-for-a-brand-new-service-with-no-history

#### **Interviewer:**

How would you decide the right error budget policy for a brand new service with no history?

#### **Himanshu:**

Start conservative with a generous budget and loose enforcement until real production data reveals the service's actual behavior.

Tighten the policy over time as confidence grows rather than committing to a strict policy before any real data exists.

#### **Interviewer:**

Why is starting conservative better than immediately setting a strict policy modeled on a similar existing service?

#### **Himanshu:**

- A brand new service can behave very differently from an existing one despite looking similar on paper
- A strict policy applied too early risks freezing feature work over noise rather than real signal
- Conservative starting points avoid overreacting to normal early instability every new service tends to have

#### **Interviewer:**

How would you know when it is time to move from a conservative starting policy toward a stricter one?

#### **Himanshu:**

Once the service has enough production history to distinguish normal variance from a real reliability problem.

That transition point usually becomes clear after a few months of stable real world operational data.

#### **Interviewer:**

Would you involve the team building the new service in setting this initial error budget policy?

#### **Himanshu:**

Yes their firsthand understanding of the service's design and risk areas should directly shape the initial policy.

A policy set without their input risks missing important context only the building team would know.

#### **Interviewer:**

Have you set an error budget policy for a brand new service and had to adjust it once real data came in?

#### **Himanshu:**

Yes an initially loose policy for a new service was tightened after three months of stable production behavior confirmed it was ready.

That gradual tightening avoided the early friction a strict policy would have caused during the service's normal early instability.

It reinforced why patience with a new service's error budget policy pays off compared to rushing into strict enforcement.
