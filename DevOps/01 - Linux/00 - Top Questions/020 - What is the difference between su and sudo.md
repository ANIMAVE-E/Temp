# What is the difference between su and sudo

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-su-and-sudo

#### **Interviewer:**

What is the difference between su and sudo?

#### **Himanshu:**

Su switches you to another user entirely and usually root.

You stay in that session until you exit.

Sudo runs just one command as another user and then you are right back to yourself.

#### **Interviewer:**

Does sudo do anything else beyond just running that one command?

#### **Himanshu:**

Yes. It logs what you ran.

Su does not really do that.

Every sudo invocation gets recorded. This command. This user and at what time.

That logging is exactly why sudo is the safer default in most production setups.

#### **Interviewer:**

Why does that logging matter so much in practice?

#### **Himanshu:**

Accountability and mostly.

If something goes wrong on a server and sudo logs show exactly who ran what and when.

With su and you just see that someone was logged in as root and without a clear record of every individual action taken during that session.

That difference becomes very important during an incident investigation.

#### **Interviewer:**

Would you ever still use su despite that or avoid it entirely?

#### **Himanshu:**

I try to avoid it in normal work.

Most modern teams configure sudo with specific allowed commands per user and rather than handing out full root access through su.

That way and someone only gets exactly the access they need and every action they take is individually logged.

Su tends to show up more in older setups or in emergency recovery situations where you need a full root shell.
