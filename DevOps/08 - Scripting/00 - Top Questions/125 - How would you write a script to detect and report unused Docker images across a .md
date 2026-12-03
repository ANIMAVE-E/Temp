# How would you write a script to detect and report unused Docker images across a fleet of hosts

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-detect-and-report-unused-docker-images-across-a-fleet-of-hosts

#### **Interviewer:**

How would you write a script to detect and report unused Docker images across a fleet of hosts?

#### **Himanshu:**

Connecting to each host and listing local images then checking which ones are referenced by a running container.

Aggregating results across the entire fleet into a single report showing unused images and how much space they take.

#### **Interviewer:**

Why would you check for a running container reference rather than just an image's own age to determine if it is unused?

#### **Himanshu:**

- A recent image might still not be used by any currently running container
- An older image could still be actively used by a long running container
- Checking actual usage gives a far more accurate picture than age alone

#### **Interviewer:**

Would you connect to each host sequentially or query the entire fleet concurrently for this kind of report?

#### **Himanshu:**

Concurrently makes sense for a large fleet since each host check mostly waits on actual remote command execution.

That concurrency finishes the full fleet wide report dramatically faster than checking each host sequentially one at a time.

#### **Interviewer:**

Would you have this script automatically clean up unused images or only generate the report?

#### **Himanshu:**

Starting with report only builds trust in the tool's accuracy before ever enabling automatic cleanup.

Once confidence is established adding an opt in automated cleanup mode becomes a reasonable actual next step.

#### **Interviewer:**

Have you built and run this kind of fleet wide unused image report and did it surface meaningful savings?

#### **Himanshu:**

Yes a scheduled script scanned every host in our fleet weekly reporting unused images and their actual disk footprint.

That report surfaced significant reclaimable disk space across the fleet that nobody had been tracking before.

Reviewing and cleaning up those flagged images freed up meaningful space without any actual risk to running containers.
