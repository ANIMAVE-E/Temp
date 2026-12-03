# What is mocking and why would you mock AWS API calls in unit tests

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-mocking-and-why-would-you-mock-aws-api-calls-in-unit-tests

#### **Interviewer:**

What is mocking and why would you mock AWS API calls in unit tests?

#### **Himanshu:**

Mocking replaces a real dependency like an AWS API call with a fake version returning controlled predictable responses.

It matters because calling real AWS APIs in unit tests would be slow costly and dependent on actual live infrastructure.

#### **Interviewer:**

Why would depending on live infrastructure be a problem specifically for a test suite?

#### **Himanshu:**

- Tests become slow waiting on real network calls to complete
- A flaky network or AWS outage could fail tests unrelated to the actual code being tested
- Running tests could incur real costs or accidentally affect real cloud resources

#### **Interviewer:**

What would you lose by mocking AWS calls instead of testing against the real service?

#### **Himanshu:**

Mocks only behave as accurately as however they were configured. A AWS behavior change might not be reflected.

That is why mocked unit tests get paired with a smaller set of real integration tests run less frequently against actual AWS.

#### **Interviewer:**

Would you mock every single AWS call in a test suite or only some of them?

#### **Himanshu:**

Every call in unit tests. Real calls belong specifically in the separate integration test layer rather than mixed into unit tests.

Keeping that boundary clear ensures unit tests stay fast and reliable while integration tests validate real behavior.

#### **Interviewer:**

Have you built a test suite mocking AWS calls and did it catch a bug before it reached production?

#### **Himanshu:**

Yes our resource cleanup script had its AWS calls fully mocked in unit tests covering various account states.

One test caught a bug where a filter condition was accidentally inverted and would have deleted the wrong resources entirely.

Catching that in a fast mocked unit test instead of a live run against real AWS resources prevented a real incident.
