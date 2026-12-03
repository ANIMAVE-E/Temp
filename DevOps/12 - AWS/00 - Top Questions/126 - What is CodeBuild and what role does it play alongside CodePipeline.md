# What is CodeBuild and what role does it play alongside CodePipeline

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-codebuild-and-what-role-does-it-play-alongside-codepipeline

#### **Interviewer:**

What is CodeBuild and what role does it play alongside CodePipeline?

#### **Himanshu:**

CodeBuild is AWS's managed build service compiling code running tests and producing deployable artifacts.

Within CodePipeline it typically serves as the build stage transforming source code into something ready for the deploy stage.

#### **Interviewer:**

Why does having a dedicated managed build service matter compared to running build steps directly inside the pipeline orchestrator itself?

#### **Himanshu:**

- CodeBuild provides isolated managed compute specifically for the build process without needing self managed build servers
- Separating build concerns from orchestration keeps each piece of the pipeline focused on its own specific role
- That separation makes it easier to reuse or reconfigure the build step independently of the rest of the pipeline

#### **Interviewer:**

What would a typical CodeBuild build specification define for a real application build process?

#### **Himanshu:**

Install dependencies run tests compile the application and package the resulting artifact for the next pipeline stage.

That specification is defined in a build spec file checked into source control alongside the application code itself.

#### **Interviewer:**

Would you use CodeBuild outside of CodePipeline or is it always paired with that specific orchestrator?

#### **Himanshu:**

CodeBuild can run standalone or integrate with other CI CD tools rather than being exclusively tied to CodePipeline.

That flexibility means teams can adopt CodeBuild for builds even while using a different orchestration tool for the rest of the pipeline.

#### **Interviewer:**

Have you used CodeBuild as the build stage within a CodePipeline deployment and seen it simplify the overall pipeline?

#### **Himanshu:**

Yes replacing a self managed Jenkins build server with CodeBuild removed the operational burden of maintaining that build infrastructure.

The pipeline became simpler to reason about once build compute was fully managed rather than something the team had to maintain.

That change let the team focus on the actual build and test logic rather than the underlying build infrastructure itself.
