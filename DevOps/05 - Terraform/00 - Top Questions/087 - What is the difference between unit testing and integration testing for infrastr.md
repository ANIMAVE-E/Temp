# What is the difference between unit testing and integration testing for infrastructure code

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-unit-testing-and-integration-testing-for-infrastructure-code

#### **Interviewer:**

What is the actual difference between unit testing and integration testing for infrastructure code?

#### **Himanshu:**

Unit testing checks a module's logic in isolation. Things like variable validation or expression correctness without ever creating real infrastructure.

Integration testing applies real infrastructure and verifies it behaves correctly as a whole system. More expensive but more thorough.

#### **Interviewer:**

What would a unit test for a Terraform module check without touching real infrastructure at all?

#### **Himanshu:**

- Whether a module's variable validation rules correctly reject invalid input
- Whether computed local values produce the expected result for given inputs
- Whether a plan against mock or test values produces the expected resource count and structure

#### **Interviewer:**

Why would a team want both kinds of tests rather than just relying on the more thorough integration tests alone?

#### **Himanshu:**

Because unit tests are dramatically faster and cheaper to run. Catching a whole category of mistakes without needing real infrastructure or real cost at all.

Integration tests then catch the deeper class of problems that only emerge once real infrastructure exists and interacts with other real systems.

#### **Interviewer:**

Does newer Terraform tooling make unit testing easier than it used to be?

#### **Himanshu:**

Yes newer Terraform versions include a native test framework that supports mocking providers and running fast assertions without needing real infrastructure at all.

This has made unit style testing far more accessible than it used to be when Terratest style integration tests were often the only realistic testing option available.

#### **Interviewer:**

Have you adopted this combination of unit and integration testing for a real module and how did the balance work out?

#### **Himanshu:**

Yes we run fast unit tests using Terraform's native test framework on every single commit since they cost nothing and run in seconds.

Full Terratest integration tests run less frequently. Only on pull requests touching that specific module given their real cost and longer runtime.

That balance gave us fast feedback for most changes while still catching the deeper class of problems integration testing exists to catch. Without paying that full cost on every single commit.
