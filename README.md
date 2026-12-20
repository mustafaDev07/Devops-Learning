<!-- cicd-structure-v2 -->
# DevOps Learning

![Task 1 CI](https://github.com/mustafaDev07/Devops-Learning/actions/workflows/task-1-ci.yaml/badge.svg)
![Task 2 CD](https://github.com/mustafaDev07/Devops-Learning/actions/workflows/task-2-cd.yaml/badge.svg)

My hands-on DevOps labs and projects in one repo. Each folder has its own README.

| Folder | What's in it |
|---|---|
| [cicd](cicd) | CI/CD with GitHub Actions: Task 1 (CI pipeline), Task 2 (CD pipeline) and my earlier labs |
| [docker](docker) | Docker labs and a Flask app |
| [networking](networking) | Networking notes and the nginx-on-EC2 project |
| [.github/workflows](.github/workflows) | Every GitHub Actions workflow in the repo |

## How the repo is laid out

```
Devops-Learning/
├── .github/workflows/   workflows (GitHub only reads them from here, at the repo root)
├── cicd/
│   ├── README.md        main CI/CD README
│   ├── task-1/          CI task
│   ├── task-2/          CD task
│   ├── any-scripts/     helper scripts
│   ├── screenshots/     pipeline screenshots
│   └── learning/        earlier labs and notes
├── docker/              Docker labs
├── networking/          networking notes and projects
└── README.md            this page
```

My custom GitHub Action lives in its own repo, [coderco-custom](https://github.com/mustafaDev07/coderco-custom), because an action needs its `action.yml` at the root of its repo.

## Where to start

Read [cicd/README.md](cicd/README.md). It covers both tasks, the pipeline YAML, screenshots, what I learnt and the issues I solved.
