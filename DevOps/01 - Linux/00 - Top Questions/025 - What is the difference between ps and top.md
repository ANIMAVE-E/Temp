# What is the difference between ps and top

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-ps-and-top

#### **Interviewer:**

Ps versus top and what is the actual difference?

#### **Himanshu:**

Ps gives you a one time snapshot.

You run it and you get output and that is it.

Top refreshes live and updating every couple of seconds right in your terminal.

#### **Interviewer:**

So when would you pick one over the other?

#### **Himanshu:**

If I am actively debugging high CPU usage right now and I reach for top.

Watching the numbers change in real time helps you see which process is the culprit as it happens.

If I just need a quick list for a script or to pipe into another command and ps is faster and much easier to work with programmatically.

#### **Interviewer:**

Can top do anything beyond just displaying numbers?

#### **Himanshu:**

Yes. It is interactive.

You can sort by different columns while it is running and memory or CPU for example.

You can also kill a process directly from inside top and without switching to another terminal to run kill separately.

That makes it useful for live troubleshooting and not just for viewing.

#### **Interviewer:**

Are there any modern alternatives to top worth knowing about?

#### **Himanshu:**

Yes. Htop is a popular one.

It gives a nicer visual layout and with color coded bars for CPU and memory per core.

It also makes searching for and killing a specific process a lot easier than the default top interface.

Functionally it does the same core job and it is mostly a friendlier experience on top of the same underlying data.
