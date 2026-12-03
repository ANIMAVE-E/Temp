# How do you reference an output from one module in another

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-do-you-reference-an-output-from-one-module-in-another

#### **Interviewer:**

How do you reference an output from one module inside another module or the root configuration?

#### **Himanshu:**

Through module dot the module's local name dot the output name.

That reference resolves to whatever value that module's output block computed after it was applied.

#### **Interviewer:**

Does Terraform know to apply the module producing the output before the module consuming it?

#### **Himanshu:**

- Yes referencing a module's output creates an implicit dependency
- Terraform automatically orders the apply so the producing module runs first
- You never need to manually specify that ordering yourself for this kind of reference

#### **Interviewer:**

What would happen if you tried referencing an output from a module that had not been applied yet in a fresh configuration?

#### **Himanshu:**

Terraform's dependency graph would naturally handle this by creating that module's resources first during the same apply.

The output would simply not have a known value during plan until the producing module's resources are created but Terraform handles that ordering transparently for you.

#### **Interviewer:**

Can you reference an output from a module in a completely separate Terraform configuration rather than the same one?

#### **Himanshu:**

Not directly through this same module reference syntax since that only works within one configuration's own module tree.

For a separate configuration you would instead read that value through a remote state data source pointing at the other configuration's state backend.

#### **Interviewer:**

Have you used cross module output references to wire together a complex multi module configuration?

#### **Himanshu:**

Yes a networking module's output subnet IDs fed directly into a compute module call as input variables within the same root configuration.

That chaining meant changing the networking module's subnet layout automatically flowed through to the compute module on the next apply without any manual coordination needed.

It felt like the configuration was self documenting since the module references themselves showed exactly how everything connected together.
