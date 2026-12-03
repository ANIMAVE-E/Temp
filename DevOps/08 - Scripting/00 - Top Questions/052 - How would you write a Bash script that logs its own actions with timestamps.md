# How would you write a Bash script that logs its own actions with timestamps

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-bash-script-that-logs-its-own-actions-with-timestamps

#### **Interviewer:**

How would you write a Bash script that logs its own actions with timestamps?

#### **Himanshu:**

Writing a small logging function that prepends a timestamp before every message the script outputs.

Calling that function consistently throughout the script rather than scattering plain echo statements without any actual timestamps.

#### **Interviewer:**

Why would you want every log line to include a timestamp rather than just the message itself?

#### **Himanshu:**

- A timestamp lets someone reconstruct exactly when each step happened
- It helps correlate a script's actions with events in other systems during an investigation
- Without timestamps a log becomes much harder to use for debugging a past run

#### **Interviewer:**

Would you write logs to standard output standard error or a dedicated log file?

#### **Himanshu:**

Both standard output for interactive visibility and a dedicated log file for later actual reference make sense together.

Errors specifically belong on standard error so they can be distinguished from normal informational output.

#### **Interviewer:**

What log level distinctions would you build into that logging function?

#### **Himanshu:**

At minimum info warning and error levels so the log output can be filtered by severity later.

That distinction helps someone scanning a long log quickly find the actual important messages without reading everything.

#### **Interviewer:**

Have you built this kind of logging function for a real script and did it help during an investigation?

#### **Himanshu:**

Yes a deployment script had a logging function writing timestamped messages to both the console and a persistent log file.

During an actual investigation into a failed deployment that timestamped log let us correlate exactly which step failed and when.

Without those timestamps piecing together the actual sequence of events would have been much harder after the fact.
