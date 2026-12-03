# Why are provisioners considered a last resort in Terraform

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-why-are-provisioners-considered-a-last-resort-in-terraform

#### **Interviewer:**

Why are provisioners considered a last resort in Terraform rather than a normal everyday tool?

#### **Himanshu:**

Because they step outside Terraform's declarative model and introduce unpredictability.

Terraform cannot reliably track or reason about what a provisioner script did the way it can with a normal resource attribute.

#### **Interviewer:**

What specific failure modes make provisioners unreliable in practice?

#### **Himanshu:**

- Network connectivity issues between Terraform and the target resource during remote-exec
- A script that partially succeeds leaving the resource in an ambiguous state
- No native retry or idempotency guarantee the way normal resource operations have

#### **Interviewer:**

What does Terraform's own official guidance recommend instead of reaching for a provisioner?

#### **Himanshu:**

Using purpose built tools for configuration management or image baking rather than trying to make Terraform do that job itself.

Terraform's own documentation is explicit about this. Provisioners exist because sometimes there is no other option. Not because they are a recommended primary approach.

#### **Interviewer:**

Is there ever a legitimate case where a provisioner is the right tool despite these downsides?

#### **Himanshu:**

Yes for something one off and simple where setting up a whole separate tool would be disproportionate overhead.

Even then it is worth treating it as a deliberate tradeoff you are consciously accepting. Not a default first choice reached for out of convenience.

#### **Interviewer:**

Have you seen a team lean too heavily on provisioners and later regret that architectural choice?

#### **Himanshu:**

Yes a team built their entire deployment process around remote-exec provisioners running complex multi step application setup scripts.

As their infrastructure grew those provisioners became an increasingly fragile bottleneck with intermittent failures that were hard to debug and reproduce reliably.

They eventually rebuilt that whole flow around proper image baking and a dedicated configuration management tool which was a meaningfully larger effort than if they had avoided that provisioner heavy pattern from the start.
