# What is the difference between a snapshot and an image in GCP

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-a-snapshot-and-an-image-in-gcp

#### **Interviewer:**

What is the difference between a snapshot and an image in GCP?

#### **Himanshu:**

A snapshot is a point in time backup of a Persistent Disk's data used primarily for backup and disaster recovery.

An image is a bootable template containing an operating system and optionally preinstalled software used to launch new instances.

#### **Interviewer:**

Why does this distinction between backup purpose and launch template purpose matter for how each one gets used in practice?

#### **Himanshu:**

- Snapshots are typically used to restore data after loss or to create a new disk from a known good backup
- Images are specifically used to launch new instances with a consistent predefined software configuration
- Confusing the two purposes can lead to an awkward workflow using the wrong tool for a given need

#### **Interviewer:**

Could a snapshot ever be converted into something usable as an image for launching new instances?

#### **Himanshu:**

Yes you can create an image directly from a snapshot letting a backup double as the source for a new bootable template.

That flexibility means the two concepts are related but still serve distinctly different primary purposes in normal usage.

#### **Interviewer:**

Would you use snapshots for regular scheduled backups or reserve them purely for a one time disaster recovery scenario?

#### **Himanshu:**

Regular scheduled snapshots are a common and recommended practice for maintaining an ongoing backup history for critical disks.

Reserving snapshots purely for disaster scenarios would leave gaps in the backup history needed for reliable point in time recovery.

#### **Interviewer:**

Have you used a snapshot to recover from a real data loss incident on a production disk?

#### **Himanshu:**

Yes a bad deployment corrupted data on a production disk and a recent snapshot allowed a clean restore within minutes.

Without that automated snapshot schedule already in place the recovery would have taken far longer and lost far more data.

That incident is exactly why automated snapshot schedules deserve a place on every production critical disk.
