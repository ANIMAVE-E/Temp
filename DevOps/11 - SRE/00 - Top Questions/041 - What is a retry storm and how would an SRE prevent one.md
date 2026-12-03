# What is a retry storm and how would an SRE prevent one

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-retry-storm-and-how-would-an-sre-prevent-one

#### **Interviewer:**

What is a retry storm and how would an SRE prevent one?

#### **Himanshu:**

A retry storm happens when many clients retry failed requests simultaneously multiplying load on an already struggling service.

Preventing one means adding jitter to retry timing capping retry counts and using circuit breakers to stop retries entirely when needed.

#### **Interviewer:**

Why does simultaneous retrying from many clients make an already struggling service worse instead of helping it recover?

#### **Himanshu:**

- Every retry adds load exactly when the service has the least spare capacity to absorb it
- Synchronized retries arrive in waves rather than being spread out over time
- Each failed retry wave often triggers yet another round of retries compounding the problem further

#### **Interviewer:**

Why is jitter specifically important for preventing retries from arriving in synchronized waves?

#### **Himanshu:**

Without jitter every client that failed at the same moment retries at the same interval creating a synchronized spike.

Random jitter spreads those retries out over time smoothing the load instead of concentrating it into waves.

#### **Interviewer:**

What role does a maximum retry count play in preventing a retry storm from sustaining itself?

#### **Himanshu:**

Capping retries stops clients from retrying indefinitely which would otherwise keep adding load forever during an outage.

Once the cap is hit the client should fail fast or fall back rather than continuing to hammer the struggling service.

#### **Interviewer:**

Have you seen a retry storm make an outage significantly worse than the original problem?

#### **Himanshu:**

Yes a brief network blip caused every client to retry simultaneously and the resulting storm outlasted the original blip by an hour.

Adding jitter and capped retries afterward meant future blips recovered within seconds instead of triggering a prolonged storm.

It was a clear lesson that retry logic without care can turn a minor glitch into a major incident.
