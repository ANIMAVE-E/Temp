# How do you list hidden files in a directory

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-list-hidden-files-in-a-directory

#### **Interviewer:**

How do you see hidden files inside a directory?

#### **Himanshu:**

Ls -a.

Anything starting with a dot is treated as hidden by convention.

It is not real security and it just keeps files like.bashrc out of your way during normal browsing.

#### **Interviewer:**

Is there a way to see them with more detail at the same time?

#### **Himanshu:**

Yes. Ls -la combines both.

It shows hidden files and the long listing format together in one command.

That long format gives you permissions and owner and size and modification date all in one view.

I use that combination constantly when exploring an unfamiliar directory.

#### **Interviewer:**

Why do config files usually get named with a leading dot in the first place?

#### **Himanshu:**

Mostly just convention. So they do not clutter up a normal directory listing.

You still see them fine with the -a flag and it is just hidden from the default view to reduce visual noise.

Historically this behavior started as an accident in early Unix.

A tool that was supposed to skip only the current directory and parent directory entries and dot and dot dot and ended up skipping anything starting with a dot instead.

That accidental behavior stuck around and eventually became the standard convention everyone follows today.

#### **Interviewer:**

Does this hiding rule apply to directories too and not just files?

#### **Himanshu:**

Yes. Same rule applies.

A directory starting with a dot and like.config and is hidden the same way a file would be.

This is very common in home directories.

Most applications store their settings in a dotted directory under your home folder and keeping them out of sight during a normal ls.
