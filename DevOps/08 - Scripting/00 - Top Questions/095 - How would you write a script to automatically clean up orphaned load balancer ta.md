# How would you write a script to automatically clean up orphaned load balancer target groups

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-automatically-clean-up-orphaned-load-balancer-target-groups

#### **Interviewer:**

How would you write a script to automatically clean up orphaned load balancer target groups?

#### **Himanshu:**

Listing target groups and checking each one for actual active listener associations before considering it orphaned.

Anything with no listener attached and no registered targets gets flagged as a real candidate for cleanup.

#### **Interviewer:**

Why would you check both listener associations and registered targets rather than just one signal alone?

#### **Himanshu:**

- A unused target group might still technically be attached to a listener despite serving no real traffic
- Checking both signals together reduces the risk of falsely flagging something still in use
- Relying on just one signal alone risks missing an actual orphan or falsely flagging something legitimate

#### **Interviewer:**

Would you delete matching target groups immediately or run this in a dry run mode first?

#### **Himanshu:**

Dry run always first. Listing what would get deleted lets someone review before anything is removed permanently.

Only after that review confirms the list looks correct would the script run with deletion enabled.

#### **Interviewer:**

What would you log when a target group gets deleted for later accountability?

#### **Himanshu:**

The target group id its associated load balancer if any and the actual reason it matched the cleanup criteria.

That log gives a clear trail if anyone later asks why a specific target group no longer exists.

#### **Interviewer:**

Have you built and run this kind of target group cleanup script against a real account?

#### **Himanshu:**

Yes our account accumulated orphaned target groups left behind from decommissioned services over time.

A dry run first surfaced dozens safe to remove which we then cleaned up after review confirmed the list looked correct.

That cleanup reduced clutter in the console and removed lingering resources nobody was tracking anymore.
