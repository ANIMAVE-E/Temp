# Terraform

Infrastructure as code: providers, state, modules, workspaces, security and CI/CD integration.

Group: Automation & Delivery

## 01. Terraform Fundamentals

- [What is Terraform?](01%20-%20Terraform%20Fundamentals/01%20-%20What%20is%20Terraform-.md)
- [Why Terraform?](01%20-%20Terraform%20Fundamentals/02%20-%20Why%20Terraform-.md)
- [Infrastructure as Code (IaC)](01%20-%20Terraform%20Fundamentals/03%20-%20Infrastructure%20as%20Code%20(IaC).md)
- [Benefits of IaC](01%20-%20Terraform%20Fundamentals/04%20-%20Benefits%20of%20IaC.md)
- [Declarative vs Imperative](01%20-%20Terraform%20Fundamentals/05%20-%20Declarative%20vs%20Imperative.md)
- [Terraform Use Cases](01%20-%20Terraform%20Fundamentals/06%20-%20Terraform%20Use%20Cases.md)
- [Terraform Workflow](01%20-%20Terraform%20Fundamentals/07%20-%20Terraform%20Workflow.md)
- [Terraform Architecture](01%20-%20Terraform%20Fundamentals/08%20-%20Terraform%20Architecture.md)
- [Terraform vs CloudFormation](01%20-%20Terraform%20Fundamentals/09%20-%20Terraform%20vs%20CloudFormation.md)
- [Terraform vs Ansible](01%20-%20Terraform%20Fundamentals/10%20-%20Terraform%20vs%20Ansible.md)

## 02. Terraform Core Concepts

- [Providers](02%20-%20Terraform%20Core%20Concepts/01%20-%20Providers.md)
- [Resources](02%20-%20Terraform%20Core%20Concepts/02%20-%20Resources.md)
- [Data Sources](02%20-%20Terraform%20Core%20Concepts/03%20-%20Data%20Sources.md)
- [Variables](02%20-%20Terraform%20Core%20Concepts/04%20-%20Variables.md)
- [Outputs](02%20-%20Terraform%20Core%20Concepts/05%20-%20Outputs.md)
- [Locals](02%20-%20Terraform%20Core%20Concepts/06%20-%20Locals.md)
- [Modules](02%20-%20Terraform%20Core%20Concepts/07%20-%20Modules.md)
- [State File](02%20-%20Terraform%20Core%20Concepts/08%20-%20State%20File.md)
- [Backend](02%20-%20Terraform%20Core%20Concepts/09%20-%20Backend.md)
- [Provisioners (Concept)](02%20-%20Terraform%20Core%20Concepts/10%20-%20Provisioners%20(Concept).md)

## 03. Terraform CLI

- [terraform init](03%20-%20Terraform%20CLI/01%20-%20terraform%20init.md)
- [terraform validate](03%20-%20Terraform%20CLI/02%20-%20terraform%20validate.md)
- [terraform fmt](03%20-%20Terraform%20CLI/03%20-%20terraform%20fmt.md)
- [terraform plan](03%20-%20Terraform%20CLI/04%20-%20terraform%20plan.md)
- [terraform apply](03%20-%20Terraform%20CLI/05%20-%20terraform%20apply.md)
- [terraform destroy](03%20-%20Terraform%20CLI/06%20-%20terraform%20destroy.md)
- [terraform show](03%20-%20Terraform%20CLI/07%20-%20terraform%20show.md)
- [terraform output](03%20-%20Terraform%20CLI/08%20-%20terraform%20output.md)
- [terraform refresh (Concept)](03%20-%20Terraform%20CLI/09%20-%20terraform%20refresh%20(Concept).md)
- [terraform import](03%20-%20Terraform%20CLI/10%20-%20terraform%20import.md)
- [terraform state](03%20-%20Terraform%20CLI/11%20-%20terraform%20state.md)
- [terraform workspace](03%20-%20Terraform%20CLI/12%20-%20terraform%20workspace.md)

## 04. HCL (HashiCorp Configuration Language)

- [File Structure](04%20-%20HCL%20(HashiCorp%20Configuration%20Language)/01%20-%20File%20Structure.md)
- [Blocks](04%20-%20HCL%20(HashiCorp%20Configuration%20Language)/02%20-%20Blocks.md)
- [Arguments](04%20-%20HCL%20(HashiCorp%20Configuration%20Language)/03%20-%20Arguments.md)
- [Expressions](04%20-%20HCL%20(HashiCorp%20Configuration%20Language)/04%20-%20Expressions.md)
- [Comments](04%20-%20HCL%20(HashiCorp%20Configuration%20Language)/05%20-%20Comments.md)
- [Types](04%20-%20HCL%20(HashiCorp%20Configuration%20Language)/06%20-%20Types.md)
- [Strings](04%20-%20HCL%20(HashiCorp%20Configuration%20Language)/07%20-%20Strings.md)
- [Lists](04%20-%20HCL%20(HashiCorp%20Configuration%20Language)/08%20-%20Lists.md)
- [Maps](04%20-%20HCL%20(HashiCorp%20Configuration%20Language)/09%20-%20Maps.md)
- [Objects](04%20-%20HCL%20(HashiCorp%20Configuration%20Language)/10%20-%20Objects.md)
- [Dynamic Blocks](04%20-%20HCL%20(HashiCorp%20Configuration%20Language)/11%20-%20Dynamic%20Blocks.md)
- [Functions](04%20-%20HCL%20(HashiCorp%20Configuration%20Language)/12%20-%20Functions.md)

## 05. Variables & Outputs

- [Input Variables](05%20-%20Variables%20&%20Outputs/01%20-%20Input%20Variables.md)
- [Variable Types](05%20-%20Variables%20&%20Outputs/02%20-%20Variable%20Types.md)
- [Default Values](05%20-%20Variables%20&%20Outputs/03%20-%20Default%20Values.md)
- [Variable Validation](05%20-%20Variables%20&%20Outputs/04%20-%20Variable%20Validation.md)
- [Variable Files (.tfvars)](05%20-%20Variables%20&%20Outputs/05%20-%20Variable%20Files%20(.tfvars).md)
- [Environment Variables](05%20-%20Variables%20&%20Outputs/06%20-%20Environment%20Variables.md)
- [Sensitive Variables](05%20-%20Variables%20&%20Outputs/07%20-%20Sensitive%20Variables.md)
- [Output Values](05%20-%20Variables%20&%20Outputs/08%20-%20Output%20Values.md)
- [Local Values](05%20-%20Variables%20&%20Outputs/09%20-%20Local%20Values.md)

## 06. Resources & Providers

- [Resource Block](06%20-%20Resources%20&%20Providers/01%20-%20Resource%20Block.md)
- [Provider Block](06%20-%20Resources%20&%20Providers/02%20-%20Provider%20Block.md)
- [Multiple Providers](06%20-%20Resources%20&%20Providers/03%20-%20Multiple%20Providers.md)
- [Provider Aliases](06%20-%20Resources%20&%20Providers/04%20-%20Provider%20Aliases.md)
- [Resource Dependencies](06%20-%20Resources%20&%20Providers/05%20-%20Resource%20Dependencies.md)
- [Explicit Dependencies (depends_on)](06%20-%20Resources%20&%20Providers/06%20-%20Explicit%20Dependencies%20(depends_on).md)
- [Resource Lifecycle](06%20-%20Resources%20&%20Providers/07%20-%20Resource%20Lifecycle.md)
- [Resource Meta-Arguments](06%20-%20Resources%20&%20Providers/08%20-%20Resource%20Meta-Arguments.md)

## 07. Terraform State

- [What is State?](07%20-%20Terraform%20State/01%20-%20What%20is%20State-.md)
- [State Locking](07%20-%20Terraform%20State/02%20-%20State%20Locking.md)
- [Remote State](07%20-%20Terraform%20State/03%20-%20Remote%20State.md)
- [State Commands](07%20-%20Terraform%20State/04%20-%20State%20Commands.md)
- [State Drift](07%20-%20Terraform%20State/05%20-%20State%20Drift.md)
- [Import Existing Resources](07%20-%20Terraform%20State/06%20-%20Import%20Existing%20Resources.md)
- [Refresh State (Concept)](07%20-%20Terraform%20State/07%20-%20Refresh%20State%20(Concept).md)
- [Sensitive Data in State](07%20-%20Terraform%20State/08%20-%20Sensitive%20Data%20in%20State.md)

## 08. Backend

- [Local Backend](08%20-%20Backend/01%20-%20Local%20Backend.md)
- [Remote Backend](08%20-%20Backend/02%20-%20Remote%20Backend.md)
- [S3 Backend](08%20-%20Backend/03%20-%20S3%20Backend.md)
- [State Locking with DynamoDB](08%20-%20Backend/04%20-%20State%20Locking%20with%20DynamoDB.md)
- [Backend Configuration](08%20-%20Backend/05%20-%20Backend%20Configuration.md)
- [Remote State Best Practices](08%20-%20Backend/06%20-%20Remote%20State%20Best%20Practices.md)

## 09. Modules

- [What is a Module?](09%20-%20Modules/01%20-%20What%20is%20a%20Module-.md)
- [Root Module](09%20-%20Modules/02%20-%20Root%20Module.md)
- [Child Module](09%20-%20Modules/03%20-%20Child%20Module.md)
- [Module Structure](09%20-%20Modules/04%20-%20Module%20Structure.md)
- [Module Inputs](09%20-%20Modules/05%20-%20Module%20Inputs.md)
- [Module Outputs](09%20-%20Modules/06%20-%20Module%20Outputs.md)
- [Module Versioning](09%20-%20Modules/07%20-%20Module%20Versioning.md)
- [Reusable Modules](09%20-%20Modules/08%20-%20Reusable%20Modules.md)
- [Public Registry Modules](09%20-%20Modules/09%20-%20Public%20Registry%20Modules.md)
- [Private Modules (Concept)](09%20-%20Modules/10%20-%20Private%20Modules%20(Concept).md)

## 10. Expressions & Functions

- [Built-in Functions](10%20-%20Expressions%20&%20Functions/01%20-%20Built-in%20Functions.md)
- [Conditional Expressions](10%20-%20Expressions%20&%20Functions/02%20-%20Conditional%20Expressions.md)
- [For Expressions](10%20-%20Expressions%20&%20Functions/03%20-%20For%20Expressions.md)
- [Splat Expressions](10%20-%20Expressions%20&%20Functions/04%20-%20Splat%20Expressions.md)
- [Loops](10%20-%20Expressions%20&%20Functions/05%20-%20Loops.md)
- [Count](10%20-%20Expressions%20&%20Functions/06%20-%20Count.md)
- [for_each](10%20-%20Expressions%20&%20Functions/07%20-%20for_each.md)

## 11. Meta Arguments

- [depends_on](11%20-%20Meta%20Arguments/01%20-%20depends_on.md)
- [provider](11%20-%20Meta%20Arguments/02%20-%20provider.md)
- [lifecycle](11%20-%20Meta%20Arguments/03%20-%20lifecycle.md)
- [create_before_destroy](11%20-%20Meta%20Arguments/04%20-%20create_before_destroy.md)
- [prevent_destroy](11%20-%20Meta%20Arguments/05%20-%20prevent_destroy.md)
- [ignore_changes](11%20-%20Meta%20Arguments/06%20-%20ignore_changes.md)

## 12. Provisioners (Interview Concept)

- [Local-Exec](12%20-%20Provisioners%20(Interview%20Concept)/01%20-%20Local-Exec.md)
- [Remote-Exec](12%20-%20Provisioners%20(Interview%20Concept)/02%20-%20Remote-Exec.md)
- [File Provisioner](12%20-%20Provisioners%20(Interview%20Concept)/03%20-%20File%20Provisioner.md)
- [When to Use](12%20-%20Provisioners%20(Interview%20Concept)/04%20-%20When%20to%20Use.md)
- [Why Provisioners are Discouraged](12%20-%20Provisioners%20(Interview%20Concept)/05%20-%20Why%20Provisioners%20are%20Discouraged.md)

## 13. Workspaces

- [What are Workspaces?](13%20-%20Workspaces/01%20-%20What%20are%20Workspaces-.md)
- [Create Workspace](13%20-%20Workspaces/02%20-%20Create%20Workspace.md)
- [Switch Workspace](13%20-%20Workspaces/03%20-%20Switch%20Workspace.md)
- [Environment Isolation](13%20-%20Workspaces/04%20-%20Environment%20Isolation.md)
- [Dev vs Stage vs Production](13%20-%20Workspaces/05%20-%20Dev%20vs%20Stage%20vs%20Production.md)

## 14. Security

- [Secret Management](14%20-%20Security/01%20-%20Secret%20Management.md)
- [IAM Best Practices](14%20-%20Security/02%20-%20IAM%20Best%20Practices.md)
- [State Security](14%20-%20Security/03%20-%20State%20Security.md)
- [Remote Backend Security](14%20-%20Security/04%20-%20Remote%20Backend%20Security.md)
- [Least Privilege](14%20-%20Security/05%20-%20Least%20Privilege.md)

## 15. Best Practices

- [Project Structure](15%20-%20Best%20Practices/01%20-%20Project%20Structure.md)
- [Module Design](15%20-%20Best%20Practices/02%20-%20Module%20Design.md)
- [Naming Conventions](15%20-%20Best%20Practices/03%20-%20Naming%20Conventions.md)
- [Folder Organization](15%20-%20Best%20Practices/04%20-%20Folder%20Organization.md)
- [State Management](15%20-%20Best%20Practices/05%20-%20State%20Management.md)
- [Version Pinning](15%20-%20Best%20Practices/06%20-%20Version%20Pinning.md)
- [Provider Versioning](15%20-%20Best%20Practices/07%20-%20Provider%20Versioning.md)
- [Code Formatting](15%20-%20Best%20Practices/08%20-%20Code%20Formatting.md)
- [Code Validation](15%20-%20Best%20Practices/09%20-%20Code%20Validation.md)

## 16. Terraform with AWS

- [EC2](16%20-%20Terraform%20with%20AWS/01%20-%20EC2.md)
- [VPC](16%20-%20Terraform%20with%20AWS/02%20-%20VPC.md)
- [Subnets](16%20-%20Terraform%20with%20AWS/03%20-%20Subnets.md)
- [Security Groups](16%20-%20Terraform%20with%20AWS/04%20-%20Security%20Groups.md)
- [IAM](16%20-%20Terraform%20with%20AWS/05%20-%20IAM.md)
- [S3](16%20-%20Terraform%20with%20AWS/06%20-%20S3.md)
- [DynamoDB](16%20-%20Terraform%20with%20AWS/07%20-%20DynamoDB.md)
- [Load Balancer](16%20-%20Terraform%20with%20AWS/08%20-%20Load%20Balancer.md)
- [Auto Scaling (Concept)](16%20-%20Terraform%20with%20AWS/09%20-%20Auto%20Scaling%20(Concept).md)
- [Route53 (Concept)](16%20-%20Terraform%20with%20AWS/10%20-%20Route53%20(Concept).md)

## 17. CI/CD Integration

- [Terraform in GitHub Actions](17%20-%20CI-CD%20Integration/01%20-%20Terraform%20in%20GitHub%20Actions.md)
- [Terraform in Jenkins](17%20-%20CI-CD%20Integration/02%20-%20Terraform%20in%20Jenkins.md)
- [Plan Stage](17%20-%20CI-CD%20Integration/03%20-%20Plan%20Stage.md)
- [Apply Stage](17%20-%20CI-CD%20Integration/04%20-%20Apply%20Stage.md)
- [Approval Workflow](17%20-%20CI-CD%20Integration/05%20-%20Approval%20Workflow.md)
- [Environment Separation](17%20-%20CI-CD%20Integration/06%20-%20Environment%20Separation.md)

## 18. Troubleshooting

- [State Conflicts](18%20-%20Troubleshooting/01%20-%20State%20Conflicts.md)
- [Drift Detection](18%20-%20Troubleshooting/02%20-%20Drift%20Detection.md)
- [Dependency Issues](18%20-%20Troubleshooting/03%20-%20Dependency%20Issues.md)
- [Provider Errors](18%20-%20Troubleshooting/04%20-%20Provider%20Errors.md)
- [Variable Errors](18%20-%20Troubleshooting/05%20-%20Variable%20Errors.md)
- [Backend Errors](18%20-%20Troubleshooting/06%20-%20Backend%20Errors.md)
- [Locking Issues](18%20-%20Troubleshooting/07%20-%20Locking%20Issues.md)
- [Failed Apply](18%20-%20Troubleshooting/08%20-%20Failed%20Apply.md)
- [Import Errors](18%20-%20Troubleshooting/09%20-%20Import%20Errors.md)

## Top Interview Questions

- [What is Terraform and what problem does it solve](00%20-%20Top%20Questions/001%20-%20What%20is%20Terraform%20and%20what%20problem%20does%20it%20solve.md) · Easy
- [What is Infrastructure as Code](00%20-%20Top%20Questions/002%20-%20What%20is%20Infrastructure%20as%20Code.md) · Easy
- [What is the difference between Terraform and a configuration management tool like Ansible](00%20-%20Top%20Questions/003%20-%20What%20is%20the%20difference%20between%20Terraform%20and%20a%20configuration%20management%20tool%20lik.md) · Easy
- [What is a Terraform provider](00%20-%20Top%20Questions/004%20-%20What%20is%20a%20Terraform%20provider.md) · Easy
- [What is a Terraform resource](00%20-%20Top%20Questions/005%20-%20What%20is%20a%20Terraform%20resource.md) · Easy
- [What is the difference between a resource and a data source](00%20-%20Top%20Questions/006%20-%20What%20is%20the%20difference%20between%20a%20resource%20and%20a%20data%20source.md) · Easy
- [What is a data source used for](00%20-%20Top%20Questions/007%20-%20What%20is%20a%20data%20source%20used%20for.md) · Easy
- [What is the Terraform state file](00%20-%20Top%20Questions/008%20-%20What%20is%20the%20Terraform%20state%20file.md) · Easy
- [Why is state important for Terraform to function correctly](00%20-%20Top%20Questions/009%20-%20Why%20is%20state%20important%20for%20Terraform%20to%20function%20correctly.md) · Easy
- [What is the difference between local and remote state](00%20-%20Top%20Questions/010%20-%20What%20is%20the%20difference%20between%20local%20and%20remote%20state.md) · Easy
- [What is state locking and why does it matter](00%20-%20Top%20Questions/011%20-%20What%20is%20state%20locking%20and%20why%20does%20it%20matter.md) · Easy
- [How does Terraform use S3 and DynamoDB together for remote state](00%20-%20Top%20Questions/012%20-%20How%20does%20Terraform%20use%20S3%20and%20DynamoDB%20together%20for%20remote%20state.md) · Easy
- [What happens if two people run terraform apply at the same time without locking](00%20-%20Top%20Questions/013%20-%20What%20happens%20if%20two%20people%20run%20terraform%20apply%20at%20the%20same%20time%20without%20locking.md) · Easy
- [What is the difference between terraform plan and terraform apply](00%20-%20Top%20Questions/014%20-%20What%20is%20the%20difference%20between%20terraform%20plan%20and%20terraform%20apply.md) · Easy
- [What does terraform plan actually show you](00%20-%20Top%20Questions/015%20-%20What%20does%20terraform%20plan%20actually%20show%20you.md) · Easy
- [What is the difference between terraform apply and terraform apply -auto-approve](00%20-%20Top%20Questions/016%20-%20What%20is%20the%20difference%20between%20terraform%20apply%20and%20terraform%20apply%20-auto-approve.md) · Easy
- [What is a Terraform module](00%20-%20Top%20Questions/017%20-%20What%20is%20a%20Terraform%20module.md) · Easy
- [What is the difference between a root module and a child module](00%20-%20Top%20Questions/018%20-%20What%20is%20the%20difference%20between%20a%20root%20module%20and%20a%20child%20module.md) · Easy
- [How do you pass variables into a module](00%20-%20Top%20Questions/019%20-%20How%20do%20you%20pass%20variables%20into%20a%20module.md) · Easy
- [What is a Terraform variable and how do you define one](00%20-%20Top%20Questions/020%20-%20What%20is%20a%20Terraform%20variable%20and%20how%20do%20you%20define%20one.md) · Easy
- [What is the difference between a variable and a local value](00%20-%20Top%20Questions/021%20-%20What%20is%20the%20difference%20between%20a%20variable%20and%20a%20local%20value.md) · Easy
- [What is an output value used for](00%20-%20Top%20Questions/022%20-%20What%20is%20an%20output%20value%20used%20for.md) · Easy
- [How do you reference an output from one module in another](00%20-%20Top%20Questions/023%20-%20How%20do%20you%20reference%20an%20output%20from%20one%20module%20in%20another.md) · Easy
- [What is the difference between count and for_each](00%20-%20Top%20Questions/024%20-%20What%20is%20the%20difference%20between%20count%20and%20for_each.md) · Easy
- [When would you use for_each instead of count](00%20-%20Top%20Questions/025%20-%20When%20would%20you%20use%20for_each%20instead%20of%20count.md) · Easy
- [What is a Terraform workspace](00%20-%20Top%20Questions/026%20-%20What%20is%20a%20Terraform%20workspace.md) · Easy
- [What is the difference between workspaces and separate state files per environment](00%20-%20Top%20Questions/027%20-%20What%20is%20the%20difference%20between%20workspaces%20and%20separate%20state%20files%20per%20environme.md) · Easy
- [What is the difference between terraform destroy and manually deleting resources](00%20-%20Top%20Questions/028%20-%20What%20is%20the%20difference%20between%20terraform%20destroy%20and%20manually%20deleting%20resources.md) · Easy
- [What is a lifecycle block used for](00%20-%20Top%20Questions/029%20-%20What%20is%20a%20lifecycle%20block%20used%20for.md) · Easy
- [What does create_before_destroy do in a lifecycle block](00%20-%20Top%20Questions/030%20-%20What%20does%20create_before_destroy%20do%20in%20a%20lifecycle%20block.md) · Easy
- [What does prevent_destroy do and when would you use it](00%20-%20Top%20Questions/031%20-%20What%20does%20prevent_destroy%20do%20and%20when%20would%20you%20use%20it.md) · Easy
- [What does ignore_changes do in a lifecycle block](00%20-%20Top%20Questions/032%20-%20What%20does%20ignore_changes%20do%20in%20a%20lifecycle%20block.md) · Easy
- [What is a provisioner in Terraform](00%20-%20Top%20Questions/033%20-%20What%20is%20a%20provisioner%20in%20Terraform.md) · Easy
- [Why are provisioners considered a last resort in Terraform](00%20-%20Top%20Questions/034%20-%20Why%20are%20provisioners%20considered%20a%20last%20resort%20in%20Terraform.md) · Easy
- [What is the difference between a local-exec and a remote-exec provisioner](00%20-%20Top%20Questions/035%20-%20What%20is%20the%20difference%20between%20a%20local-exec%20and%20a%20remote-exec%20provisioner.md) · Easy
- [What is drift in Terraform and how do you detect it](00%20-%20Top%20Questions/036%20-%20What%20is%20drift%20in%20Terraform%20and%20how%20do%20you%20detect%20it.md) · Easy
- [How would you reconcile infrastructure that drifted from its Terraform definition](00%20-%20Top%20Questions/037%20-%20How%20would%20you%20reconcile%20infrastructure%20that%20drifted%20from%20its%20Terraform%20definitio.md) · Easy
- [What is terraform import used for](00%20-%20Top%20Questions/038%20-%20What%20is%20terraform%20import%20used%20for.md) · Easy
- [What is the difference between terraform import and writing the resource block manually](00%20-%20Top%20Questions/039%20-%20What%20is%20the%20difference%20between%20terraform%20import%20and%20writing%20the%20resource%20block%20m.md) · Easy
- [What is a Terraform backend](00%20-%20Top%20Questions/040%20-%20What%20is%20a%20Terraform%20backend.md) · Easy
- [What is the difference between a backend and a provider](00%20-%20Top%20Questions/041%20-%20What%20is%20the%20difference%20between%20a%20backend%20and%20a%20provider.md) · Easy
- [What is the purpose of terraform init](00%20-%20Top%20Questions/042%20-%20What%20is%20the%20purpose%20of%20terraform%20init.md) · Easy
- [What does terraform init actually do under the hood](00%20-%20Top%20Questions/043%20-%20What%20does%20terraform%20init%20actually%20do%20under%20the%20hood.md) · Easy
- [What is the .terraform directory used for](00%20-%20Top%20Questions/044%20-%20What%20is%20the%20.terraform%20directory%20used%20for.md) · Medium
- [What is a provider version constraint and why does it matter](00%20-%20Top%20Questions/045%20-%20What%20is%20a%20provider%20version%20constraint%20and%20why%20does%20it%20matter.md) · Medium
- [What is the difference between pinning an exact version and using a version range](00%20-%20Top%20Questions/046%20-%20What%20is%20the%20difference%20between%20pinning%20an%20exact%20version%20and%20using%20a%20version%20rang.md) · Medium
- [What is a Terraform lock file and what does it guarantee](00%20-%20Top%20Questions/047%20-%20What%20is%20a%20Terraform%20lock%20file%20and%20what%20does%20it%20guarantee.md) · Medium
- [How does Terraform build a dependency graph between resources](00%20-%20Top%20Questions/048%20-%20How%20does%20Terraform%20build%20a%20dependency%20graph%20between%20resources.md) · Medium
- [What is an implicit dependency versus an explicit depends_on](00%20-%20Top%20Questions/049%20-%20What%20is%20an%20implicit%20dependency%20versus%20an%20explicit%20depends_on.md) · Medium
- [When would you need to use depends_on explicitly](00%20-%20Top%20Questions/050%20-%20When%20would%20you%20need%20to%20use%20depends_on%20explicitly.md) · Medium
- [What is the difference between a sensitive variable and a regular variable](00%20-%20Top%20Questions/051%20-%20What%20is%20the%20difference%20between%20a%20sensitive%20variable%20and%20a%20regular%20variable.md) · Medium
- [How does Terraform handle sensitive values in state and in plan output](00%20-%20Top%20Questions/052%20-%20How%20does%20Terraform%20handle%20sensitive%20values%20in%20state%20and%20in%20plan%20output.md) · Medium
- [What is the risk of storing Terraform state with secrets in plaintext](00%20-%20Top%20Questions/053%20-%20What%20is%20the%20risk%20of%20storing%20Terraform%20state%20with%20secrets%20in%20plaintext.md) · Medium
- [How would you manage secrets that Terraform needs without hardcoding them](00%20-%20Top%20Questions/054%20-%20How%20would%20you%20manage%20secrets%20that%20Terraform%20needs%20without%20hardcoding%20them.md) · Medium
- [What is the difference between Terraform Cloud and open source Terraform](00%20-%20Top%20Questions/055%20-%20What%20is%20the%20difference%20between%20Terraform%20Cloud%20and%20open%20source%20Terraform.md) · Medium
- [What is a remote backend versus Terraform Cloud's remote execution](00%20-%20Top%20Questions/056%20-%20What%20is%20a%20remote%20backend%20versus%20Terraform%20Cloud's%20remote%20execution.md) · Medium
- [What is a Terraform Registry](00%20-%20Top%20Questions/057%20-%20What%20is%20a%20Terraform%20Registry.md) · Medium
- [What is the difference between a public and a private module registry](00%20-%20Top%20Questions/058%20-%20What%20is%20the%20difference%20between%20a%20public%20and%20a%20private%20module%20registry.md) · Medium
- [How would you version and publish a reusable Terraform module](00%20-%20Top%20Questions/059%20-%20How%20would%20you%20version%20and%20publish%20a%20reusable%20Terraform%20module.md) · Medium
- [What is the difference between a resource's id and its Terraform resource address](00%20-%20Top%20Questions/060%20-%20What%20is%20the%20difference%20between%20a%20resource's%20id%20and%20its%20Terraform%20resource%20addres.md) · Medium
- [What does terraform state list show you](00%20-%20Top%20Questions/061%20-%20What%20does%20terraform%20state%20list%20show%20you.md) · Medium
- [What is terraform state mv used for](00%20-%20Top%20Questions/062%20-%20What%20is%20terraform%20state%20mv%20used%20for.md) · Medium
- [What is terraform state rm and when would you use it carefully](00%20-%20Top%20Questions/063%20-%20What%20is%20terraform%20state%20rm%20and%20when%20would%20you%20use%20it%20carefully.md) · Medium
- [How would you rename a resource in Terraform without destroying and recreating it](00%20-%20Top%20Questions/064%20-%20How%20would%20you%20rename%20a%20resource%20in%20Terraform%20without%20destroying%20and%20recreating%20i.md) · Medium
- [What is the difference between renaming a resource in code and moving it in state](00%20-%20Top%20Questions/065%20-%20What%20is%20the%20difference%20between%20renaming%20a%20resource%20in%20code%20and%20moving%20it%20in%20stat.md) · Medium
- [What is a moved block in newer Terraform versions](00%20-%20Top%20Questions/066%20-%20What%20is%20a%20moved%20block%20in%20newer%20Terraform%20versions.md) · Medium
- [How would you split a large monolithic Terraform configuration into smaller modules](00%20-%20Top%20Questions/067%20-%20How%20would%20you%20split%20a%20large%20monolithic%20Terraform%20configuration%20into%20smaller%20modu.md) · Medium
- [What is the difference between a Terraform module and a Terraform workspace for environment separation](00%20-%20Top%20Questions/068%20-%20What%20is%20the%20difference%20between%20a%20Terraform%20module%20and%20a%20Terraform%20workspace%20for%20.md) · Medium
- [How would you structure Terraform code for multiple environments like dev staging and prod](00%20-%20Top%20Questions/069%20-%20How%20would%20you%20structure%20Terraform%20code%20for%20multiple%20environments%20like%20dev%20stagin.md) · Medium
- [What is the difference between using workspaces versus separate directories per environment](00%20-%20Top%20Questions/070%20-%20What%20is%20the%20difference%20between%20using%20workspaces%20versus%20separate%20directories%20per%20.md) · Medium
- [What is a Terraform plan file and why would you save it before applying](00%20-%20Top%20Questions/071%20-%20What%20is%20a%20Terraform%20plan%20file%20and%20why%20would%20you%20save%20it%20before%20applying.md) · Medium
- [How would you set up a CI pipeline that runs terraform plan on pull requests](00%20-%20Top%20Questions/072%20-%20How%20would%20you%20set%20up%20a%20CI%20pipeline%20that%20runs%20terraform%20plan%20on%20pull%20requests.md) · Medium
- [What is the difference between running Terraform locally versus through a CI pipeline](00%20-%20Top%20Questions/073%20-%20What%20is%20the%20difference%20between%20running%20Terraform%20locally%20versus%20through%20a%20CI%20pip.md) · Medium
- [How would you prevent someone from manually applying Terraform outside of CI](00%20-%20Top%20Questions/074%20-%20How%20would%20you%20prevent%20someone%20from%20manually%20applying%20Terraform%20outside%20of%20CI.md) · Medium
- [What is policy as code and how does it apply to Terraform](00%20-%20Top%20Questions/075%20-%20What%20is%20policy%20as%20code%20and%20how%20does%20it%20apply%20to%20Terraform.md) · Medium
- [What is the difference between Sentinel and OPA for Terraform policy enforcement](00%20-%20Top%20Questions/076%20-%20What%20is%20the%20difference%20between%20Sentinel%20and%20OPA%20for%20Terraform%20policy%20enforcement.md) · Medium
- [How would you enforce tagging standards across all Terraform managed resources](00%20-%20Top%20Questions/077%20-%20How%20would%20you%20enforce%20tagging%20standards%20across%20all%20Terraform%20managed%20resources.md) · Medium
- [What is a dynamic block in Terraform and when would you use one](00%20-%20Top%20Questions/078%20-%20What%20is%20a%20dynamic%20block%20in%20Terraform%20and%20when%20would%20you%20use%20one.md) · Medium
- [What is the difference between a dynamic block and count for repeated nested blocks](00%20-%20Top%20Questions/079%20-%20What%20is%20the%20difference%20between%20a%20dynamic%20block%20and%20count%20for%20repeated%20nested%20blo.md) · Medium
- [What is the difference between a map variable and an object variable type](00%20-%20Top%20Questions/080%20-%20What%20is%20the%20difference%20between%20a%20map%20variable%20and%20an%20object%20variable%20type.md) · Medium
- [What is type constraint validation in Terraform variables](00%20-%20Top%20Questions/081%20-%20What%20is%20type%20constraint%20validation%20in%20Terraform%20variables.md) · Medium
- [How would you validate that a variable value matches an expected pattern](00%20-%20Top%20Questions/082%20-%20How%20would%20you%20validate%20that%20a%20variable%20value%20matches%20an%20expected%20pattern.md) · Medium
- [What is the difference between terraform fmt and terraform validate](00%20-%20Top%20Questions/083%20-%20What%20is%20the%20difference%20between%20terraform%20fmt%20and%20terraform%20validate.md) · Medium
- [What does terraform validate actually check versus what terraform plan checks](00%20-%20Top%20Questions/084%20-%20What%20does%20terraform%20validate%20actually%20check%20versus%20what%20terraform%20plan%20checks.md) · Medium
- [How would you test Terraform modules before using them in production](00%20-%20Top%20Questions/085%20-%20How%20would%20you%20test%20Terraform%20modules%20before%20using%20them%20in%20production.md) · Medium
- [What is Terratest and what problem does it solve](00%20-%20Top%20Questions/086%20-%20What%20is%20Terratest%20and%20what%20problem%20does%20it%20solve.md) · Medium
- [What is the difference between unit testing and integration testing for infrastructure code](00%20-%20Top%20Questions/087%20-%20What%20is%20the%20difference%20between%20unit%20testing%20and%20integration%20testing%20for%20infrastr.md) · Medium
- [How would you handle a Terraform apply that partially failed halfway through](00%20-%20Top%20Questions/088%20-%20How%20would%20you%20handle%20a%20Terraform%20apply%20that%20partially%20failed%20halfway%20through.md) · Medium
- [What happens to already created resources if terraform apply fails midway](00%20-%20Top%20Questions/089%20-%20What%20happens%20to%20already%20created%20resources%20if%20terraform%20apply%20fails%20midway.md) · Medium
- [How would you safely refactor a Terraform module used by many environments](00%20-%20Top%20Questions/090%20-%20How%20would%20you%20safely%20refactor%20a%20Terraform%20module%20used%20by%20many%20environments.md) · Medium
- [What is the blast radius of a Terraform change and how do you minimize it](00%20-%20Top%20Questions/091%20-%20What%20is%20the%20blast%20radius%20of%20a%20Terraform%20change%20and%20how%20do%20you%20minimize%20it.md) · Medium
- [How would you design Terraform code to avoid accidentally destroying production resources](00%20-%20Top%20Questions/092%20-%20How%20would%20you%20design%20Terraform%20code%20to%20avoid%20accidentally%20destroying%20production%20.md) · Medium
- [What is the difference between a target apply and a full apply](00%20-%20Top%20Questions/093%20-%20What%20is%20the%20difference%20between%20a%20target%20apply%20and%20a%20full%20apply.md) · Medium
- [When would you use terraform apply -target and why is it discouraged generally](00%20-%20Top%20Questions/094%20-%20When%20would%20you%20use%20terraform%20apply%20-target%20and%20why%20is%20it%20discouraged%20generally.md) · Medium
- [How would you migrate state from a local backend to a remote backend safely](00%20-%20Top%20Questions/095%20-%20How%20would%20you%20migrate%20state%20from%20a%20local%20backend%20to%20a%20remote%20backend%20safely.md) · Medium
- [What is state file corruption and how would you recover from it](00%20-%20Top%20Questions/096%20-%20What%20is%20state%20file%20corruption%20and%20how%20would%20you%20recover%20from%20it.md) · Hard
- [How would you handle merging state after two teams built infrastructure separately](00%20-%20Top%20Questions/097%20-%20How%20would%20you%20handle%20merging%20state%20after%20two%20teams%20built%20infrastructure%20separate.md) · Hard
- [What is a null_resource used for in Terraform](00%20-%20Top%20Questions/098%20-%20What%20is%20a%20null_resource%20used%20for%20in%20Terraform.md) · Hard
- [What is the difference between a null_resource and a proper provider resource](00%20-%20Top%20Questions/099%20-%20What%20is%20the%20difference%20between%20a%20null_resource%20and%20a%20proper%20provider%20resource.md) · Hard
- [How would you use Terraform to manage resources across multiple cloud providers](00%20-%20Top%20Questions/100%20-%20How%20would%20you%20use%20Terraform%20to%20manage%20resources%20across%20multiple%20cloud%20providers.md) · Hard
- [What is the difference between a multi provider configuration and a multi region configuration](00%20-%20Top%20Questions/101%20-%20What%20is%20the%20difference%20between%20a%20multi%20provider%20configuration%20and%20a%20multi%20region.md) · Hard
- [How would you alias a provider to manage resources in two regions](00%20-%20Top%20Questions/102%20-%20How%20would%20you%20alias%20a%20provider%20to%20manage%20resources%20in%20two%20regions.md) · Hard
- [What is the for expression in Terraform used for](00%20-%20Top%20Questions/103%20-%20What%20is%20the%20for%20expression%20in%20Terraform%20used%20for.md) · Hard
- [What is the difference between a for expression and a for_each meta argument](00%20-%20Top%20Questions/104%20-%20What%20is%20the%20difference%20between%20a%20for%20expression%20and%20a%20for_each%20meta%20argument.md) · Hard
- [How would you conditionally create a resource only in certain environments](00%20-%20Top%20Questions/105%20-%20How%20would%20you%20conditionally%20create%20a%20resource%20only%20in%20certain%20environments.md) · Hard
- [What is the ternary conditional syntax in Terraform used for](00%20-%20Top%20Questions/106%20-%20What%20is%20the%20ternary%20conditional%20syntax%20in%20Terraform%20used%20for.md) · Hard
- [How would you handle secrets rotation for infrastructure managed by Terraform](00%20-%20Top%20Questions/107%20-%20How%20would%20you%20handle%20secrets%20rotation%20for%20infrastructure%20managed%20by%20Terraform.md) · Hard
- [What is the relationship between Terraform and a secrets manager like Vault](00%20-%20Top%20Questions/108%20-%20What%20is%20the%20relationship%20between%20Terraform%20and%20a%20secrets%20manager%20like%20Vault.md) · Hard
- [How would you integrate Terraform with an external secrets manager at apply time](00%20-%20Top%20Questions/109%20-%20How%20would%20you%20integrate%20Terraform%20with%20an%20external%20secrets%20manager%20at%20apply%20time.md) · Hard
- [What is the difference between build time and apply time secret injection](00%20-%20Top%20Questions/110%20-%20What%20is%20the%20difference%20between%20build%20time%20and%20apply%20time%20secret%20injection.md) · Hard
- [How would you audit who ran which Terraform apply and when](00%20-%20Top%20Questions/111%20-%20How%20would%20you%20audit%20who%20ran%20which%20Terraform%20apply%20and%20when.md) · Hard
- [What is the difference between Terraform Cloud's run history and a plain CI log](00%20-%20Top%20Questions/112%20-%20What%20is%20the%20difference%20between%20Terraform%20Cloud's%20run%20history%20and%20a%20plain%20CI%20log.md) · Hard
- [How would you design a rollback strategy for a bad Terraform apply](00%20-%20Top%20Questions/113%20-%20How%20would%20you%20design%20a%20rollback%20strategy%20for%20a%20bad%20Terraform%20apply.md) · Hard
- [What is the difference between reverting code and running terraform destroy](00%20-%20Top%20Questions/114%20-%20What%20is%20the%20difference%20between%20reverting%20code%20and%20running%20terraform%20destroy.md) · Hard
- [How would you handle a resource that Terraform wants to replace but cannot due to a dependency](00%20-%20Top%20Questions/115%20-%20How%20would%20you%20handle%20a%20resource%20that%20Terraform%20wants%20to%20replace%20but%20cannot%20due%20t.md) · Hard
- [What causes a resource replacement instead of an in place update in Terraform](00%20-%20Top%20Questions/116%20-%20What%20causes%20a%20resource%20replacement%20instead%20of%20an%20in%20place%20update%20in%20Terraform.md) · Hard
- [What is the difference between update in place and force new resource](00%20-%20Top%20Questions/117%20-%20What%20is%20the%20difference%20between%20update%20in%20place%20and%20force%20new%20resource.md) · Hard
- [How would you manage a large number of similar resources without duplicating code](00%20-%20Top%20Questions/118%20-%20How%20would%20you%20manage%20a%20large%20number%20of%20similar%20resources%20without%20duplicating%20cod.md) · Hard
- [What is the difference between a module composed of many resources and a single large resource block](00%20-%20Top%20Questions/119%20-%20What%20is%20the%20difference%20between%20a%20module%20composed%20of%20many%20resources%20and%20a%20single%20.md) · Hard
- [How would you structure remote state so one team's changes do not affect another's blast radius](00%20-%20Top%20Questions/120%20-%20How%20would%20you%20structure%20remote%20state%20so%20one%20team's%20changes%20do%20not%20affect%20another.md) · Hard
- [What is a data source's refresh behavior and how does it affect plan output](00%20-%20Top%20Questions/121%20-%20What%20is%20a%20data%20source's%20refresh%20behavior%20and%20how%20does%20it%20affect%20plan%20output.md) · Hard
- [How would you handle Terraform managing resources that were originally created manually](00%20-%20Top%20Questions/122%20-%20How%20would%20you%20handle%20Terraform%20managing%20resources%20that%20were%20originally%20created%20m.md) · Hard
