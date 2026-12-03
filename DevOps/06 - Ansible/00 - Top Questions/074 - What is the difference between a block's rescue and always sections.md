# What is the difference between a block's rescue and always sections

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-a-blocks-rescue-and-always-sections

#### **Interviewer:**

What is the actual difference between a block's rescue and always sections?

#### **Himanshu:**

Rescue only runs if the main tasks section failed.

Always runs regardless of whether the main section succeeded or failed. Comparable to a finally block in a more traditional programming language.

#### **Interviewer:**

What are some concrete examples of the kind of logic that belongs in an always section rather than rescue?

#### **Himanshu:**

- Cleaning up a temporary resource regardless of whether the main task succeeded
- Sending a notification confirming the block's attempt completed either way
- Releasing a lock that was acquired before the main tasks began running

#### **Interviewer:**

Can a block use both rescue and always together within the same block?

#### **Himanshu:**

Yes a common pattern. Rescue handles the recovery logic specific to a failure while always handles cleanup that needs to happen regardless of outcome.

Combining both gives you a block that behaves very similarly to a full try catch finally structure from more traditional error handling patterns.

#### **Interviewer:**

Would you use always on its own without a rescue section for a cleanup only need?

#### **Himanshu:**

Yes if you only need cleanup regardless of outcome without any actual recovery logic an always section alone without rescue is perfectly reasonable.

Not every block needs recovery logic. Some just need guaranteed cleanup regardless of what happened in the main section.

#### **Interviewer:**

Have you combined rescue and always together in a real block and what did each section handle?

#### **Himanshu:**

Yes a block acquiring a distributed lock before performing a risky operation used rescue to attempt a rollback if that operation failed and always to release the lock regardless of whether the operation succeeded or failed.

Without that always section a failure in rescue itself could have left the lock held indefinitely. Something that would have blocked every future run against that same resource.

Getting that combination right meant the block was safe under every possible outcome. Not just the happy path or the one specific failure scenario we had originally anticipated.
