<!-- cicd-structure-v2 -->
# Task 2: CD pipeline

![Task 2 CD](https://github.com/mustafaDev07/Devops-Learning/actions/workflows/task-2-cd.yaml/badge.svg)

## The task

Build a simple CD workflow that updates an environment automatically. For example, build a Docker image and push it somewhere.

## What I built

A workflow that builds the Docker image for the [Task 1 app](../task-1) and publishes it to GitHub Container Registry (GHCR). It reuses the Task 1 app and Dockerfile, so this folder only holds my notes.

The pipeline is [`.github/workflows/task-2-cd.yaml`](../../.github/workflows/task-2-cd.yaml). The YAML is also in the [main README](../README.md#pipeline-yaml-files).

## What the pipeline does

It runs when a push to `main` changes anything in `cicd/task-1`, and I can also start it by hand from the Actions tab. Its steps:

1. **Check out the code.**
2. **Log in to GHCR** with the `GITHUB_TOKEN` that GitHub gives every run, so there are no passwords or secrets to store.
3. **Build and push** the image from `cicd/task-1`, with two tags:
   - `latest`, which always points at the newest build.
   - The commit SHA, which identifies exactly which commit produced the image and lets me roll back.

The job has `packages: write` permission and nothing more, so it can publish an image but can't change anything else.

## CI versus CD

| | Task 1 (CI) | Task 2 (CD) |
|---|---|---|
| Question it answers | Is this change safe? | Can I publish this change? |
| Builds the image? | Yes, to check that it builds | Yes, and publishes it |
| Pushes anywhere? | No | Yes, to GHCR |

## Pull and run the image

```bash
docker pull ghcr.io/mustafadev07/small-app:latest
docker run --rm -p 5000:5000 ghcr.io/mustafadev07/small-app:latest
```

If the pull is refused, check the package's visibility in its settings on GitHub. Image names must be all lowercase, which is why my username appears as `mustafadev07`.

## Screenshots

The screenshots are in the [main README](../README.md#screenshots).

## What I'd improve

At the moment this workflow publishes even if the Task 1 checks would fail. The next step is to make it wait for CI to pass, so a broken commit never gets published. That is also the shape of the pipeline in the ECS project.

## Issues I hit

_Write each one as: what I saw, why it happened, how I fixed it._

## What I learnt

_Write a few lines in your own words._
