# What is the difference between a risky change and a routine change

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-a-risky-change-and-a-routine-change

#### **Interviewer:**

What is the difference between a risky change and a routine change?

#### **Himanshu:**

A routine change is well understood low impact and has been made safely many times before by the team.

A risky change touches critical systems in a new way or carries a higher chance of unexpected impact.

#### **Interviewer:**

Why does this classification matter for how a team designs their change management process?

#### **Himanshu:**

- Treating every change as equally risky wastes time reviewing changes that pose little real danger
- Treating every change as routine misses the extra scrutiny truly risky changes need
- Matching review depth to actual risk keeps the process both fast and safe at the same time

#### **Interviewer:**

What factors would you weigh when classifying a specific change as risky versus routine?

#### **Himanshu:**

Blast radius reversibility and whether the change touches a system with a history of prior incidents.

A change that is hard to reverse quickly should almost always be treated as risky regardless of its apparent size.

#### **Interviewer:**

Could a routine change ever unexpectedly turn risky once it reaches production?

#### **Himanshu:**

Yes a change that looked routine can interact badly with something unrelated that nobody anticipated in advance.

That possibility is exactly why even routine changes deserve a basic rollback plan just in case.

#### **Interviewer:**

Have you seen a change misclassified as routine that turned out to cause real trouble?

#### **Himanshu:**

Yes a configuration update labeled routine interacted badly with a caching layer and caused a significant outage.

After that incident we tightened the classification criteria to flag any change touching shared infrastructure as risky by default.

That adjustment caught several similar changes before they could repeat the same painful mistake.
