# What is the difference between a foreground and background job

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-a-foreground-and-background-job

#### **Interviewer:**

Foreground versus background job and what is the actual difference?

#### **Himanshu:**

A foreground job holds your terminal completely.

You cannot type anything else at all until it finishes.

A background job and started with an ampersand at the end of the command and runs without blocking your terminal.

You get your prompt back immediately. While it keeps working in the background.

#### **Interviewer:**

How would you move a job to the background after it has already started in the foreground?

#### **Himanshu:**

Ctrl Z suspends it first.

Then the bg command resumes it running in the background.

That is handy when you forgot to add the ampersand at the start and you do not want to kill and restart the command.

#### **Interviewer:**

How would you bring a background job back to the foreground?

#### **Himanshu:**

Fg brings the most recently backgrounded job back to the foreground.

Fg percent 2 brings back a specific job and by its job number. If you have more than one running.

#### **Interviewer:**

How would you see a list of all the background jobs currently active in your shell?

#### **Himanshu:**

Jobs and run with no arguments and lists every job tied to your current shell session and along with its job number and current status.

That is useful when you have several things running in the background and lose track of what is still going.

#### **Interviewer:**

What happens to background jobs if you close the terminal and without doing anything else first?

#### **Himanshu:**

By default and they get a hangup signal and typically get killed along with the terminal session.

That is exactly why tools like nohup or a proper terminal multiplexer like tmux and exist and to keep a job running even after the terminal that started it is closed.
