# What is SQL injection and how do prepared statements prevent it

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-sql-injection-and-how-do-prepared-statements-prevent-it

#### **Interviewer:**

What is SQL injection and how do prepared statements prevent it?

#### **Himanshu:**

SQL injection happens when untrusted input gets concatenated directly into a query letting an attacker alter its meaning.

Prepared statements separate the query structure from the data values so input can never change the query itself.

#### **Interviewer:**

Why does that separation between structure and data specifically close off the attack?

#### **Himanshu:**

- The database treats the input purely as a value never as executable query syntax
- An attacker embedding malicious SQL in the input just becomes a literal string with no special meaning
- That guarantee holds regardless of how creative the malicious input gets

#### **Interviewer:**

Would input validation alone be enough to prevent SQL injection without using prepared statements?

#### **Himanshu:**

Validation helps but is fragile since it depends on anticipating every possible malicious pattern correctly.

Prepared statements remove the vulnerability structurally rather than relying on catching every bad input.

#### **Interviewer:**

What would you do if you found a legacy codebase still building queries through string concatenation?

#### **Himanshu:**

Prioritizing migrating those specific queries to prepared statements given how serious this risk category is.

Even a single unconverted query leaves a real exploitable gap regardless of how many others were fixed.

#### **Interviewer:**

Have you found and fixed a real SQL injection vulnerability caused by string concatenation?

#### **Himanshu:**

Yes a legacy endpoint built its query by directly concatenating a user supplied search term.

Converting it to a prepared statement closed that vulnerability without changing any of the actual search behavior.

That fix became the template for auditing every other endpoint in that same legacy codebase afterward.
