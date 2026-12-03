# How do you persist iptables rules across reboots

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-persist-iptables-rules-across-reboots

#### **Interviewer:**

Iptables rules disappear after a reboot by default and right? How do you persist them?

#### **Himanshu:**

Yes. They only live in memory unless explicitly saved somewhere.

Most distros have a package for this and like iptables-persistent on Debian based systems. This saves the current rules to a file and reloads them automatically at boot.

#### **Interviewer:**

How would you manually save the current rules yourself. If needed?

#### **Himanshu:**

Iptables-save redirected into a file and something like etc iptables rules dot v4 and is the common approach.

Then a systemd service or that persistent package and reloads that saved file automatically the next time the system boots.

#### **Interviewer:**

Is there a risk in persisting a bad rule set this way?

#### **Himanshu:**

Definitely.

If you save a rule set that accidentally locks you out of SSH and you will lose remote access again on the very next reboot. Since the same broken rules just get reapplied automatically.

I always double check connectivity carefully before saving anything permanent and exactly for this reason.

#### **Interviewer:**

How would you test a rule change safely before committing to making it permanent?

#### **Himanshu:**

Apply it live first and without saving it yet and verify things still work as expected from a separate connection if possible.

Only once that is confirmed working would I persist it.

Some people even set up a temporary cron job that automatically reverts the rules after a few minutes and as an extra safety net while testing changes remotely and in case something does go wrong before they can manually revert it themselves.
