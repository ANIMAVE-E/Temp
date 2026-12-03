# What is automation's role in reducing toil

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-automations-role-in-reducing-toil

#### **Interviewer:**

What is automation's role in reducing toil?

#### **Himanshu:**

Automation converts a repeated manual task into a one time engineering investment that runs on its own after that.

It directly attacks the linear scaling problem that makes toil grow alongside the system rather than staying flat.

#### **Interviewer:**

Why should automation be treated as an investment rather than just another item on a backlog?

#### **Himanshu:**

- An investment framing forces a comparison between build cost and the ongoing toil it removes
- Backlog items without that framing often lose out to louder feature requests every sprint
- Treating it as an investment protects the time needed to build the automation properly

#### **Interviewer:**

Is automation always the right answer for every form of toil a team identifies?

#### **Himanshu:**

Not always sometimes the volume of a task is too low to justify the engineering cost of automating it.

A quick judgment call on frequency and cost should guide whether automation is worth building at all.

#### **Interviewer:**

How would you prioritize which toil to automate first when a team has limited engineering time?

#### **Himanshu:**

Rank candidates by frequency multiplied by time per occurrence and start with the highest total cost items.

That simple ranking usually surfaces the automation work with the clearest and fastest payback for the team.

#### **Interviewer:**

Have you built automation that measurably reduced a specific source of toil on a real team?

#### **Himanshu:**

Yes a script that auto rotated expiring credentials replaced a manual process that ate up a day every month.

That single script paid for the time spent building it within the very first quarter of being deployed.

It remains one of the clearest examples I have of automation directly converting toil into free engineering time.
