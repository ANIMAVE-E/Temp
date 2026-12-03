# How would you write a Python script to parse and summarize application log files

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-to-parse-and-summarize-application-log-files

#### **Interviewer:**

How would you write a Python script to parse and summarize application log files?

#### **Himanshu:**

Reading the log line by line extracting structured fields like timestamp level and message through parsing or regex.

Aggregating those extracted fields into counts or summaries like error frequency per hour for the actual report.

#### **Interviewer:**

Why would you process the log line by line rather than loading the entire file into memory at once?

#### **Himanshu:**

- Application logs can grow large enough that loading everything at once wastes real memory
- Line by line processing keeps memory usage constant regardless of actual file size
- It also lets the script start producing output before the whole file finishes reading

#### **Interviewer:**

What would you do if the log format varied across different lines or services?

#### **Himanshu:**

Writing flexible parsing logic that falls back gracefully rather than crashing on a line not matching the expected format.

Logging any unparseable lines separately so they can be reviewed rather than silently dropped from the summary.

#### **Interviewer:**

Would you build this summarization logic yourself or reach for an existing log parsing library?

#### **Himanshu:**

For simple formats writing the parsing myself keeps things lightweight without an extra dependency.

For complex or varied formats an existing library often handles edge cases better than a hand rolled parser would.

#### **Interviewer:**

Have you written a real log summarization script and what did it help the team catch?

#### **Himanshu:**

Yes I wrote a script summarizing error rates per hour across a service's logs during an investigation.

That summary revealed error spikes correlating precisely with deployment times which pointed us toward the actual root cause.

Without that summarized view manually scanning the raw logs would have taken far longer to spot that pattern.
