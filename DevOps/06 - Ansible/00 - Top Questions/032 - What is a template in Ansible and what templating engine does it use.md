# What is a template in Ansible and what templating engine does it use

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-template-in-ansible-and-what-templating-engine-does-it-use

#### **Interviewer:**

What is a template in Ansible and what templating engine does it use?

#### **Himanshu:**

A file containing placeholder syntax that gets rendered with actual variable values before being deployed to a target host.

Ansible uses Jinja2 as its templating engine for this. The same engine used throughout Ansible's own expression syntax more broadly.

#### **Interviewer:**

What kinds of files would benefit from being deployed as a template rather than a plain static file?

#### **Himanshu:**

- Configuration files that need to include a host specific value like an IP address
- Files needing conditional sections depending on the target environment
- Anything that needs to differ per host or group rather than being identical everywhere

#### **Interviewer:**

Does the module responsible for deploying templates behave differently from a module deploying a plain static file?

#### **Himanshu:**

Yes the template module renders the file's Jinja2 syntax against current variables before deploying it. A plain copy module deploys the file completely unchanged.

Using template for something with no actual dynamic content would just be unnecessary overhead since there is nothing for it to render differently.

#### **Interviewer:**

Why does Ansible use the same Jinja2 engine for both templates and its own inline expressions?

#### **Himanshu:**

Because it gives you one consistent syntax to learn and use throughout your entire playbook. Not a separate templating language just for files.

That consistency reduces the learning curve since the same filters and expression syntax work identically whether you are inside a template file or an inline task argument.

#### **Interviewer:**

Have you used a template to deploy a dynamic configuration file for a real service?

#### **Himanshu:**

Yes we templated an nginx configuration file that needed to include the correct upstream server addresses which varied per environment.

Using Jinja2 loops within that template let us generate the correct upstream block automatically from our inventory variables rather than maintaining separate hardcoded configuration files for each environment.

That single templated file replaced what had previously been several nearly identical hand maintained configuration files. Reducing the risk of them quietly drifting apart from each other over time.
