# How do you audit file integrity on a critical production server

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-audit-file-integrity-on-a-critical-production-server

### Interviewer: How would you audit file integrity on a critical server?

### Himanshu

A tool like AIDE takes a baseline snapshot of important files and checksums included.

Then it periodically compares the current state against that baseline.

### Interviewer: What actually happens when it finds a change?

### Himanshu

It flags it. Any unexpected change to something like a system binary gets reported immediately.

That's useful for catching tampering and not just accidental changes from a normal update.

### Interviewer: What files would you actually put under that kind of monitoring?

### Himanshu

System binaries mostly. Things in /bin and /usr/bin. Plus critical config in /etc.

You don't want to monitor everything and log files change constantly and would just create noise.

### Interviewer: How would you tell a legitimate change from actual tampering?

### Himanshu

Legitimate changes usually line up with a known update or deployment you did.

If AIDE flags something and there's no matching change on record and that's when it becomes a real investigation.

### Interviewer: Is this something you'd run continuously or on a schedule?

### Himanshu

Scheduled and usually daily via cron. Continuous monitoring is possible too but adds overhead most teams don't need for this kind of check.
