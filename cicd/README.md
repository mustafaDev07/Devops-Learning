<!-- cicd-structure-v2 -->
# CI/CD with GitHub Actions

![Task 1 CI](https://github.com/mustafaDev07/Devops-Learning/actions/workflows/task-1-ci.yaml/badge.svg)
![Task 2 CD](https://github.com/mustafaDev07/Devops-Learning/actions/workflows/task-2-cd.yaml/badge.svg)

Two tasks from the CoderCo CI/CD course: Task 1 builds a CI pipeline, and Task 2 adds a CD pipeline. Everything I did before the tasks (the course labs, my custom action and the mistakes along the way) is in [learning](learning/README.md).

## What's in this folder

```
cicd/
├── README.md        this page
├── task-1/          a small Flask app that Task 1's pipeline checks
├── task-2/          notes for Task 2, which publishes that app as a Docker image
├── any-scripts/     helper scripts
├── screenshots/     proof that the pipelines pass
└── learning/        my earlier labs and notes
```

The workflow files are not in this folder. GitHub only reads workflows from `.github/workflows/` at the root of the repo, so they live in [`.github/workflows`](../.github/workflows).

## What I built

**Task 1: a CI pipeline.** A small Flask API ([task-1](task-1)) with unit tests and a Dockerfile. On every pull request, and on every push to `main`, a pipeline lints the code, runs the tests on Python 3.10, 3.11 and 3.12, and checks that the Docker image builds. [Full notes](task-1/README.md).

**Task 2: a CD pipeline.** A pipeline that builds the Task 1 app's Docker image and publishes it to GitHub Container Registry whenever the app changes on `main`. It logs in with the `GITHUB_TOKEN` GitHub provides, so there are no stored passwords. [Full notes](task-2/README.md).

**Helper scripts** in [any-scripts](any-scripts):

| Script | What it does |
|---|---|
| `run-checks.sh` | Runs the Task 1 checks (lint, tests, Docker build) on my machine before I push |
| `add-screenshots.sh` | Swaps the "Screenshot pending" lines in the READMEs for the real images once I've saved them |

## Pipeline YAML files

### Task 1: [`task-1-ci.yaml`](../.github/workflows/task-1-ci.yaml)

```yaml
name: Task 1 - CI

on:
  push:
    branches: [main]
  pull_request:

defaults:
  run:
    working-directory: cicd/task-1

jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
      - name: Install flake8
        run: pip install flake8
      - name: Lint
        run: flake8 . --max-line-length=100

  test:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        python-version: ["3.10", "3.11", "3.12"]
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: ${{ matrix.python-version }}
      - name: Install dependencies
        run: pip install -r requirements.txt
      - name: Run tests
        run: python -m unittest discover -v

  docker-build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Build image (no push)
        run: docker build -t small-app:ci .
```

### Task 2: [`task-2-cd.yaml`](../.github/workflows/task-2-cd.yaml)

```yaml
name: Task 2 - CD

on:
  push:
    branches: [main]
    paths:
      - "cicd/task-1/**"
      - ".github/workflows/task-2-cd.yaml"
  workflow_dispatch:

permissions:
  contents: read
  packages: write

jobs:
  publish:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Log in to GitHub Container Registry
        uses: docker/login-action@v3
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}

      - name: Build and push
        uses: docker/build-push-action@v6
        with:
          context: cicd/task-1
          push: true
          tags: |
            ghcr.io/mustafadev07/small-app:latest
            ghcr.io/mustafadev07/small-app:${{ github.sha }}
```

## Screenshots

### Task 1: checks passing on a pull request

_Screenshot pending._ <!--shot:screenshots/task-1-passing.png|Task 1 pipeline passing-->

### Task 1: the pipeline catching a problem

_Screenshot pending._ <!--shot:screenshots/task-1-failing.png|Task 1 pipeline failing on purpose-->

### Task 2: image published

_Screenshot pending._ <!--shot:screenshots/task-2-passing.png|Task 2 pipeline passing-->

### Task 2: the image on GitHub Container Registry

_Screenshot pending._ <!--shot:screenshots/task-2-package.png|Task 2 image in GitHub Container Registry-->

## What I learnt

- **CI and CD answer different questions.** CI asks whether a change is safe, by linting, testing and building it. CD publishes it. Task 1 never pushes an image, and Task 2 does.
- **A pipeline is just commands on a clean machine.** If a job fails, I run the same commands locally and get the same error. That is why I wrote `run-checks.sh`.
- **A matrix runs the same job on several versions at once.** My tests run on Python 3.10, 3.11 and 3.12 in parallel.
- **Pull requests are where CI earns its keep.** A red check on the PR stops a broken change before it reaches `main`.
- **No stored secrets.** The `GITHUB_TOKEN` is created for each run and expires afterwards. I give the job `packages: write` and nothing more.
- **Tag images with the commit SHA as well as `latest`.** `latest` moves with every build, and the SHA tells me exactly which commit an image came from.
- **Workflows only load from `.github/workflows/` at the repo root.** Paths inside them are relative to the root, not to wherever my terminal was.
- **A red pipeline is the pipeline working.** It caught a real bug before anything shipped.

## Issues I solved

The ones from the course lab pipeline are below. The full list, with more detail, is in [learning](learning/README.md#what-went-wrong-and-how-i-fixed-it).

| What I saw | Why it happened | Fix |
|---|---|---|
| Actions tab showed "Get started" and no workflow | The file was in a subfolder, not the repo root | Move it to the root `.github/workflows/` |
| Jobs named `build (3.1)` | YAML read `3.10` as a number | Quote the versions: `["3.10", "3.11", "3.12"]` |
| `cd: chapter4: No such file or directory` | Steps run from the repo root, and the project was in a subfolder | Use the path from the root |
| `No matching distribution found for unittest` | `unittest` is built into Python and I'd listed it in `requirements.txt` | Delete that line |
| `'Hello World' != 'Hello, World!'` | A real bug, plus a file I hadn't saved | Fix the code, save it, run the tests locally, then push |
| Other matrix jobs showed "cancelled" | One failed job cancels the rest by default (fail-fast) | Find the one red job and read its first error |

Task 1 and Task 2 issues are in each task's own README under "Issues I hit".
