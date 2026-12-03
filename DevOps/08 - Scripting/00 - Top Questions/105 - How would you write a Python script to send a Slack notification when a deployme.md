# How would you write a Python script to send a Slack notification when a deployment completes

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-to-send-a-slack-notification-when-a-deployment-completes

#### **Interviewer:**

How would you write a Python script to send a Slack notification when a deployment completes?

#### **Himanshu:**

Calling Slack's incoming webhook API with a formatted message once the deployment step finishes.

Including key details like the service name version and actual deployment result in the notification message.

#### **Interviewer:**

Why would you include specific details rather than a simple generic deployment complete message?

#### **Himanshu:**

- A generic message gives the team no actual context about what happened
- Specific details like version let someone quickly confirm exactly what shipped
- That context saves someone from having to go dig through the pipeline logs separately

#### **Interviewer:**

Would you send a notification for both successful and failed deployments or only for failures?

#### **Himanshu:**

Sending both keeps the team informed of normal activity while still highlighting failures that need attention.

I would format failure notifications more prominently so they stand out from routine successful deployment messages.

#### **Interviewer:**

What would you do if the Slack notification call itself failed to send?

#### **Himanshu:**

Logging that failure separately without letting it block or fail the deployment pipeline itself.

A notification failure should never cause the underlying deployment to be treated as failed just because Slack was unreachable.

#### **Interviewer:**

Have you built this kind of deployment notification script and did it improve team visibility?

#### **Himanshu:**

Yes a script posted to a dedicated Slack channel with the service version and result whenever a deployment completed.

That visibility kept the whole team aware of what was shipping without anyone needing to manually check the pipeline.

It also helped during incidents since we could quickly see what had deployed recently around the time of an issue.
