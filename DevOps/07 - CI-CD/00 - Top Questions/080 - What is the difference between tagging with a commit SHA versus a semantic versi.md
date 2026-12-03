# What is the difference between tagging with a commit SHA versus a semantic version

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-tagging-with-a-commit-sha-versus-a-semantic-version

#### **Interviewer:**

What is the actual difference between tagging with a commit SHA versus a semantic version?

#### **Himanshu:**

A commit SHA tag gives exact precise traceability back to the specific source code commit that produced that image.

A semantic version tag gives a human friendly readable reference that communicates the actual nature of change through its major minor and patch numbers.

#### **Interviewer:**

What is the practical downside of relying purely on commit SHA tags without any semantic version alongside them?

#### **Himanshu:**

- A commit SHA is meaningless to a human without looking it up
- It gives no signal about whether a given version is a breaking change or a minor fix
- Communicating about a specific release becomes harder without a readable reference

#### **Interviewer:**

What is the practical downside of relying purely on semantic version tags without any commit SHA alongside them?

#### **Himanshu:**

You lose the precise ability to trace a specific deployed image back to its exact source code without a separate lookup step.

For deep technical investigation during an incident that precise traceability matters more than the human readability a semantic version alone provides.

#### **Interviewer:**

Why does using both tags together solve both of these downsides at once?

#### **Himanshu:**

Because both tags reference the exact same underlying image. You get human readability for everyday communication and precise traceability for deep technical investigation. Both from the exact same build.

Neither tag needs to compromise for the other's purpose since they coexist on the same image without any conflict.

#### **Interviewer:**

Have you needed both of these tag types for different real purposes on the same project?

#### **Himanshu:**

Yes our release notes and team communication referenced the semantic version tag since it was meaningful to everyone reading it.

Our incident investigation tooling and deployment automation referenced the commit SHA tag specifically for its precise traceability back to exact source code.

Having both available from the exact same underlying image meant neither audience ever had to compromise on what they needed for their specific purpose.
