# How would you ship container logs to a centralized logging system

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-ship-container-logs-to-a-centralized-logging-system

#### **Interviewer:**

How would you ship container logs to a centralized logging system?

#### **Himanshu:**

There are two broad approaches. Using a Docker logging driver that ships directly to your chosen destination.

Or running a separate log collection agent alongside your containers that reads and forwards logs on their behalf.

#### **Interviewer:**

Can you walk through what the direct logging driver approach looks like?

#### **Himanshu:**

You configure the container or the whole Docker daemon to use a specific logging driver pointing directly at your chosen destination.

Logs flow straight from the container to that destination with no separate intermediate collection step needed.

#### **Interviewer:**

And what does the alternative log collection agent approach look like in comparison?

#### **Himanshu:**

- Containers keep logging normally to stdout and stderr using the standard default driver
- A separate agent runs on the host reading those local log files and forwarding their content onward
- The agent handles buffering retry logic and format transformation independently

#### **Interviewer:**

What is the actual practical tradeoff between these two approaches?

#### **Himanshu:**

A direct logging driver is simpler but can potentially lose logs if the remote destination becomes unreachable.

A separate collection agent adds one more moving piece but typically offers more robust local buffering and retry behavior.

#### **Interviewer:**

Which approach have you used in practice and what specifically drove that choice?

#### **Himanshu:**

We settled on the separate collection agent approach running on every host reading standard logs and forwarding them onward.

That choice was deliberately driven by wanting our application containers to remain completely unaware of logging infrastructure details.

It made a later backend migration nearly painless since only the agent's configuration needed to change.
