# What is a Jinja2 filter and give an example of when you would use one

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-jinja2-filter-and-give-an-example-of-when-you-would-use-one

#### **Interviewer:**

What is a Jinja2 filter and can you give an example of when you would use one?

#### **Himanshu:**

A function applied to a value using a pipe syntax to transform it into something else before it is used.

A common example is using the default filter to supply a fallback value when a variable is undefined.

#### **Interviewer:**

What are some other common filters teams reach for regularly in real playbooks?

#### **Himanshu:**

- Join to combine a list into a single delimited string
- To_json and from_json for converting between data formats
- Upper and lower for simple case transformations
- Select and reject for filtering a list based on a condition

#### **Interviewer:**

Can you chain multiple filters together in a single expression?

#### **Himanshu:**

Yes filters can be chained one after another. Each one receiving the output of the previous one in that chain.

This lets you build up a complex transformation step by step from simpler individual filters rather than needing one giant complicated expression.

#### **Interviewer:**

Why would using filters be preferable to writing that same transformation logic as a separate explicit task?

#### **Himanshu:**

Because a filter keeps the transformation inline and concise right where the value is used. Rather than requiring a separate task and an intermediate registered variable.

For simple transformations that inline approach is usually both more readable and more efficient than breaking it into multiple explicit steps.

#### **Interviewer:**

Have you used a chain of filters to solve a real data transformation need in a playbook?

#### **Himanshu:**

Yes we needed to take a list of server names filter out any marked for exclusion and then join the remaining ones into a single comma separated string for a configuration file.

Chaining reject and then join filters together handled that entire transformation in one single inline expression rather than needing several separate tasks with intermediate registered variables.

It made that specific piece of the template noticeably cleaner and easier to follow than the equivalent multi step procedural approach would have been.
