# What is the difference between the copy module and the template module

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-the-copy-module-and-the-template-module

#### **Interviewer:**

What is the actual difference between the copy module and the template module?

#### **Himanshu:**

Copy deploys a file exactly as it is with no rendering at all.

Template deploys a file after rendering its Jinja2 syntax against current variables. Producing different content per host or group if the template references anything dynamic.

#### **Interviewer:**

Why would using copy for a file that contained unrendered Jinja2 syntax cause a problem?

#### **Himanshu:**

- The literal placeholder syntax would be deployed as is rather than being replaced with an actual value
- The resulting file would contain broken or nonsensical content on the target host
- This is a common mistake when someone forgets which module a given file needs

#### **Interviewer:**

Would you recommend defaulting to template even for files that currently have no dynamic content at all?

#### **Himanshu:**

Not necessarily. Copy is simpler and slightly faster for something that truly never needs to vary.

Using template purely as a defensive habit for something that will never need rendering adds unnecessary overhead without real benefit.

#### **Interviewer:**

How would you decide which module a specific file needs when writing a new task?

#### **Himanshu:**

Asking whether the file's content needs to differ based on the target host or environment. If yes template. If static content copy.

That simple question is usually enough to make the right call without needing to overthink it for most straightforward cases.

#### **Interviewer:**

Have you caught a real bug caused by mixing up copy and template for the same file?

#### **Himanshu:**

Yes a file deployed with copy still contained raw Jinja2 placeholder syntax that had never been rendered into real values.

The resulting deployed file was broken and the service reading it failed to start correctly until we caught the mistake and switched it to template instead.

It became a good reminder to always double check which module a file with any dynamic syntax needs before deploying it. Rather than assuming copy was automatically the correct default.
