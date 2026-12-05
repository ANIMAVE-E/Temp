# End-to-End Pipeline

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Terminal File Editing, Repository Cloning, File Creation, Directory Creation, Image Builds, Image Publishing, Registry Authentication |
| Lab page | [https://labex.io/labs/end-to-end-pipeline-636758](https://labex.io/labs/end-to-end-pipeline-636758) |

> In this challenge, you will build a complete GitHub Actions CI/CD pipeline. You will integrate testing, artifact building, and simulated deployment into a single unified workflow.

## Steps

1. Introduction
2. Implement CI *(checked)*
3. Implement Build and Deploy *(checked)*
4. Summary

---

## 1. Introduction

You have just joined a fast-paced startup as a DevOps Engineer. The team has been running tests manually and passing build artifacts around on USB drives. It's time to professionalize their workflow.

Your mission is to build a robust **End-to-End CI/CD Pipeline** using GitHub Actions.

This pipeline must automatically:

1. **Test**: Verify the code quality (CI).
2. **Build**: Package the application into a Docker container.
3. **Deploy**: Simulate a deployment to a staging server.

You will utilize all the skills you've learned: defining workflows, using actions, building artifacts, and managing dependencies between jobs.

## 2. Implement CI

Your first task is to ensure the application source code is ready and set up the **Continuous Integration (CI)** workflow.

We will use the same `github-actions-basics` repository from previous labs.

```bash
cd ~/project
git clone https://github.com/your-username/github-actions-basics.git
```

Replace `your-username` with your GitHub username.

### Tasks

Clone your `github-actions-basics` repository into `~/project`, make sure the project files and test are in a working state, and create `.github/workflows/end-to-end-challenge.yml` with a `ci` job that installs dependencies and runs the tests.

### Requirements

- **Files**: `Dockerfile` and `package.json` must exist in `~/project/github-actions-basics`.
- **Workflow**: `.github/workflows/end-to-end-challenge.yml` must contain a `ci` job.
- **Runtime**: The `ci` job must run on `ubuntu-latest`.
- **Node Version**: The workflow must set up Node.js 16.
- **Action**: The job must run `npm install` and `npm test`.

### Examples

When you successfully run the pipeline, the **ci** job logs in the "Actions" tab should look like this:

```text
> pipeline-demo@1.0.0 test
> jest

 PASS  ./index.test.js
  ✓ adds 1 + 2 to equal 3 (2 ms)

Test Suites: 1 passed, 1 total
Tests:       1 passed, 1 total
Snapshots:   0 total
Time:        0.245 s
Ran all test suites.
```

### Hints

<details>
<summary>Missing package.json or Dockerfile?</summary>

If your repository does not already contain the project files from the earlier labs, recreate the missing files before you write the workflow.

**package.json**:

```json
{
  "name": "demo",
  "scripts": { "test": "jest" },
  "dependencies": { "jest": "^29.0.0" }
}
```

**Dockerfile**:

```dockerfile
FROM node:16-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
CMD ["node", "index.js"]
```

</details>

<details>
<summary>Workflow Trigger</summary>

The workflow must run automatically when code is pushed to the repository.

</details>

*This step is checked by the lab.*

## 3. Implement Build and Deploy

Now that testing is automated, let's complete the pipeline with **Continuous Deployment (CD)**.

You will add two more jobs: `build` (to create the Docker artifact) and `deploy` (to release it). These jobs must happen strictly **after** the tests pass.

### Tasks

Edit `.github/workflows/end-to-end-challenge.yml` to add a `build` job that runs after `ci` and a `deploy` job that runs after `build`.

### Requirements

- **Dependencies**: `build` needs `ci`; `deploy` needs `build`.
- **Permissions**: `build` job needs `packages: write`.
- **Actions**: Use `docker/login-action` and `docker/build-push-action`.
- **Simulation**: The deploy step can just use `echo` commands.

### Examples

For the **Deploy** job, the logs in the "Actions" tab should eventually show the successful simulation:

```text
Deploying application...
Restarting server...
```

And your workflow visualization should look like a straight line:

`ci` --> `build` --> `deploy`

![workflow](../../../images/636758/20260122-08-30-14-LNsr7EXE.png)

### Hints

<details>
<summary>Docker Actions Reference</summary>

Use the Docker login and build actions in the `build` job. Adapt the syntax to fit the workflow file you already created.

```yaml
- uses: docker/login-action@v2
  with:
    registry: ghcr.io
    username: ${{ github.actor }}
    password: ${{ secrets.GITHUB_TOKEN }}
- uses: docker/build-push-action@v4
  with:
    context: .
    push: true
    tags: ghcr.io/${{ github.repository }}/app:latest
```

</details>

*This step is checked by the lab.*

## 4. Summary

Congratulations! You have successfully architected a complete **End-to-End Pipeline**.

You have combined all the key modules:

1. **CI**: Automated testing ensures no broken code is ever promoted.
2. **Build**: Successful code is strictly packaged into Docker containers (Artifacts).
3. **CD**: Artifacts are automatically deployed (simulated) to the server.

You also used **Dependencies** (`needs`) to orchestrate the flow. This prevents a deployment from happening if the tests fail or the build breaks. This is the foundation of modern DevOps automation.

