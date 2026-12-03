# How would you write a script that calls the Docker CLI to automate container cleanup

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-that-calls-the-docker-cli-to-automate-container-cleanup

#### **Interviewer:**

How would you write a script that calls the Docker CLI to automate container cleanup?

#### **Himanshu:**

Listing stopped containers and unused images through the Docker CLI then removing anything matching the cleanup criteria.

Filtering by age or a specific label so the script only removes what is safe to clean up.

#### **Interviewer:**

Why would you filter by age or label rather than removing every single stopped container immediately?

#### **Himanshu:**

- A recently stopped container might still be needed for debugging
- Removing everything blindly risks deleting something someone still cares about
- Filtering by age or label targets only what is safe to remove

#### **Interviewer:**

Would you run this cleanup script automatically on a schedule or only manually when disk space becomes an issue?

#### **Himanshu:**

Running it on a schedule proactively prevents disk space from ever becoming a real problem in the first place.

A scheduled run paired with a dry run option lets the team trust the automation while still allowing manual review when needed.

#### **Interviewer:**

What would you log when the cleanup script removes a container or image?

#### **Himanshu:**

The container or image id its age and the actual criteria that matched it for removal.

That log gives a clear trail if anyone later asks why a specific container no longer exists.

#### **Interviewer:**

Have you built and run this kind of Docker cleanup script against a real system?

#### **Himanshu:**

Yes a build server accumulated stopped containers and dangling images faster than anyone was manually cleaning them up.

I built a scheduled cleanup script filtering by age which kept disk usage stable without any manual intervention needed.

That automation freed up significant disk space that had previously been silently accumulating unused Docker artifacts.
