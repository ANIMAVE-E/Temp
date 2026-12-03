# How would you trigger a Jenkins build automatically on a Git push

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-trigger-a-jenkins-build-automatically-on-a-git-push

#### **Interviewer:**

How would you trigger a Jenkins build automatically on a Git push?

#### **Himanshu:**

Configuring a webhook in your Git hosting provider that notifies Jenkins whenever a push happens.

Jenkins then automatically starts a build in response to that notification without anyone needing to manually trigger anything.

#### **Interviewer:**

What are the actual steps involved in setting this up correctly between your Git provider and Jenkins?

#### **Himanshu:**

- Configuring the webhook URL in your Git provider pointing at your Jenkins instance
- Ensuring Jenkins is reachable from your Git provider over the network
- Configuring the specific Jenkins job to respond to that incoming webhook trigger

#### **Interviewer:**

Why does Jenkins need to be reachable from your Git provider for this webhook approach to work at all?

#### **Himanshu:**

Because the webhook is an outbound call from the Git provider directly to Jenkins. If Jenkins sits behind a firewall blocking that inbound traffic the webhook would simply never arrive.

This is exactly why some teams behind restrictive networking fall back to polling instead. Since it does not require any inbound connectivity to Jenkins at all.

#### **Interviewer:**

What would you check first if a configured webhook trigger appeared to not be working?

#### **Himanshu:**

Checking the Git provider's own webhook delivery logs first to confirm whether it attempted delivery and what response it got back.

That log tells you whether the problem is on the Git provider's sending side or on Jenkins receiving and processing that notification.

#### **Interviewer:**

Have you debugged a real webhook trigger that stopped working and traced it back to its actual root cause?

#### **Himanshu:**

Yes builds stopped triggering automatically and checking our Git provider's webhook delivery log showed every attempt was failing with a connection timeout.

It turned out a recent firewall change had accidentally blocked that specific inbound traffic to our Jenkins instance.

Fixing that firewall rule resolved it immediately and reinforced why checking the webhook delivery log first is the fastest way to narrow down where a broken trigger is failing.
