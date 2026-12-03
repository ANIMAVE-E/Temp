# Ansible

Architecture, inventories, playbooks, modules, roles, handlers, vault and templating.

Group: Automation & Delivery

## 01. Ansible Fundamentals

- [What is Ansible?](01%20-%20Ansible%20Fundamentals/01%20-%20What%20is%20Ansible-.md)
- [Why Ansible?](01%20-%20Ansible%20Fundamentals/02%20-%20Why%20Ansible-.md)
- [Configuration Management](01%20-%20Ansible%20Fundamentals/03%20-%20Configuration%20Management.md)
- [Infrastructure Automation](01%20-%20Ansible%20Fundamentals/04%20-%20Infrastructure%20Automation.md)
- [Agentless Architecture](01%20-%20Ansible%20Fundamentals/05%20-%20Agentless%20Architecture.md)
- [Push vs Pull Configuration Management](01%20-%20Ansible%20Fundamentals/06%20-%20Push%20vs%20Pull%20Configuration%20Management.md)
- [Ansible Use Cases](01%20-%20Ansible%20Fundamentals/07%20-%20Ansible%20Use%20Cases.md)
- [Ansible Workflow](01%20-%20Ansible%20Fundamentals/08%20-%20Ansible%20Workflow.md)
- [Ansible Architecture](01%20-%20Ansible%20Fundamentals/09%20-%20Ansible%20Architecture.md)
- [Ansible vs Terraform](01%20-%20Ansible%20Fundamentals/10%20-%20Ansible%20vs%20Terraform.md)
- [Ansible vs Puppet](01%20-%20Ansible%20Fundamentals/11%20-%20Ansible%20vs%20Puppet.md)
- [Ansible vs Chef](01%20-%20Ansible%20Fundamentals/12%20-%20Ansible%20vs%20Chef.md)

## 02. Ansible Architecture

- [Control Node](02%20-%20Ansible%20Architecture/01%20-%20Control%20Node.md)
- [Managed Nodes](02%20-%20Ansible%20Architecture/02%20-%20Managed%20Nodes.md)
- [Inventory](02%20-%20Ansible%20Architecture/03%20-%20Inventory.md)
- [SSH Communication](02%20-%20Ansible%20Architecture/04%20-%20SSH%20Communication.md)
- [Modules](02%20-%20Ansible%20Architecture/05%20-%20Modules.md)
- [Plugins](02%20-%20Ansible%20Architecture/06%20-%20Plugins.md)
- [Collections](02%20-%20Ansible%20Architecture/07%20-%20Collections.md)
- [Facts](02%20-%20Ansible%20Architecture/08%20-%20Facts.md)
- [Configuration File (ansible.cfg)](02%20-%20Ansible%20Architecture/09%20-%20Configuration%20File%20(ansible.cfg).md)

## 03. Inventory

- [Static Inventory](03%20-%20Inventory/01%20-%20Static%20Inventory.md)
- [Dynamic Inventory (Concept)](03%20-%20Inventory/02%20-%20Dynamic%20Inventory%20(Concept).md)
- [INI Inventory](03%20-%20Inventory/03%20-%20INI%20Inventory.md)
- [YAML Inventory](03%20-%20Inventory/04%20-%20YAML%20Inventory.md)
- [Host Groups](03%20-%20Inventory/05%20-%20Host%20Groups.md)
- [Child Groups](03%20-%20Inventory/06%20-%20Child%20Groups.md)
- [Group Variables](03%20-%20Inventory/07%20-%20Group%20Variables.md)
- [Host Variables](03%20-%20Inventory/08%20-%20Host%20Variables.md)
- [Inventory Variables](03%20-%20Inventory/09%20-%20Inventory%20Variables.md)

## 04. Ad-Hoc Commands

- [Ping Hosts](04%20-%20Ad-Hoc%20Commands/01%20-%20Ping%20Hosts.md)
- [Execute Shell Commands](04%20-%20Ad-Hoc%20Commands/02%20-%20Execute%20Shell%20Commands.md)
- [Copy Files](04%20-%20Ad-Hoc%20Commands/03%20-%20Copy%20Files.md)
- [Create Directories](04%20-%20Ad-Hoc%20Commands/04%20-%20Create%20Directories.md)
- [Install Packages](04%20-%20Ad-Hoc%20Commands/05%20-%20Install%20Packages.md)
- [Manage Services](04%20-%20Ad-Hoc%20Commands/06%20-%20Manage%20Services.md)
- [Reboot Systems](04%20-%20Ad-Hoc%20Commands/07%20-%20Reboot%20Systems.md)
- [Gather Facts](04%20-%20Ad-Hoc%20Commands/08%20-%20Gather%20Facts.md)
- [Common Ansible CLI Commands](04%20-%20Ad-Hoc%20Commands/09%20-%20Common%20Ansible%20CLI%20Commands.md)

## 05. Playbooks

- [What is a Playbook?](05%20-%20Playbooks/01%20-%20What%20is%20a%20Playbook-.md)
- [YAML Syntax](05%20-%20Playbooks/02%20-%20YAML%20Syntax.md)
- [Plays](05%20-%20Playbooks/03%20-%20Plays.md)
- [Tasks](05%20-%20Playbooks/04%20-%20Tasks.md)
- [Hosts](05%20-%20Playbooks/05%20-%20Hosts.md)
- [Variables](05%20-%20Playbooks/06%20-%20Variables.md)
- [Handlers](05%20-%20Playbooks/07%20-%20Handlers.md)
- [Become](05%20-%20Playbooks/08%20-%20Become.md)
- [Tags](05%20-%20Playbooks/09%20-%20Tags.md)

## 06. Modules

- [command](06%20-%20Modules/01%20-%20command.md)
- [shell](06%20-%20Modules/02%20-%20shell.md)
- [copy](06%20-%20Modules/03%20-%20copy.md)
- [file](06%20-%20Modules/04%20-%20file.md)
- [template](06%20-%20Modules/05%20-%20template.md)
- [service](06%20-%20Modules/06%20-%20service.md)
- [package](06%20-%20Modules/07%20-%20package.md)
- [apt](06%20-%20Modules/08%20-%20apt.md)
- [yum](06%20-%20Modules/09%20-%20yum.md)
- [dnf](06%20-%20Modules/10%20-%20dnf.md)
- [user](06%20-%20Modules/11%20-%20user.md)
- [group](06%20-%20Modules/12%20-%20group.md)
- [git](06%20-%20Modules/13%20-%20git.md)
- [cron](06%20-%20Modules/14%20-%20cron.md)
- [lineinfile](06%20-%20Modules/15%20-%20lineinfile.md)
- [blockinfile](06%20-%20Modules/16%20-%20blockinfile.md)
- [replace](06%20-%20Modules/17%20-%20replace.md)
- [stat](06%20-%20Modules/18%20-%20stat.md)
- [debug](06%20-%20Modules/19%20-%20debug.md)
- [setup](06%20-%20Modules/20%20-%20setup.md)

## 07. Variables

- [Playbook Variables](07%20-%20Variables/01%20-%20Playbook%20Variables.md)
- [Registered Variables](07%20-%20Variables/02%20-%20Registered%20Variables.md)
- [Variable Precedence](07%20-%20Variables/03%20-%20Variable%20Precedence.md)
- [Prompt Variables](07%20-%20Variables/04%20-%20Prompt%20Variables.md)
- [Extra Variables (-e)](07%20-%20Variables/05%20-%20Extra%20Variables%20(-e).md)
- [Default Variables](07%20-%20Variables/06%20-%20Default%20Variables.md)

## 08. Conditionals & Loops

- [when](08%20-%20Conditionals%20&%20Loops/01%20-%20when.md)
- [Loop](08%20-%20Conditionals%20&%20Loops/02%20-%20Loop.md)
- [loop_control](08%20-%20Conditionals%20&%20Loops/03%20-%20loop_control.md)
- [with_items (Concept)](08%20-%20Conditionals%20&%20Loops/04%20-%20with_items%20(Concept).md)
- [until](08%20-%20Conditionals%20&%20Loops/05%20-%20until.md)
- [retries](08%20-%20Conditionals%20&%20Loops/06%20-%20retries.md)
- [failed_when](08%20-%20Conditionals%20&%20Loops/07%20-%20failed_when.md)
- [changed_when](08%20-%20Conditionals%20&%20Loops/08%20-%20changed_when.md)

## 09. Templates

- [Jinja2 Basics](09%20-%20Templates/01%20-%20Jinja2%20Basics.md)
- [Filters](09%20-%20Templates/02%20-%20Filters.md)
- [Loops](09%20-%20Templates/03%20-%20Loops.md)
- [Conditions](09%20-%20Templates/04%20-%20Conditions.md)
- [Template Module](09%20-%20Templates/05%20-%20Template%20Module.md)
- [Configuration File Generation](09%20-%20Templates/06%20-%20Configuration%20File%20Generation.md)

## 10. Roles

- [What is a Role?](10%20-%20Roles/01%20-%20What%20is%20a%20Role-.md)
- [Role Structure](10%20-%20Roles/02%20-%20Role%20Structure.md)
- [Defaults](10%20-%20Roles/03%20-%20Defaults.md)
- [Vars](10%20-%20Roles/04%20-%20Vars.md)
- [Templates](10%20-%20Roles/05%20-%20Templates.md)
- [Files](10%20-%20Roles/06%20-%20Files.md)
- [Meta](10%20-%20Roles/07%20-%20Meta.md)
- [Role Dependencies](10%20-%20Roles/08%20-%20Role%20Dependencies.md)
- [Galaxy Roles (Concept)](10%20-%20Roles/09%20-%20Galaxy%20Roles%20(Concept).md)

## 11. Handlers

- [What are Handlers?](11%20-%20Handlers/01%20-%20What%20are%20Handlers-.md)
- [notify](11%20-%20Handlers/02%20-%20notify.md)
- [Trigger Conditions](11%20-%20Handlers/03%20-%20Trigger%20Conditions.md)
- [Restart Services](11%20-%20Handlers/04%20-%20Restart%20Services.md)
- [Multiple Notifications](11%20-%20Handlers/05%20-%20Multiple%20Notifications.md)

## 12. Facts

- [setup Module](12%20-%20Facts/01%20-%20setup%20Module.md)
- [Custom Facts (Concept)](12%20-%20Facts/02%20-%20Custom%20Facts%20(Concept).md)
- [Using Facts in Playbooks](12%20-%20Facts/03%20-%20Using%20Facts%20in%20Playbooks.md)

## 13. Ansible Vault

- [What is Vault?](13%20-%20Ansible%20Vault/01%20-%20What%20is%20Vault-.md)
- [Encrypt Files](13%20-%20Ansible%20Vault/02%20-%20Encrypt%20Files.md)
- [Encrypt Variables](13%20-%20Ansible%20Vault/03%20-%20Encrypt%20Variables.md)
- [Decrypt Files](13%20-%20Ansible%20Vault/04%20-%20Decrypt%20Files.md)
- [Vault Password](13%20-%20Ansible%20Vault/05%20-%20Vault%20Password.md)
- [Secrets Management](13%20-%20Ansible%20Vault/06%20-%20Secrets%20Management.md)

## 14. Error Handling

- [ignore_errors](14%20-%20Error%20Handling/01%20-%20ignore_errors.md)
- [block](14%20-%20Error%20Handling/02%20-%20block.md)
- [rescue](14%20-%20Error%20Handling/03%20-%20rescue.md)
- [always](14%20-%20Error%20Handling/04%20-%20always.md)
- [Retry Mechanism](14%20-%20Error%20Handling/05%20-%20Retry%20Mechanism.md)

## 15. Best Practices

- [Idempotency](15%20-%20Best%20Practices/01%20-%20Idempotency.md)
- [Project Structure](15%20-%20Best%20Practices/02%20-%20Project%20Structure.md)
- [Role Reusability](15%20-%20Best%20Practices/03%20-%20Role%20Reusability.md)
- [Naming Conventions](15%20-%20Best%20Practices/04%20-%20Naming%20Conventions.md)
- [Variable Organization](15%20-%20Best%20Practices/05%20-%20Variable%20Organization.md)
- [Inventory Organization](15%20-%20Best%20Practices/06%20-%20Inventory%20Organization.md)
- [Code Readability](15%20-%20Best%20Practices/07%20-%20Code%20Readability.md)

## 16. Ansible with AWS (Concept)

- [Provision EC2 (Concept)](16%20-%20Ansible%20with%20AWS%20(Concept)/01%20-%20Provision%20EC2%20(Concept).md)
- [Configure EC2](16%20-%20Ansible%20with%20AWS%20(Concept)/02%20-%20Configure%20EC2.md)
- [Deploy Applications](16%20-%20Ansible%20with%20AWS%20(Concept)/03%20-%20Deploy%20Applications.md)
- [Manage Security Groups (Concept)](16%20-%20Ansible%20with%20AWS%20(Concept)/04%20-%20Manage%20Security%20Groups%20(Concept).md)

## 17. CI/CD Integration

- [Jenkins Integration](17%20-%20CI-CD%20Integration/01%20-%20Jenkins%20Integration.md)
- [GitHub Actions](17%20-%20CI-CD%20Integration/02%20-%20GitHub%20Actions.md)
- [GitLab CI](17%20-%20CI-CD%20Integration/03%20-%20GitLab%20CI.md)
- [Running Playbooks in Pipelines](17%20-%20CI-CD%20Integration/04%20-%20Running%20Playbooks%20in%20Pipelines.md)
- [Deployment Automation](17%20-%20CI-CD%20Integration/05%20-%20Deployment%20Automation.md)

## 18. Troubleshooting

- [Verbose Mode (-v, -vv, -vvv)](18%20-%20Troubleshooting/01%20-%20Verbose%20Mode%20(-v,%20-vv,%20-vvv).md)
- [Debug Module](18%20-%20Troubleshooting/02%20-%20Debug%20Module.md)
- [Inventory Issues](18%20-%20Troubleshooting/03%20-%20Inventory%20Issues.md)
- [SSH Problems](18%20-%20Troubleshooting/04%20-%20SSH%20Problems.md)
- [Permission Errors](18%20-%20Troubleshooting/05%20-%20Permission%20Errors.md)
- [YAML Errors](18%20-%20Troubleshooting/06%20-%20YAML%20Errors.md)
- [Module Errors](18%20-%20Troubleshooting/07%20-%20Module%20Errors.md)
- [Variable Errors](18%20-%20Troubleshooting/08%20-%20Variable%20Errors.md)
- [Playbook Failures](18%20-%20Troubleshooting/09%20-%20Playbook%20Failures.md)

## Top Interview Questions

- [What is Ansible and what problem does it solve](00%20-%20Top%20Questions/001%20-%20What%20is%20Ansible%20and%20what%20problem%20does%20it%20solve.md) · Easy
- [What is the difference between Ansible and Terraform](00%20-%20Top%20Questions/002%20-%20What%20is%20the%20difference%20between%20Ansible%20and%20Terraform.md) · Easy
- [What is agentless architecture and why does Ansible use it](00%20-%20Top%20Questions/003%20-%20What%20is%20agentless%20architecture%20and%20why%20does%20Ansible%20use%20it.md) · Easy
- [How does Ansible connect to remote hosts by default](00%20-%20Top%20Questions/004%20-%20How%20does%20Ansible%20connect%20to%20remote%20hosts%20by%20default.md) · Easy
- [What is an inventory file in Ansible](00%20-%20Top%20Questions/005%20-%20What%20is%20an%20inventory%20file%20in%20Ansible.md) · Easy
- [What is the difference between a static and a dynamic inventory](00%20-%20Top%20Questions/006%20-%20What%20is%20the%20difference%20between%20a%20static%20and%20a%20dynamic%20inventory.md) · Easy
- [What is a host group in an inventory file](00%20-%20Top%20Questions/007%20-%20What%20is%20a%20host%20group%20in%20an%20inventory%20file.md) · Easy
- [What is a playbook in Ansible](00%20-%20Top%20Questions/008%20-%20What%20is%20a%20playbook%20in%20Ansible.md) · Easy
- [What is the difference between a playbook and a role](00%20-%20Top%20Questions/009%20-%20What%20is%20the%20difference%20between%20a%20playbook%20and%20a%20role.md) · Easy
- [What is a task in Ansible](00%20-%20Top%20Questions/010%20-%20What%20is%20a%20task%20in%20Ansible.md) · Easy
- [What is an Ansible module](00%20-%20Top%20Questions/011%20-%20What%20is%20an%20Ansible%20module.md) · Easy
- [What is the difference between a module and a plugin](00%20-%20Top%20Questions/012%20-%20What%20is%20the%20difference%20between%20a%20module%20and%20a%20plugin.md) · Easy
- [What is idempotency and why does Ansible care about it](00%20-%20Top%20Questions/013%20-%20What%20is%20idempotency%20and%20why%20does%20Ansible%20care%20about%20it.md) · Easy
- [How do you know if an Ansible module is idempotent](00%20-%20Top%20Questions/014%20-%20How%20do%20you%20know%20if%20an%20Ansible%20module%20is%20idempotent.md) · Easy
- [What is the difference between the command module and the shell module](00%20-%20Top%20Questions/015%20-%20What%20is%20the%20difference%20between%20the%20command%20module%20and%20the%20shell%20module.md) · Easy
- [Why is the shell module considered risky compared to specific modules](00%20-%20Top%20Questions/016%20-%20Why%20is%20the%20shell%20module%20considered%20risky%20compared%20to%20specific%20modules.md) · Easy
- [What is a play in Ansible terminology](00%20-%20Top%20Questions/017%20-%20What%20is%20a%20play%20in%20Ansible%20terminology.md) · Easy
- [What is the difference between a play and a playbook](00%20-%20Top%20Questions/018%20-%20What%20is%20the%20difference%20between%20a%20play%20and%20a%20playbook.md) · Easy
- [What are Ansible facts](00%20-%20Top%20Questions/019%20-%20What%20are%20Ansible%20facts.md) · Easy
- [How do you gather facts about a remote host](00%20-%20Top%20Questions/020%20-%20How%20do%20you%20gather%20facts%20about%20a%20remote%20host.md) · Easy
- [What is the difference between gathering facts automatically and using setup module explicitly](00%20-%20Top%20Questions/021%20-%20What%20is%20the%20difference%20between%20gathering%20facts%20automatically%20and%20using%20setup%20mod.md) · Easy
- [What is a variable in Ansible and where can it be defined](00%20-%20Top%20Questions/022%20-%20What%20is%20a%20variable%20in%20Ansible%20and%20where%20can%20it%20be%20defined.md) · Easy
- [What is the order of variable precedence in Ansible](00%20-%20Top%20Questions/023%20-%20What%20is%20the%20order%20of%20variable%20precedence%20in%20Ansible.md) · Easy
- [What is the difference between a group variable and a host variable](00%20-%20Top%20Questions/024%20-%20What%20is%20the%20difference%20between%20a%20group%20variable%20and%20a%20host%20variable.md) · Easy
- [What are Ansible roles and why are they useful](00%20-%20Top%20Questions/025%20-%20What%20are%20Ansible%20roles%20and%20why%20are%20they%20useful.md) · Easy
- [What is the standard directory structure of an Ansible role](00%20-%20Top%20Questions/026%20-%20What%20is%20the%20standard%20directory%20structure%20of%20an%20Ansible%20role.md) · Easy
- [What is the difference between roles and include or import statements](00%20-%20Top%20Questions/027%20-%20What%20is%20the%20difference%20between%20roles%20and%20include%20or%20import%20statements.md) · Easy
- [What is the difference between include_tasks and import_tasks](00%20-%20Top%20Questions/028%20-%20What%20is%20the%20difference%20between%20include_tasks%20and%20import_tasks.md) · Easy
- [What is a handler in Ansible](00%20-%20Top%20Questions/029%20-%20What%20is%20a%20handler%20in%20Ansible.md) · Easy
- [How does notify trigger a handler](00%20-%20Top%20Questions/030%20-%20How%20does%20notify%20trigger%20a%20handler.md) · Easy
- [What is the difference between a handler and a regular task](00%20-%20Top%20Questions/031%20-%20What%20is%20the%20difference%20between%20a%20handler%20and%20a%20regular%20task.md) · Easy
- [What is a template in Ansible and what templating engine does it use](00%20-%20Top%20Questions/032%20-%20What%20is%20a%20template%20in%20Ansible%20and%20what%20templating%20engine%20does%20it%20use.md) · Easy
- [What is the difference between the copy module and the template module](00%20-%20Top%20Questions/033%20-%20What%20is%20the%20difference%20between%20the%20copy%20module%20and%20the%20template%20module.md) · Easy
- [What is Jinja2 and how is it used in Ansible](00%20-%20Top%20Questions/034%20-%20What%20is%20Jinja2%20and%20how%20is%20it%20used%20in%20Ansible.md) · Easy
- [What is a Jinja2 filter and give an example of when you would use one](00%20-%20Top%20Questions/035%20-%20What%20is%20a%20Jinja2%20filter%20and%20give%20an%20example%20of%20when%20you%20would%20use%20one.md) · Easy
- [What is a conditional in a playbook using the when clause](00%20-%20Top%20Questions/036%20-%20What%20is%20a%20conditional%20in%20a%20playbook%20using%20the%20when%20clause.md) · Easy
- [What is a loop in Ansible and how do you iterate over a list](00%20-%20Top%20Questions/037%20-%20What%20is%20a%20loop%20in%20Ansible%20and%20how%20do%20you%20iterate%20over%20a%20list.md) · Easy
- [What is the difference between loop and the older with_items syntax](00%20-%20Top%20Questions/038%20-%20What%20is%20the%20difference%20between%20loop%20and%20the%20older%20with_items%20syntax.md) · Easy
- [What is a register variable used for](00%20-%20Top%20Questions/039%20-%20What%20is%20a%20register%20variable%20used%20for.md) · Easy
- [How would you use a registered variable's result in a later task](00%20-%20Top%20Questions/040%20-%20How%20would%20you%20use%20a%20registered%20variable's%20result%20in%20a%20later%20task.md) · Easy
- [What is the difference between changed_when and failed_when](00%20-%20Top%20Questions/041%20-%20What%20is%20the%20difference%20between%20changed_when%20and%20failed_when.md) · Easy
- [What is check mode in Ansible and what does it let you do](00%20-%20Top%20Questions/042%20-%20What%20is%20check%20mode%20in%20Ansible%20and%20what%20does%20it%20let%20you%20do.md) · Easy
- [What is the difference between check mode and a dry run in other tools](00%20-%20Top%20Questions/043%20-%20What%20is%20the%20difference%20between%20check%20mode%20and%20a%20dry%20run%20in%20other%20tools.md) · Medium
- [What is diff mode and how does it complement check mode](00%20-%20Top%20Questions/044%20-%20What%20is%20diff%20mode%20and%20how%20does%20it%20complement%20check%20mode.md) · Medium
- [What is Ansible Vault used for](00%20-%20Top%20Questions/045%20-%20What%20is%20Ansible%20Vault%20used%20for.md) · Medium
- [How does Ansible Vault encrypt sensitive data](00%20-%20Top%20Questions/046%20-%20How%20does%20Ansible%20Vault%20encrypt%20sensitive%20data.md) · Medium
- [What is the difference between encrypting a whole file and a single variable with Vault](00%20-%20Top%20Questions/047%20-%20What%20is%20the%20difference%20between%20encrypting%20a%20whole%20file%20and%20a%20single%20variable%20wit.md) · Medium
- [How would you manage the Vault password securely in a CI pipeline](00%20-%20Top%20Questions/048%20-%20How%20would%20you%20manage%20the%20Vault%20password%20securely%20in%20a%20CI%20pipeline.md) · Medium
- [What is an Ansible Galaxy role](00%20-%20Top%20Questions/049%20-%20What%20is%20an%20Ansible%20Galaxy%20role.md) · Medium
- [What is the difference between Ansible Galaxy and Ansible Automation Hub](00%20-%20Top%20Questions/050%20-%20What%20is%20the%20difference%20between%20Ansible%20Galaxy%20and%20Ansible%20Automation%20Hub.md) · Medium
- [How would you install a third party role from Galaxy](00%20-%20Top%20Questions/051%20-%20How%20would%20you%20install%20a%20third%20party%20role%20from%20Galaxy.md) · Medium
- [What is a Collection in Ansible](00%20-%20Top%20Questions/052%20-%20What%20is%20a%20Collection%20in%20Ansible.md) · Medium
- [What is the difference between a role and a collection](00%20-%20Top%20Questions/053%20-%20What%20is%20the%20difference%20between%20a%20role%20and%20a%20collection.md) · Medium
- [What is the difference between ansible and ansible-playbook commands](00%20-%20Top%20Questions/054%20-%20What%20is%20the%20difference%20between%20ansible%20and%20ansible-playbook%20commands.md) · Medium
- [What does the --check flag do when running a playbook](00%20-%20Top%20Questions/055%20-%20What%20does%20the%20--check%20flag%20do%20when%20running%20a%20playbook.md) · Medium
- [What does the --limit flag do](00%20-%20Top%20Questions/056%20-%20What%20does%20the%20--limit%20flag%20do.md) · Medium
- [What is the difference between --limit and defining hosts in the playbook itself](00%20-%20Top%20Questions/057%20-%20What%20is%20the%20difference%20between%20--limit%20and%20defining%20hosts%20in%20the%20playbook%20itself.md) · Medium
- [What is serial in a playbook and why would you use it](00%20-%20Top%20Questions/058%20-%20What%20is%20serial%20in%20a%20playbook%20and%20why%20would%20you%20use%20it.md) · Medium
- [How does serial help with rolling deployments](00%20-%20Top%20Questions/059%20-%20How%20does%20serial%20help%20with%20rolling%20deployments.md) · Medium
- [What is the difference between serial and max_fail_percentage](00%20-%20Top%20Questions/060%20-%20What%20is%20the%20difference%20between%20serial%20and%20max_fail_percentage.md) · Medium
- [What is a strategy plugin in Ansible](00%20-%20Top%20Questions/061%20-%20What%20is%20a%20strategy%20plugin%20in%20Ansible.md) · Medium
- [What is the difference between the linear and free strategies](00%20-%20Top%20Questions/062%20-%20What%20is%20the%20difference%20between%20the%20linear%20and%20free%20strategies.md) · Medium
- [How would you speed up Ansible runs across hundreds of hosts](00%20-%20Top%20Questions/063%20-%20How%20would%20you%20speed%20up%20Ansible%20runs%20across%20hundreds%20of%20hosts.md) · Medium
- [What is fact caching and how does it help performance](00%20-%20Top%20Questions/064%20-%20What%20is%20fact%20caching%20and%20how%20does%20it%20help%20performance.md) · Medium
- [What is pipelining in Ansible and how does it reduce SSH overhead](00%20-%20Top%20Questions/065%20-%20What%20is%20pipelining%20in%20Ansible%20and%20how%20does%20it%20reduce%20SSH%20overhead.md) · Medium
- [What is the difference between forks and serial for controlling parallelism](00%20-%20Top%20Questions/066%20-%20What%20is%20the%20difference%20between%20forks%20and%20serial%20for%20controlling%20parallelism.md) · Medium
- [How would you debug a task that is failing on only some hosts](00%20-%20Top%20Questions/067%20-%20How%20would%20you%20debug%20a%20task%20that%20is%20failing%20on%20only%20some%20hosts.md) · Medium
- [What does the debug module do](00%20-%20Top%20Questions/068%20-%20What%20does%20the%20debug%20module%20do.md) · Medium
- [How would you print the value of a variable during a playbook run](00%20-%20Top%20Questions/069%20-%20How%20would%20you%20print%20the%20value%20of%20a%20variable%20during%20a%20playbook%20run.md) · Medium
- [What is the difference between ignore_errors and failed_when for handling failures](00%20-%20Top%20Questions/070%20-%20What%20is%20the%20difference%20between%20ignore_errors%20and%20failed_when%20for%20handling%20failur.md) · Medium
- [What happens to the rest of a play if a task fails on one host](00%20-%20Top%20Questions/071%20-%20What%20happens%20to%20the%20rest%20of%20a%20play%20if%20a%20task%20fails%20on%20one%20host.md) · Medium
- [What is a block in Ansible and how does it group tasks](00%20-%20Top%20Questions/072%20-%20What%20is%20a%20block%20in%20Ansible%20and%20how%20does%20it%20group%20tasks.md) · Medium
- [What is the rescue section of a block used for](00%20-%20Top%20Questions/073%20-%20What%20is%20the%20rescue%20section%20of%20a%20block%20used%20for.md) · Medium
- [What is the difference between a block's rescue and always sections](00%20-%20Top%20Questions/074%20-%20What%20is%20the%20difference%20between%20a%20block's%20rescue%20and%20always%20sections.md) · Medium
- [How would you implement error handling similar to try catch finally in Ansible](00%20-%20Top%20Questions/075%20-%20How%20would%20you%20implement%20error%20handling%20similar%20to%20try%20catch%20finally%20in%20Ansible.md) · Medium
- [What is a tag in Ansible and how do you run only tagged tasks](00%20-%20Top%20Questions/076%20-%20What%20is%20a%20tag%20in%20Ansible%20and%20how%20do%20you%20run%20only%20tagged%20tasks.md) · Medium
- [What is the difference between --tags and --skip-tags](00%20-%20Top%20Questions/077%20-%20What%20is%20the%20difference%20between%20--tags%20and%20--skip-tags.md) · Medium
- [How would you structure a large playbook so specific parts can run independently](00%20-%20Top%20Questions/078%20-%20How%20would%20you%20structure%20a%20large%20playbook%20so%20specific%20parts%20can%20run%20independently.md) · Medium
- [What is an Ansible callback plugin](00%20-%20Top%20Questions/079%20-%20What%20is%20an%20Ansible%20callback%20plugin.md) · Medium
- [What is the difference between a callback plugin and a lookup plugin](00%20-%20Top%20Questions/080%20-%20What%20is%20the%20difference%20between%20a%20callback%20plugin%20and%20a%20lookup%20plugin.md) · Medium
- [What is a lookup plugin used for in Ansible](00%20-%20Top%20Questions/081%20-%20What%20is%20a%20lookup%20plugin%20used%20for%20in%20Ansible.md) · Medium
- [How would you fetch a value from an external system like Vault inside a playbook](00%20-%20Top%20Questions/082%20-%20How%20would%20you%20fetch%20a%20value%20from%20an%20external%20system%20like%20Vault%20inside%20a%20playbook.md) · Medium
- [What is dynamic inventory and how does it work with cloud providers](00%20-%20Top%20Questions/083%20-%20What%20is%20dynamic%20inventory%20and%20how%20does%20it%20work%20with%20cloud%20providers.md) · Medium
- [How would you write a dynamic inventory script for AWS EC2 instances](00%20-%20Top%20Questions/084%20-%20How%20would%20you%20write%20a%20dynamic%20inventory%20script%20for%20AWS%20EC2%20instances.md) · Medium
- [What is the difference between a plugin based dynamic inventory and a custom script](00%20-%20Top%20Questions/085%20-%20What%20is%20the%20difference%20between%20a%20plugin%20based%20dynamic%20inventory%20and%20a%20custom%20scr.md) · Medium
- [How would you organize inventory and variables for multiple environments like dev and prod](00%20-%20Top%20Questions/086%20-%20How%20would%20you%20organize%20inventory%20and%20variables%20for%20multiple%20environments%20like%20de.md) · Medium
- [What is the difference between group_vars and host_vars directories](00%20-%20Top%20Questions/087%20-%20What%20is%20the%20difference%20between%20group_vars%20and%20host_vars%20directories.md) · Medium
- [How would you override a role's default variable from a playbook](00%20-%20Top%20Questions/088%20-%20How%20would%20you%20override%20a%20role's%20default%20variable%20from%20a%20playbook.md) · Medium
- [What is the precedence between role defaults and playbook vars](00%20-%20Top%20Questions/089%20-%20What%20is%20the%20precedence%20between%20role%20defaults%20and%20playbook%20vars.md) · Medium
- [What is a meta dependency in an Ansible role](00%20-%20Top%20Questions/090%20-%20What%20is%20a%20meta%20dependency%20in%20an%20Ansible%20role.md) · Medium
- [How does Ansible handle role dependencies defined in meta main yml](00%20-%20Top%20Questions/091%20-%20How%20does%20Ansible%20handle%20role%20dependencies%20defined%20in%20meta%20main%20yml.md) · Medium
- [What is the difference between running roles via a playbook versus include_role](00%20-%20Top%20Questions/092%20-%20What%20is%20the%20difference%20between%20running%20roles%20via%20a%20playbook%20versus%20include_role.md) · Medium
- [How would you test an Ansible role before using it in production](00%20-%20Top%20Questions/093%20-%20How%20would%20you%20test%20an%20Ansible%20role%20before%20using%20it%20in%20production.md) · Medium
- [What is Molecule and what problem does it solve for testing roles](00%20-%20Top%20Questions/094%20-%20What%20is%20Molecule%20and%20what%20problem%20does%20it%20solve%20for%20testing%20roles.md) · Medium
- [What is the difference between unit testing a role and integration testing a full playbook](00%20-%20Top%20Questions/095%20-%20What%20is%20the%20difference%20between%20unit%20testing%20a%20role%20and%20integration%20testing%20a%20ful.md) · Hard
- [How would you lint an Ansible playbook for best practices](00%20-%20Top%20Questions/096%20-%20How%20would%20you%20lint%20an%20Ansible%20playbook%20for%20best%20practices.md) · Hard
- [What is ansible-lint and what kinds of issues does it catch](00%20-%20Top%20Questions/097%20-%20What%20is%20ansible-lint%20and%20what%20kinds%20of%20issues%20does%20it%20catch.md) · Hard
- [How would you manage secrets rotation for credentials used by Ansible](00%20-%20Top%20Questions/098%20-%20How%20would%20you%20manage%20secrets%20rotation%20for%20credentials%20used%20by%20Ansible.md) · Hard
- [What is the difference between Ansible pull mode and push mode](00%20-%20Top%20Questions/099%20-%20What%20is%20the%20difference%20between%20Ansible%20pull%20mode%20and%20push%20mode.md) · Hard
- [When would you use ansible-pull instead of the standard push model](00%20-%20Top%20Questions/100%20-%20When%20would%20you%20use%20ansible-pull%20instead%20of%20the%20standard%20push%20model.md) · Hard
- [How would you use Ansible for configuration drift detection](00%20-%20Top%20Questions/101%20-%20How%20would%20you%20use%20Ansible%20for%20configuration%20drift%20detection.md) · Hard
- [What is the difference between configuration management and orchestration](00%20-%20Top%20Questions/102%20-%20What%20is%20the%20difference%20between%20configuration%20management%20and%20orchestration.md) · Hard
- [How does Ansible fit into a broader CI CD pipeline](00%20-%20Top%20Questions/103%20-%20How%20does%20Ansible%20fit%20into%20a%20broader%20CI%20CD%20pipeline.md) · Hard
- [What is the difference between using Ansible for provisioning versus configuration](00%20-%20Top%20Questions/104%20-%20What%20is%20the%20difference%20between%20using%20Ansible%20for%20provisioning%20versus%20configurati.md) · Hard
- [How would you use Ansible alongside Terraform in the same workflow](00%20-%20Top%20Questions/105%20-%20How%20would%20you%20use%20Ansible%20alongside%20Terraform%20in%20the%20same%20workflow.md) · Hard
- [What is idempotent failure recovery and how does it apply when a playbook run is interrupted](00%20-%20Top%20Questions/106%20-%20What%20is%20idempotent%20failure%20recovery%20and%20how%20does%20it%20apply%20when%20a%20playbook%20run%20is.md) · Hard
- [How would you handle a playbook that needs to run tasks in a specific host order](00%20-%20Top%20Questions/107%20-%20How%20would%20you%20handle%20a%20playbook%20that%20needs%20to%20run%20tasks%20in%20a%20specific%20host%20order.md) · Hard
- [What is delegate_to and when would you use it](00%20-%20Top%20Questions/108%20-%20What%20is%20delegate_to%20and%20when%20would%20you%20use%20it.md) · Hard
- [What is the difference between delegate_to and run_once](00%20-%20Top%20Questions/109%20-%20What%20is%20the%20difference%20between%20delegate_to%20and%20run_once.md) · Hard
- [How would you run a task on the control node instead of the remote host](00%20-%20Top%20Questions/110%20-%20How%20would%20you%20run%20a%20task%20on%20the%20control%20node%20instead%20of%20the%20remote%20host.md) · Hard
- [What is local_action and how does it relate to delegate_to localhost](00%20-%20Top%20Questions/111%20-%20What%20is%20local_action%20and%20how%20does%20it%20relate%20to%20delegate_to%20localhost.md) · Hard
- [How would you handle Windows hosts differently from Linux hosts in Ansible](00%20-%20Top%20Questions/112%20-%20How%20would%20you%20handle%20Windows%20hosts%20differently%20from%20Linux%20hosts%20in%20Ansible.md) · Hard
- [What is WinRM and why does Ansible need it for Windows targets](00%20-%20Top%20Questions/113%20-%20What%20is%20WinRM%20and%20why%20does%20Ansible%20need%20it%20for%20Windows%20targets.md) · Hard
- [How would you design a playbook to be safely re-runnable after a partial failure](00%20-%20Top%20Questions/114%20-%20How%20would%20you%20design%20a%20playbook%20to%20be%20safely%20re-runnable%20after%20a%20partial%20failure.md) · Hard
- [What is the difference between async tasks and normal synchronous tasks in Ansible](00%20-%20Top%20Questions/115%20-%20What%20is%20the%20difference%20between%20async%20tasks%20and%20normal%20synchronous%20tasks%20in%20Ansib.md) · Hard
- [How would you poll for the completion of a long running async task](00%20-%20Top%20Questions/116%20-%20How%20would%20you%20poll%20for%20the%20completion%20of%20a%20long%20running%20async%20task.md) · Hard
- [What is the become directive used for](00%20-%20Top%20Questions/117%20-%20What%20is%20the%20become%20directive%20used%20for.md) · Hard
- [What is the difference between become and become_user](00%20-%20Top%20Questions/118%20-%20What%20is%20the%20difference%20between%20become%20and%20become_user.md) · Hard
- [How would you troubleshoot a permission denied error when Ansible tries to escalate privileges](00%20-%20Top%20Questions/119%20-%20How%20would%20you%20troubleshoot%20a%20permission%20denied%20error%20when%20Ansible%20tries%20to%20escal.md) · Hard
- [What is the difference between an ad-hoc command and a playbook](00%20-%20Top%20Questions/120%20-%20What%20is%20the%20difference%20between%20an%20ad-hoc%20command%20and%20a%20playbook.md) · Hard
- [When would you use an ad-hoc Ansible command instead of writing a playbook](00%20-%20Top%20Questions/121%20-%20When%20would%20you%20use%20an%20ad-hoc%20Ansible%20command%20instead%20of%20writing%20a%20playbook.md) · Hard
