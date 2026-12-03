# What does grep do and how is it different from find

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-does-grep-do-and-how-is-it-different-from-find

#### **Interviewer:**

Grep versus find and what is the actual split there?

#### **Himanshu:**

Grep searches inside the content of files and looking for matching text.

Find searches for the files themselves and based on things like name and size or modified date.

It does not look inside the file content at all.

#### **Interviewer:**

Can you combine them together in practice?

#### **Himanshu:**

Yes. All the time.

Find. -name star.log | xargs grep error would find the log files first and then grep through just those specific ones.

That combination is really common when you only want to search within a certain subset of files and not the entire filesystem.

#### **Interviewer:**

Would find alone or grep -r be better for searching a whole directory tree by content?

#### **Himanshu:**

Grep -r is simpler for that specific case.

It recurses and searches content in one single command and no need to combine it with anything else.

The find plus xargs combination becomes more useful when you need find's filtering first and like only files modified in the last day and before then searching inside just those.

#### **Interviewer:**

Are there any gotchas with combining find and grep like that?

#### **Himanshu:**

Yes. One common one.

If a filename has a space in it and plain xargs can split it incorrectly and treat it as two separate arguments.

The safer version uses find with -print0 and xargs with -0. This handles filenames with spaces correctly by using a null character as the separator instead of whitespace.

It is a small detail. But it has caused confusing failures for people who did not know about it.
