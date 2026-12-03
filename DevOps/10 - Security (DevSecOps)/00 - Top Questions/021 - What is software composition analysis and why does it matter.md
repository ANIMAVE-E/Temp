# What is software composition analysis and why does it matter

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-software-composition-analysis-and-why-does-it-matter

#### **Interviewer:**

What is software composition analysis and why does it matter?

#### **Himanshu:**

It inventories every open source dependency a project uses and checks each one against known vulnerability databases.

It matters because most modern applications are built mostly from third party code rather than original code.

#### **Interviewer:**

Why would that heavy reliance on third party code make composition analysis so important?

#### **Himanshu:**

- A vulnerability in a widely used dependency can affect thousands of unrelated projects at once
- Most teams have far less visibility into their dependencies than into their own code
- That blind spot is exactly what composition analysis is built to close

#### **Interviewer:**

Would this analysis stop at direct dependencies or go deeper?

#### **Himanshu:**

A thorough tool traces transitive dependencies too since those often outnumber the direct ones by a wide margin.

A vulnerability three layers deep in a transitive dependency is just as real a risk as one in a direct one.

#### **Interviewer:**

What would you do once composition analysis flagged a vulnerable dependency with no available update?

#### **Himanshu:**

Evaluating whether to fork and patch it temporarily switch to an alternative or accept the risk with documentation.

Silently ignoring the finding is the one option that should never be on the table.

#### **Interviewer:**

Have you used software composition analysis to catch a real risky dependency?

#### **Himanshu:**

Yes a scan revealed a transitive dependency several layers deep carrying a known critical vulnerability.

Nobody on the team had even known that dependency existed until the analysis surfaced it.

Updating the direct dependency that pulled it in resolved the issue without needing any code changes of our own.
