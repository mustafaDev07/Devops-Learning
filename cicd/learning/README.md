<!-- cicd-structure-v2 -->
# Learning notes: how I got to the tasks

Everything I did before Task 1 and Task 2, in one place: the course labs, my first pipeline, my custom action, and what went wrong along the way. For the tasks themselves, go back to the [main CI/CD README](../README.md).

## What's in this folder

```
cicd/learning/
├── README.md        this page
└── CICD-Labs/       CI/CD course labs (chapter2 to chapter4)
```

The pipeline for the labs is `.github/workflows/ci.yaml` at the repo root, and it runs the tests in `CICD-Labs/chapter4`. My custom action lives in its own repo, [coderco-custom](https://github.com/mustafaDev07/coderco-custom), because GitHub actions need `action.yml` at the root of their repo.

## What the pipeline does

Every push to GitHub triggers this:

```
push
 └─ 3 jobs in parallel (Python 3.10, 3.11, 3.12), each on a fresh Ubuntu machine
     ├─ checkout code
     ├─ set up Python
     ├─ install dependencies   (cicd/learning/CICD-Labs/chapter4/requirements.txt)
     ├─ run tests              (python -m unittest discover)
     └─ print "All tests passed" (only if everything before it passed)
```

This is the CI half of CI/CD: build, install and test automatically. The CD half comes in [Task 2](../task-2/README.md) and, later, the ECS project.

The workflow, `.github/workflows/ci.yaml`:

```yaml
name: Coderco Combined

on: [push]

jobs:
  build:
    runs-on: ubuntu-latest

    strategy:
      matrix:
        python-version: ["3.10", "3.11", "3.12"]

    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup python
        uses: actions/setup-python@v5
        with:
          python-version: ${{ matrix.python-version }}

      - name: Install dependencies
        run: |
          cd cicd/learning/CICD-Labs/chapter4
          pip install -r requirements.txt

      - name: Run tests
        run: |
          cd cicd/learning/CICD-Labs/chapter4
          python -m unittest discover

      - name: Notify success
        if: success()
        run: echo "All tests passed successfully! ${{ matrix.python-version }}"
```

## The journey

1. **Hello world workflow.** One job that runs `echo`. Proved GitHub Actions works on my repo.
2. **Real Python pipeline.** Added a matrix so the tests run on three Python versions, installed dependencies and ran `unittest`.
3. **Merged my repos.** Combined Docker-Learning, cicd and the networking repo into this one with `git subtree`, so each repo's history is kept.
4. **Custom action.** Built a small JavaScript action, published it in its own repo and called it from `custom.yml`.
5. **Task 1 and Task 2.** A CI pipeline and a CD pipeline for a small app, written up in the [main README](../README.md).
6. **Next:** the ECS project (see the end of this file).

## What went wrong and how I fixed it

This is the most useful part. Each row is something I actually hit.

| What I saw | Why it happened | Fix |
|---|---|---|
| Actions tab showed "Get started" and no workflow | The workflow file was in `CICD-Labs/.github`, one level below the repo root | Move it to `.github/workflows/` at the root: `git mv .github ../.github` |
| `warning: adding embedded git repository` | I ran `git add` on a folder that had its own `.git`, so git stored it as a repo inside a repo (mode `160000`) | `git rm --cached <folder>`. Never `git add` a folder that has its own `.git` |
| Jobs named `build (3.1)` | YAML reads `3.10` as the number 3.1 | Quote versions: `["3.10", "3.11", "3.12"]`. Python 3.8 is also end-of-life and was dropped |
| `cd: chapter4: No such file or directory` | Steps run from the repo root, and the project is in a subfolder | Use the path from the root: `cd cicd/learning/CICD-Labs/chapter4` |
| `No matching distribution found for unittest` | `unittest` is built into Python but I had listed it in `requirements.txt` | Delete that line. Only list packages that pip can install |
| `'Hello World' != 'Hello, World!'` | A real bug: the test expected one string and the code returned another | Fix `hello.py`. CI did its job by catching it |
| My fix didn't take effect, then `Ran 0 tests` | I committed before saving (the white dot in VS Code), and once edited the wrong copy of a file | Save first, run `git status`, run the tests locally, then push |
| Other matrix jobs showed "cancelled" | By default, one failed matrix job cancels the rest (fail-fast) | Find the one red job and read its first error. Add `fail-fast: false` to see them all |
| `awscliv2.zip is 70 MB` warning | I had committed an installer | `git rm` it and add `*.zip` to `.gitignore`. It stays in old history |
| `This repository moved` on push | The repo had been renamed and I was using its old name | Rename in Settings, then `git remote set-url origin <new-url>` |
| `npm: command not found` | Node.js wasn't installed in WSL | Install nvm, then `nvm install --lts` |
| `npm -i -g @vercel/ncc` gave "Unknown command" | `-i` isn't an npm flag | `npm install --save-dev @vercel/ncc`, then run it with `npx ncc` |
| `ncc: command not found`, and `-license` ignored | A local install isn't on the PATH, and long flags need two dashes | `npx ncc build index.js -o dist --license licenses.txt` |
| `Cannot find module '.../index.js'` | My source file was inside `dist/` | Source stays at the top level. `dist/` is only generated output |
| `Unable to resolve action ... not found` | The action repo was private, so another repo couldn't use it | In the action repo: Settings > Actions > General > Access, or make it public |
| `Cannot find module 'actions/core'` | I wrote `require('actions/core')` without the `@`, and the build baked the typo into `dist/` | Use `@actions/core`, rebuild `dist/`, commit and push it |
| Devops-Learning said `coderco-custom (modified content)` and wouldn't commit it | The action repo was a repo inside this repo | Keep it outside this folder and commit in its own repo |
| Hundreds of `node_modules` files in a commit | I ran `npm install` in the wrong folder, then `git add .` | `git rm -r --cached node_modules`, add `node_modules/` to `.gitignore` |

## What I learned

- **Workflows only load from `.github/workflows/` at the repo root.** Every path in a workflow is relative to the root, not to wherever my terminal was.
- **A pipeline is just commands on a clean machine.** If a step fails, I run the same commands locally and see the same error.
- **Read the first red line of a log**, not the last one. The last line is usually just "Process completed with exit code 1".
- **Check which version ran.** The run title and step names tell me whether the file I just edited is the one GitHub used.
- **Save, then `git status`, then commit.** Several of my "bugs" were unsaved files.
- **One folder is one repo.** A repo inside a repo causes confusing errors, so keep them apart.
- **Never commit `node_modules`, zip files or secrets.** Use `.gitignore` before the first `git add .`.
- **YAML is picky.** Indentation matters, and numbers like `3.10` need quotes.
- **A red pipeline is not a failure.** It caught a real bug before anything shipped.
- **JavaScript actions must be bundled.** GitHub doesn't run `npm install` for an action, so `ncc` bundles the code and its dependencies into `dist/index.js`, and I commit that file.

## When a pipeline fails: my checklist

1. Open the failed run, click the red job, expand the red step.
2. Read the first error line.
3. Check which commit and which version of the workflow ran.
4. Reproduce it locally with the same commands.
5. Run `git status` and `git log -1` to confirm my fix was saved and pushed.
6. Fix, commit, push, and look at the newest run.

## My custom action

The action lives in [coderco-custom](https://github.com/mustafaDev07/coderco-custom):

```
coderco-custom/
├── action.yml        describes the inputs, outputs and which file to run
├── index.js          the source code
├── dist/index.js     generated by ncc, and this is what GitHub runs
├── package.json
└── .gitignore        contains node_modules/
```

`index.js`:

```javascript
const core = require('@actions/core');

try {
  const nameToGreet = core.getInput('who-to-greet');
  core.info(`Hello ${nameToGreet}!`);
  core.setOutput('time', new Date().toTimeString());
} catch (error) {
  core.setFailed(error.message);
}
```

`action.yml`:

```yaml
name: Hello action
description: Prints a greeting
inputs:
  who-to-greet:
    description: Name to greet
    required: false
    default: world
outputs:
  time:
    description: The time the greeting ran
runs:
  using: node20
  main: dist/index.js
```

I pin `@actions/core` to version 1 (`npm install @actions/core@1`). Version 3 is ESM-only, and `ncc` can't bundle it when the code uses `require`.

Rebuild after every change to `index.js`, or GitHub keeps running the old code:

```bash
npx ncc build index.js -o dist --license licenses.txt
```

Test it locally before pushing:

```bash
env 'INPUT_WHO-TO-GREET=Mustafa' node dist/index.js
```

Use it from any workflow (`.github/workflows/custom.yml`):

```yaml
steps:
  - uses: actions/checkout@v4
  - uses: mustafaDev07/coderco-custom@main
    with:
      who-to-greet: 'My Team'
```

There are three kinds of custom action. I built a JavaScript one. A **composite** action bundles existing workflow steps and is the easiest to write. A **Docker** action runs in a container you define.

## Commands I use a lot

```bash
# Where am I, and what does git think?
pwd
git status
git rev-parse --show-toplevel     # the repo root
git log --oneline -5

# Save work
git add <files>
git commit -m "message"
git push

# Check what a workflow file says
grep -n "cd " .github/workflows/ci.yaml

# Run the Python tests locally
cd cicd/learning/CICD-Labs/chapter4
python3 -m unittest discover
```

## What's next: the ECS project

Minimum requirements I'm working towards:

- Custom VPC with subnets, ECS (Fargate), an Application Load Balancer, and HTTPS with a certificate from ACM
- Terraform split into modules, with remote state in S3 and state locking
- Three pipelines: build and push the image to ECR, deploy with Terraform, destroy with Terraform
- No hardcoded secrets (GitHub Actions authenticates to AWS with OIDC)
- Its own repo, with its own README and architecture diagram

The skills from this repo carry over: a pipeline is still commands on a clean machine, so the same debugging checklist applies.
