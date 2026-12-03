# How would you set up a CI CD pipeline that deploys a container to Cloud Run automatically

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-how-would-you-set-up-a-ci-cd-pipeline-that-deploys-a-container-to-cloud-run-automatically

#### **Interviewer:**

How would you set up a CI CD pipeline that deploys a container to Cloud Run automatically?

#### **Himanshu:**

Configure a Cloud Build trigger on the source repository that builds the container pushes it to Artifact Registry then deploys it to Cloud Run.

That sequence keeps every merge automatically flowing through build and deploy without any manual intervention required.

#### **Interviewer:**

Why does automating that full sequence from build through deploy matter compared to manually running each step separately?

#### **Himanshu:**

- A manual sequence depends on someone remembering to run each step correctly in the right order
- Automating it guarantees the same tested container image is what gets deployed to Cloud Run
- That guarantee removes a whole class of human error from the deployment process

#### **Interviewer:**

What would happen if the container build step succeeded but the push to Artifact Registry silently failed before deployment?

#### **Himanshu:**

The pipeline should fail the entire run rather than proceeding to deploy an image that was never pushed successfully.

Treating each step's success as a gate for the next prevents a broken pipeline from silently deploying an incomplete or missing image.

#### **Interviewer:**

Would you deploy directly to production on every single merge or introduce a staging step first?

#### **Himanshu:**

Introduce staging first for anything beyond a low risk service since direct production deployment on every merge carries real risk.

A staging step with basic verification catches problems before they reach real users rather than after.

#### **Interviewer:**

Have you built a real Cloud Build to Cloud Run pipeline and seen it catch a problem before it reached production?

#### **Himanshu:**

Yes a pipeline's staging deployment step failed its health check before the same broken build could reach production.

That staging gate caught a configuration issue that would otherwise have caused a real outage if deployed directly.

It reinforced why the staging step earns its place in the pipeline rather than being skipped for speed.
