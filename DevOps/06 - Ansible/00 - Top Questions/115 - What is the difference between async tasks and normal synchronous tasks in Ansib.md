# What is the difference between async tasks and normal synchronous tasks in Ansible

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-async-tasks-and-normal-synchronous-tasks-in-ansible

#### **Interviewer:**

What is the actual difference between async tasks and normal synchronous tasks in Ansible?

#### **Himanshu:**

A synchronous task blocks the play until it completes before moving on to the next task.

An async task starts and lets the play continue without waiting for it. Checking back on its actual completion status later if needed.

#### **Interviewer:**

Why would a team want a task to run this way rather than just waiting for it to finish normally?

#### **Himanshu:**

- A long running task like a large backup should not block the rest of the play unnecessarily
- Multiple long running tasks across different hosts can run concurrently rather than sequentially
- It avoids Ansible's own connection potentially timing out during a lengthy operation

#### **Interviewer:**

What are the actual two key settings that control how an async task behaves?

#### **Himanshu:**

Async defining the maximum time in seconds the task is allowed to run in the background.

Poll defining how often Ansible checks back on that task's status. Setting poll to zero means fire and forget with no automatic follow up check at all.

#### **Interviewer:**

What would happen if you set poll to zero and never explicitly checked on that async task's status afterward?

#### **Himanshu:**

The play would continue immediately without knowing whether that task succeeded or failed at all.

For anything important you would want to explicitly check its status later using the async_status module rather than truly firing and forgetting it.

#### **Interviewer:**

Have you used async tasks for a real long running operation in production?

#### **Himanshu:**

Yes a database backup task took far longer than our normal Ansible connection timeout would comfortably allow for a synchronous task.

Running it as an async task with a generous timeout and periodic polling let the play continue with other unrelated work while that backup ran safely in the background.

Checking its final status before considering the overall playbook run successful gave us the confidence that the backup had completed correctly rather than just assuming it had.
