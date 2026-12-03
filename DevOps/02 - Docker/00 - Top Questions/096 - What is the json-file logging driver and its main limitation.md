# What is the json-file logging driver and its main limitation

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-json-file-logging-driver-and-its-main-limitation

#### **Interviewer:**

What is the json-file logging driver and what is its main limitation?

#### **Himanshu:**

It is Docker's default logging driver writing each container's stdout and stderr output as JSON formatted log entries to a file on the host's disk.

Its main limitation is that those log files simply grow indefinitely by default with no automatic rotation or cleanup.

#### **Interviewer:**

How would you address that unbounded growth issue?

#### **Himanshu:**

Configuring log rotation options directly on the driver is the straightforward built in fix.

- Max-size sets the maximum size for a single log file before it gets rotated
- Max-file sets how many rotated log files to keep around before the oldest ones get deleted
- Together these put a hard predictable ceiling on how much disk space container logs can ever consume

#### **Interviewer:**

Beyond the disk space concern are there other real limitations of json-file worth knowing about?

#### **Himanshu:**

It is entirely local to that one specific host with no built in centralization across multiple hosts at all.

For any multi host deployment relying on json-file alone means logs are scattered with no unified way to search.

#### **Interviewer:**

What alternative logging drivers exist that address that specific centralization gap directly?

#### **Himanshu:**

Docker supports several built in alternatives shipping logs directly to systems like syslog Splunk or various cloud logging services.

The tradeoff is that if the remote destination itself becomes unreachable you can potentially lose logs during that outage window.

#### **Interviewer:**

Have you hit a real disk space problem specifically caused by unrotated json-file logs?

#### **Himanshu:**

Yes. A host ran out of disk space because one particular container had been writing enormous log volumes for weeks with no rotation configured.

Configuring max-size and max-file on that container fixed it going forward.

We also went back and audited every other container to make sure the same rotation configuration was consistently applied everywhere.
