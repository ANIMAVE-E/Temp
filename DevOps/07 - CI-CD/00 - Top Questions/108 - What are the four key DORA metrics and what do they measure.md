# What are the four key DORA metrics and what do they measure

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-are-the-four-key-dora-metrics-and-what-do-they-measure

#### **Interviewer:**

What are the four key DORA metrics and what do they measure?

#### **Himanshu:**

- Deployment frequency measuring how often a team ships to production
- Lead time for changes measuring how long a commit takes to reach production
- Change failure rate measuring what portion of deployments cause a failure
- Mean time to recovery measuring how quickly a team restores service after an incident

#### **Interviewer:**

Why would these four metrics specifically matter more than other things a team could measure?

#### **Himanshu:**

Together they capture both speed and stability rather than optimizing for one at the expense of the other.

A team could ship fast and unsafely or safely and slowly. These four metrics reveal whether a team is doing both well together.

#### **Interviewer:**

Could a team have a high deployment frequency but still be performing poorly overall?

#### **Himanshu:**

Yes if their change failure rate is high or their mean time to recovery is slow that frequency is not reflecting real quality.

That is exactly why these four metrics need to be looked at together rather than picking just one in isolation.

#### **Interviewer:**

How would you use these four metrics together to guide a real improvement effort on a team?

#### **Himanshu:**

Looking at which metric is weakest first. A high failure rate points toward testing gaps while slow recovery points toward incident response.

Improving the weakest metric first usually gives the team the most actual return before moving on to the next one.

#### **Interviewer:**

Have you used these four DORA metrics on a real team and did they reveal something surprising?

#### **Himanshu:**

Yes we started tracking all four metrics and found our deployment frequency looked healthy but our change failure rate was quite high.

That redirected our focus toward improving test coverage and rollout safety rather than chasing even faster deployment frequency.

Within a few months our change failure rate dropped and our overall delivery performance improved as a result.
