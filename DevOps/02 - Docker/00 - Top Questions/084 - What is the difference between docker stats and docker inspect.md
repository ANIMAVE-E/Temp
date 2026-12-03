# What is the difference between docker stats and docker inspect

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-docker-stats-and-docker-inspect

#### **Interviewer:**

What is the difference between docker stats and docker inspect?

#### **Himanshu:**

Docker stats shows live continuously updating resource usage for running containers similar to top but specifically for containers.

Docker inspect shows static configuration and state at a specific point in time. It does not continuously update.

#### **Interviewer:**

When would you reach for stats specifically rather than inspect?

#### **Himanshu:**

Whenever you need to see how a container is behaving right now in real time.

Watching CPU usage climb during a load test or catching memory usage creeping upward over time.

#### **Interviewer:**

Can you walk through what the actual columns in docker stats output represent?

#### **Himanshu:**

- CPU percent shows current usage relative to the container's own available CPU allocation
- MEM USAGE shows current memory usage against the container's configured memory limit
- NET I O shows network bytes received and sent since the container started
- BLOCK I O shows disk read and write bytes since the container started

#### **Interviewer:**

Is docker stats suitable for long term monitoring or is it really more of an ad hoc in the moment tool?

#### **Himanshu:**

It is really an ad hoc interactive tool meant for a live terminal session.

For actual long term monitoring you would want metrics exported to a proper time series system with dashboards and alerting.

#### **Interviewer:**

Have you used docker stats live in the moment to catch a real problem as it was actively happening?

#### **Himanshu:**

Yes. During a load test I was watching docker stats live and saw one specific container's memory usage climbing steadily.

While every other identical replica stayed completely flat and stable the entire time.

That specific replica was handling a disproportionate share of one request type triggering an actual leak in a rarely used code path.
