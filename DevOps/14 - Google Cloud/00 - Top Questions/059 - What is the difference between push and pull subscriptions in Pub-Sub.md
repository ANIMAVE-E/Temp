# What is the difference between push and pull subscriptions in Pub/Sub

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-push-and-pull-subscriptions-in-pubsub

#### **Interviewer:**

What is the difference between push and pull subscriptions in Pub/Sub?

#### **Himanshu:**

A push subscription actively sends messages to an HTTP endpoint you specify as soon as they arrive.

A pull subscription requires your consumer to actively request messages from Pub/Sub at its own pace instead.

#### **Interviewer:**

Why would a team choose a pull subscription over the more immediately reactive push model?

#### **Himanshu:**

- Pull subscriptions let the consumer control its own processing pace rather than being pushed messages faster than it can handle
- They also work well for consumers not running an HTTP endpoint able to receive pushed messages
- That control matters for workloads needing to carefully manage their own processing throughput

#### **Interviewer:**

What kind of scenario would specifically favor a push subscription over the more controlled pull model?

#### **Himanshu:**

A serverless function like Cloud Functions naturally fits the push model since it is triggered directly by the incoming message.

That direct triggering avoids needing to run a separate process actively polling for new messages.

#### **Interviewer:**

Would you ever use both push and pull subscriptions on the same topic for different consumers?

#### **Himanshu:**

Yes different consumers can each choose whichever subscription type best fits their own specific processing model.

That flexibility lets each consumer independently choose the pattern matching its own actual operational needs.

#### **Interviewer:**

Have you chosen between push and pull subscriptions for a real consumer based on its actual processing model?

#### **Himanshu:**

Yes a serverless function consumer used a push subscription given how naturally that matched its event triggered execution model.

A separate long running worker process on the same topic used a pull subscription to control its own processing pace deliberately.

Both choices reflected matching the subscription type to each consumer's real operational pattern rather than defaulting to one option.
