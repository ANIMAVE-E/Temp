# GitHub Actions Uploading Build Artifacts

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Terminal File Editing, Directory Creation, Repository Cloning, File Creation, npm Dependencies, Package Scripts, Staging Changes, Commit Creation, Pushing, Archive Operations |
| Lab page | [https://labex.io/labs/git-github-actions-uploading-build-artifacts-634770](https://labex.io/labs/git-github-actions-uploading-build-artifacts-634770) |

> In this lab, you will learn how to persist workflow data using build artifacts. You will configure a workflow to upload a build directory so it can be downloaded later.

## Steps

1. Introduction
2. Update workflow to generate a build file *(checked)* *(locked)*
3. Use actions/upload-artifact@v4 to upload the dist directory *(checked)* *(locked)*
4. Commit, push, and verify the artifact in the GitHub UI *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

In a Continuous Integration (CI) pipeline, one job often produces files (like compiled binaries, webpack bundles, or test reports) that you want to keep or share with other jobs. These files are called **artifacts**.

By default, the files created during a workflow run are lost when the run finishes. To persist them, you need to "upload" them as artifacts.

In this lab, you will modify your Node.js workflow to simulate a build process that creates a `dist` directory, and then use the `actions/upload-artifact` action to save that directory.

This lab builds on the repository you created in the previous labs. You will work with the `github-actions-demo` repository.

## 2. Update workflow to generate a build file

*Locked on the site. Needs LabEx Pro.*

## 3. Use actions/upload-artifact@v4 to upload the dist directory

*Locked on the site. Needs LabEx Pro.*

## 4. Commit, push, and verify the artifact in the GitHub UI

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

