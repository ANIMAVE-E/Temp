# How do you view logs of a running container

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-do-you-view-logs-of-a-running-container

#### **Interviewer:**

How do you view the logs of a running container?

#### **Himanshu:**

Docker logs followed by the container name or ID shows the accumulated stdout and stderr output.

The container has produced this since it started.

Adding -f follows the logs live similar to tail -f on a regular file.

#### **Interviewer:**

Where does docker logs get that output from? Is it reading application log files directly?

#### **Himanshu:**

No. It comes from whatever the container's main process writes to stdout and stderr specifically.

Captured by Docker's logging driver not from any log file the application might separately write inside the container.

This is exactly why the standard container logging practice is to have applications log to stdout and stderr directly.

So Docker's own logging mechanism can capture and expose it through docker logs.

#### **Interviewer:**

What if an application insists on writing to a log file instead of stdout? Does docker logs just show nothing useful then?

#### **Himanshu:**

Correct. Docker logs would show little or nothing relevant in that case.

It only captures the process's stdout and stderr streams not arbitrary files written inside the container's filesystem.

The usual fix is either changing the application's logging configuration to write to stdout.

Or symlinking its log file to stdout as a workaround when changing the actual application config is not practical.

#### **Interviewer:**

What useful options does docker logs support beyond just -f for following?

#### **Himanshu:**

- --tail N shows only the last N lines useful when the full log history is very large
- --since shows logs after a specific timestamp useful for narrowing to a specific incident window
- --timestamps prefixes each log line with its actual timestamp useful for correlating with other systems

Combining --since with --tail is a common pattern when investigating something that happened at a known specific time.

#### **Interviewer:**

Have you relied on docker logs to debug something in production and did any of these specific options matter?

#### **Himanshu:**

Yes. An incident happened at a known time.

Docker logs --since with a timestamp right before the incident combined with -f to keep watching live let me see exactly what the application was doing right as things started going wrong.

Without --since I would have had to scroll through a much longer history manually.

That option alone probably saved several minutes during an active incident when every minute mattered.
