# How do you recover from a full root partition

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-recover-from-a-full-root-partition

#### **Interviewer:**

The root partition is completely full. What do you do?

#### **Himanshu:**

First and find what is using the space.

Usually logs or old package caches.

Du -sh var star | sort -rh is a good starting point for that investigation.

#### **Interviewer:**

What would you clear first and once you find the culprit?

#### **Himanshu:**

Old logs and the package manager's cache and are usually the safest things to clear immediately.

Remove anything obviously safe to delete first.

Once there is some breathing room and figure out why it filled up in the first place. So the same thing does not happen again.

#### **Interviewer:**

What if the system is so full that you cannot even run commands anymore?

#### **Himanshu:**

Some systems reserve a small percentage of disk space specifically for root and exactly for this kind of situation. So root can usually still perform basic cleanup even when a regular user could not.

If even that is exhausted and booting into a rescue mode to clean up from outside the normally running system becomes the fallback option.

#### **Interviewer:**

What is a longer term fix. So this does not keep happening?

#### **Himanshu:**

Set up disk usage alerts well before the situation becomes critical and not after.

Also make sure log rotation is configured properly for every service.

A lot of these incidents trace back to logrotate simply never being set up correctly for one specific service that was quietly generating a large volume of logs.

#### **Interviewer:**

Have you personally dealt with a full root partition incident before?

#### **Himanshu:**

Yes. More than once.

One memorable case was a service that had debug logging accidentally left enabled after a deploy and it filled the disk within a few hours instead of the usual weeks.

That incident is exactly why I am cautious about leaving verbose logging on longer than intended in production and why disk alerts matter so much and catching that kind of runaway growth early rather than after it has already caused an outage.
