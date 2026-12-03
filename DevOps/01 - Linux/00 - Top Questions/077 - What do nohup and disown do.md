# What do nohup and disown do

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-do-nohup-and-disown-do

#### **Interviewer:**

What do nohup and disown do?

#### **Himanshu:**

Nohup stops a process from being killed when you close the terminal. Since it ignores the hangup signal that would normally be sent to it.

#### **Interviewer:**

And disown?

#### **Himanshu:**

Disown does something similar. But for a job that is already running.

It detaches that job from the current shell's job table. So closing the terminal will not kill it either.

#### **Interviewer:**

So what is the actual difference in when you would use each one?

#### **Himanshu:**

Nohup you decide upfront and at the moment you start the command.

Disown you use after the fact and on something already running that you forgot to wrap with nohup in the first place.

#### **Interviewer:**

Is there a modern alternative people commonly use instead of nohup and disown?

#### **Himanshu:**

Tmux or screen are pretty common now.

You start a session and run your command inside it and detach from the session and reattach to it later whenever you want.

That gives you more control than nohup or disown alone. Since you can reconnect to it interactively and see its live output and rather than just protecting it from being killed.

#### **Interviewer:**

If a process was started with nohup and where does its output go?

#### **Himanshu:**

By default and into a file called nohup.out and in whatever directory the command was launched from. Unless you explicitly redirected output somewhere else.

That is worth remembering. Since people sometimes forget where their output went and end up searching for it later without realizing nohup already captured it in a predictable default location.
