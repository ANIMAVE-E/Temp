# How would you write a Python script to clean up old unused EBS snapshots

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-to-clean-up-old-unused-ebs-snapshots

#### **Interviewer:**

How would you write a Python script to clean up old unused EBS snapshots?

#### **Himanshu:**

Listing all snapshots owned by the account and checking each one's age against a defined retention threshold.

Any snapshot older than that threshold and not referenced by anything important gets deleted through the API.

#### **Interviewer:**

How would you determine whether a snapshot is still referenced by something important before deleting it?

#### **Himanshu:**

- Checking whether it is used as the source for an active AMI
- Checking tags for a retain flag someone might have set intentionally
- Cross referencing against any active backup policy that might still need it

#### **Interviewer:**

Would you delete matching snapshots immediately or run the script in a dry run mode first?

#### **Himanshu:**

Dry run first always. Listing what would get deleted lets someone review before anything is removed permanently.

Only after confirming that dry run output looks correct would the script run with deletion enabled.

#### **Interviewer:**

What would you log when a snapshot gets deleted for later accountability?

#### **Himanshu:**

The snapshot id its age and the actual reason it matched the cleanup criteria for that specific run.

That log gives a clear trail if someone later asks why a particular snapshot no longer exists.

#### **Interviewer:**

Have you built and run this kind of snapshot cleanup script against a real account?

#### **Himanshu:**

Yes our account accumulated years of old snapshots nobody had ever cleaned up.

I built a script with a dry run mode first which surfaced thousands of snapshots safe to remove.

After review the real cleanup run freed up meaningful storage cost that had been accumulating silently for years.
