# What is the difference between an ARM template and Bicep

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-an-arm-template-and-bicep

#### **Interviewer:**

What is the difference between an ARM template and Bicep?

#### **Himanshu:**

An ARM template is a verbose JSON based format defining Azure infrastructure as code that Resource Manager processes directly.

Bicep is a newer more concise language that compiles down to ARM templates while being far easier to write and read.

#### **Interviewer:**

Why did Microsoft introduce Bicep given that ARM templates already worked for defining infrastructure as code?

#### **Himanshu:**

- Raw JSON ARM templates are notoriously verbose and difficult to read or write by hand
- Bicep's cleaner syntax significantly improves developer experience while still compiling to the same underlying ARM format
- That improvement addressed years of accumulated developer frustration with the raw JSON template format

#### **Interviewer:**

Since Bicep compiles down to ARM templates does that mean it has any functional limitations compared to writing raw ARM directly?

#### **Himanshu:**

Bicep supports the full ARM template feature set so there is essentially no functional limitation compared to writing raw JSON.

That full parity is exactly why most teams see no reason to write raw ARM templates by hand anymore.

#### **Interviewer:**

Would you recommend a new project use Bicep or ARM templates directly for defining its infrastructure as code?

#### **Himanshu:**

Bicep for any new project given its dramatically better developer experience with no real functional tradeoff involved.

Raw ARM templates today are mostly relevant for understanding legacy code rather than being the recommended starting point.

#### **Interviewer:**

Have you migrated an existing ARM template based project to Bicep and seen a real improvement in maintainability?

#### **Himanshu:**

Yes a team maintaining sprawling JSON ARM templates found even small changes tedious and error prone to make correctly.

Migrating to Bicep dramatically improved readability and made routine changes far faster and less error prone than before.

That migration is a good example of a tooling upgrade paying for itself quickly through improved day to day developer experience.
