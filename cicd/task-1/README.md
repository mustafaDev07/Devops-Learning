<!-- cicd-structure-v2 -->
# Task 1: CI pipeline

![Task 1 CI](https://github.com/mustafaDev07/Devops-Learning/actions/workflows/task-1-ci.yaml/badge.svg)

## The task

Build a basic CI pipeline that runs checks automatically: linting, unit tests, Docker build checks and triggers on pull requests.

## What I built

A small Flask API, so the pipeline has something real to check.

| File | What it is |
|---|---|
| `app.py` | The API: `/` says hello, `/health` returns `{"status": "ok"}`, and `/add?a=2&b=3` adds two numbers |
| `test_app.py` | Unit tests for `add()` and for each route |
| `requirements.txt` | Flask and gunicorn, pinned |
| `Dockerfile` | Builds the app into an image that runs under gunicorn on port 5000 |

The pipeline is [`.github/workflows/task-1-ci.yaml`](../../.github/workflows/task-1-ci.yaml). The YAML is also in the [main README](../README.md#pipeline-yaml-files).

## What the pipeline does

It runs on every pull request and on every push to `main`. I limited `push` to `main` because a push to a branch with an open pull request would otherwise run the pipeline twice.

| Job | What it checks |
|---|---|
| `lint` | flake8 finds style problems and unused code |
| `test` | The unit tests run on Python 3.10, 3.11 and 3.12, in parallel |
| `docker-build` | The Dockerfile builds. The image is not pushed |

| The task asks for | How I covered it |
|---|---|
| Linting | The `lint` job |
| Unit tests | The `test` job |
| Docker build checks | The `docker-build` job |
| Triggers on pull requests | The `pull_request` trigger |

## Run it locally

From the repo root:

```bash
./cicd/any-scripts/run-checks.sh
```

That runs the same three checks as the pipeline. To try the app itself:

```bash
cd cicd/task-1
docker build -t small-app .
docker run --rm -p 5000:5000 small-app
curl localhost:5000/health
```

## Screenshots

The screenshots are in the [main README](../README.md#screenshots).

## Issues I hit

_Write each one as: what I saw, why it happened, how I fixed it._

## What I learnt

_Write a few lines in your own words._
