# What is the difference between bin and usr bin

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-bin-and-usr-bin

#### **Interviewer:**

What is the difference between bin and usr bin?

#### **Himanshu:**

Historically and bin held the essential commands needed even if usr was not mounted yet.

Things like ls or cp and tools the system could not function without.

Usr bin held everything else and less critical software.

#### **Interviewer:**

Does that split matter much on a modern system?

#### **Himanshu:**

Barely. If at all.

On most modern distributions and bin is now just a symbolic link pointing to usr bin.

The historical reason for the split mostly does not apply anymore. Since usr is almost always available from very early in the boot process.

This change is usually called the usr merge.

#### **Interviewer:**

If the split does not matter anymore and why do both paths still exist at all?

#### **Himanshu:**

Mostly for backward compatibility.

A huge number of scripts and programs still reference bin ls or bin bash directly.

Breaking every one of those by removing the old path entirely would cause a lot of unnecessary pain.

Keeping bin as a symlink means old references still work. While the actual files only need to be maintained in one place.

It is a pretty pragmatic compromise.
