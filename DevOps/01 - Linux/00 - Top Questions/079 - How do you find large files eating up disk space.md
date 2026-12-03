# How do you find large files eating up disk space

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-find-large-files-eating-up-disk-space

#### **Interviewer:**

How would you find what is eating up disk space on a server?

#### **Himanshu:**

Du -sh star slash | sort -rh and run from the root of wherever you are checking.

That shows each subdirectory's size and sorted with the biggest one first.

#### **Interviewer:**

What do you do once you have narrowed it down to the biggest directory?

#### **Himanshu:**

Keep drilling one level deeper into that biggest directory and repeating the same command.

Eventually you end up at the actual files responsible and not just a broad directory guess.

#### **Interviewer:**

What if a file is large. But deleting it does not free up any space?

#### **Himanshu:**

That almost always means a process still has it open.

Deleting the directory entry does not free the actual disk blocks until every process holding the file open closes it or gets restarted.

#### **Interviewer:**

How would you find which process is holding onto a file like that?

#### **Himanshu:**

Lsof piped through grep for deleted shows exactly that.

Files marked as deleted. But still held open by a running process.

Restarting that specific process is usually the quickest way to reclaim the space and once you know which one is holding it.

#### **Interviewer:**

If a directory contains millions of small files rather than a few large ones and would this same approach still work?

#### **Himanshu:**

It would still work. But du can get noticeably slow on directories with an enormous number of small files. Since it has to stat every single one individually.

For that specific case I would sometimes reach for something like ncdu instead. This gives an interactive and browsable view of disk usage and is often faster to navigate through a large tree than repeatedly rerunning plain du by hand.
