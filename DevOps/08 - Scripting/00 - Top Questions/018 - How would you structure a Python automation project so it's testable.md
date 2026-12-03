# How would you structure a Python automation project so it's testable

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-structure-a-python-automation-project-so-its-testable

#### **Interviewer:**

How would you structure a Python automation project so it is testable?

#### **Himanshu:**

Separating business logic into functions that take inputs and return outputs rather than mixing logic directly with API calls.

That separation lets tests exercise the logic itself without needing to hit a real API or cloud service.

#### **Interviewer:**

Why would mixing logic directly with API calls make a script harder to test?

#### **Himanshu:**

- A test calling that mixed function would also trigger a real API call as a side effect
- That makes tests slow unreliable and dependent on external systems being available
- Separated logic can be tested purely in memory without any actual network dependency

#### **Interviewer:**

What would a testable structure look like for a script calling AWS through Boto3?

#### **Himanshu:**

A thin layer wrapping Boto3 calls plus separate functions containing the actual decision logic operating on plain data.

Tests exercise that decision logic directly passing in sample data rather than calling AWS at all.

#### **Interviewer:**

Would you still test the thin Boto3 wrapping layer itself or leave it untested?

#### **Himanshu:**

That thin layer gets covered through mocking tools like moto rather than unit testing it as pure logic.

The goal is confidence the wrapper calls the right API correctly without needing real AWS credentials during tests.

#### **Interviewer:**

Have you restructured a real automation script specifically to make it testable and did it help catch bugs?

#### **Himanshu:**

Yes an early script mixed decision logic directly with Boto3 calls making it essentially impossible to unit test.

Separating the actual logic out let me write real tests that caught an edge case bug before it ever reached production.

That refactor became the standard pattern for every automation script the team wrote going forward after that.
