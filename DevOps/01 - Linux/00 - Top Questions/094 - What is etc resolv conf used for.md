# What is etc resolv conf used for

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-etc-resolv-conf-used-for

#### **Interviewer:**

What is etc resolv.conf used for?

#### **Himanshu:**

It tells the system which DNS servers to query when resolving a hostname.

#### **Interviewer:**

Is it always safe to edit that file directly by hand?

#### **Himanshu:**

Not always and no.

On a lot of modern systems and it gets rewritten automatically by something like systemd-resolved.

So a manual edit does not always stick. Since it can get overwritten the next time that service updates it.

#### **Interviewer:**

How would you make a DNS change that persists reliably then?

#### **Himanshu:**

Configure it through whatever is managing it on that system and systemd-resolved settings or your network manager configuration and rather than editing resolv.conf directly.

Editing the file by hand is more useful as a quick and temporary test and not a permanent and reliable fix on systems where something else owns that file.

#### **Interviewer:**

How would you check whether something is managing resolv.conf automatically on a given system?

#### **Himanshu:**

A quick way is checking if resolv.conf is a symlink and rather than a normal file.

On systems using systemd-resolved and it commonly points at a file managed by that service instead of being a plain static file you can just edit freely.

Seeing that symlink is usually the clearest sign that manual edits will not persist there.
