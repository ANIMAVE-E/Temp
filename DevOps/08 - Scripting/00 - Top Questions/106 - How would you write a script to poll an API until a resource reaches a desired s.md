# How would you write a script to poll an API until a resource reaches a desired state

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-poll-an-api-until-a-resource-reaches-a-desired-state

#### **Interviewer:**

How would you write a script to poll an API until a resource reaches a desired state?

#### **Himanshu:**

Checking the resource's current state periodically in a loop until it matches the desired target state.

Adding a maximum timeout so the script does not poll forever if the resource never reaches that state.

#### **Interviewer:**

Why would you add a delay between poll attempts rather than checking as fast as possible in a tight loop?

#### **Himanshu:**

- Polling too aggressively could hit API rate limits unnecessarily
- A reasonable delay still catches the state change quickly enough for most practical purposes
- Tight loop polling wastes resources without providing meaningfully faster detection

#### **Interviewer:**

What would you do once the script's maximum timeout is reached without the resource reaching the desired state?

#### **Himanshu:**

Failing clearly with a message describing the actual last observed state rather than a generic timeout error.

That last observed state gives whoever investigates a starting point rather than having to check the resource from scratch.

#### **Interviewer:**

Would you use a fixed polling interval or something like exponential backoff for this kind of wait?

#### **Himanshu:**

For a typical wait a fixed reasonable interval is simple and sufficient given a bounded overall timeout.

Exponential backoff makes more sense if the expected wait time varies widely or could be very long.

#### **Interviewer:**

Have you built and used this kind of polling script and did it work reliably in practice?

#### **Himanshu:**

Yes a script polled a cloud resource's status until it reached a ready state after provisioning.

That polling with a bounded timeout let the rest of the pipeline proceed only once the resource was confirmed ready.

It once caught a resource stuck in a pending state by hitting the timeout and surfacing that last observed state clearly.
