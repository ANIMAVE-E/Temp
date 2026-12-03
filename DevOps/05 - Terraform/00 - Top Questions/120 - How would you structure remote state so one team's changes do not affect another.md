# How would you structure remote state so one team's changes do not affect another's blast radius

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-structure-remote-state-so-one-teams-changes-do-not-affect-anothers-blast-radius

#### **Interviewer:**

How would you structure remote state so one team's changes never affect another team's blast radius?

#### **Himanshu:**

Giving each team or each logical grouping of infrastructure its own separate state file rather than sharing one large state across everyone.

Cross team dependencies then get expressed through data sources reading each other's outputs rather than sharing the same underlying state directly.

#### **Interviewer:**

What would go wrong if two teams shared the exact same state file for their separate infrastructure?

#### **Himanshu:**

- A mistake in one team's apply could directly affect the other team's resources tracked in that same shared state
- State locking would block one team's apply while the other team's apply was in progress even for unrelated changes
- Access control becomes much harder since both teams would need access to the exact same state file

#### **Interviewer:**

How would a team reference another team's resources safely once each team has its own separate state?

#### **Himanshu:**

Through a remote state data source reading specific outputs the other team has explicitly exposed for that purpose.

This keeps a clean explicit boundary. Only the values a team deliberately chooses to expose as outputs become visible to other teams' configurations.

#### **Interviewer:**

Does this separation add real coordination overhead compared to one team simply managing everything in a single shared configuration?

#### **Himanshu:**

Yes some coordination overhead exists. Teams need to agree on stable output contracts rather than reaching directly into each other's internal resource details.

That overhead is a real and worthwhile tradeoff for the safety and independence it provides once an organization has grown past a single small team managing everything together.

#### **Interviewer:**

Have you restructured a real organization's Terraform setup around this kind of team based state separation?

#### **Himanshu:**

Yes as our organization grew from one team to several we split what had been one large shared state into separate state per team. Connected through explicit remote state data sources for anything cross team.

That restructuring directly reduced the blast radius of any single team's mistakes and let each team apply changes independently without waiting on or risking another team's unrelated infrastructure.

It was necessary groundwork once we outgrew the scale where one shared state and one small team managing everything together still made practical sense.
