# How would you write a Python script that streams output from a long running subprocess in real time

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-that-streams-output-from-a-long-running-subprocess-in-real-time

#### **Interviewer:**

How would you write a Python script that streams output from a long running subprocess in real time?

#### **Himanshu:**

Using subprocess Popen with piped output then reading line by line as the actual process produces it.

That streaming approach shows output progressively rather than waiting for the entire process to finish first.

#### **Interviewer:**

Why would you prefer streaming output rather than simply waiting and capturing everything once the process completes?

#### **Himanshu:**

- A long running process could take minutes leaving the operator with no actual visibility until it finishes
- Streaming gives real time feedback so someone can see progress or an early sign of trouble
- For a stuck or hanging process streamed output helps diagnose the issue before it times out

#### **Interviewer:**

What would you do to avoid the script blocking indefinitely if the subprocess produces no output for a long time?

#### **Himanshu:**

Setting a timeout on reads or monitoring the process separately so the script can detect a real hang.

Without that safeguard a truly stuck subprocess could leave the parent script waiting indefinitely with no actual recourse.

#### **Interviewer:**

Would you also capture the streamed output somewhere for later reference rather than only printing it live?

#### **Himanshu:**

Yes writing streamed output to a log file while also printing it live gives both real time visibility and a persistent record.

That combination means someone reviewing the run later has the actual full output even after the live session has ended.

#### **Interviewer:**

Have you built a real script streaming subprocess output and did it help during a long running operation?

#### **Himanshu:**

Yes a script running a lengthy data migration streamed its subprocess output live so we could watch its progress.

That live visibility let us catch a slow step early and investigate rather than waiting blindly for the entire process to finish.

Without that streaming we would have had no actual insight into what was happening until the whole operation completed.
