# What is an incident in SRE terminology

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-an-incident-in-sre-terminology

#### **Interviewer:**

What is an incident in SRE terminology?

#### **Himanshu:**

An incident is any event where a service is degraded or unavailable in a way that affects users or violates an SLO.

It does not need to be a full outage a partial degradation that breaches agreed reliability targets still counts.

#### **Interviewer:**

Why define incidents around SLO breaches rather than just around full service outages?

#### **Himanshu:**

- A narrow outage only definition misses slow degradations that still hurt users badly
- Tying the definition to SLOs keeps the response threshold objective rather than subjective
- It ensures a team responds consistently to any breach rather than waiting for total failure

#### **Interviewer:**

How would a team decide when a degradation is serious enough to formally declare an incident?

#### **Himanshu:**

A predefined threshold tied to the SLI crossing a set boundary should trigger the formal declaration automatically.

Removing human judgment from that initial trigger avoids delay caused by hesitation or ambiguity in the moment.

#### **Interviewer:**

Would you say declaring an incident too often creates its own problem for a team?

#### **Himanshu:**

Yes over declaring minor blips as full incidents burns out the team and dilutes the seriousness of the process.

Calibrating the threshold carefully keeps incident response meaningful rather than becoming background noise.

#### **Interviewer:**

Have you had to help a team calibrate what counted as a real incident for their service?

#### **Himanshu:**

Yes a team declared incidents for every minor latency blip and the on call rotation was exhausted within weeks.

Raising the threshold to match a real SLO breach cut the false incident count dramatically without missing real ones.

That calibration made the incident process something the team trusted instead of dreaded.
