# OSArch Capstone — Variant 8: Nomad Pixel Games

IFT 103 · Operating System Architecture · Capstone, week 16 (18–21 January)

**Team:** Dinmukhamed Muratbek · Shaikenova Amira · Kelis Ayganym

**Client:** Dina A., producer, Nomad Pixel Games — 12 people: 5 programmers, 4 artists, 2 testers, 1 producer.

> "We need one place for our big files, and the PCs must stop filling up with junk."

**Special requirement:** a file server for large assets on the Linux node, and a nightly clean-up of build caches and temporary files, with a report.

## Who does what

| Member | Responsibilities |
|---|---|
| Dinmukhamed Muratbek | Repository, architecture.md, Linux node (srv-assets) |
| Shaikenova Amira | Windows node, network testing, evidence, runbooks |
| Kelis Ayganym | Decision log (decisions.md) |

## Where everything is

| What | File |
|---|---|
| Network, nodes, diagram | [docs/architecture.md](docs/architecture.md) |
| Every choice we made, with alternatives and cost | [docs/decisions.md](docs/decisions.md) |
| What the company buys, prices in KZT | [docs/hardware-standard.md](docs/hardware-standard.md) *(Milestone 2)* |
| Onboarding, inventory, scheduled jobs | [scripts/](scripts/) *(Milestones 2–3)* |
| The three most likely failures and how to fix them | [runbooks/](runbooks/) *(Milestone 3)* |
| From an empty laptop to the working environment | [evidence/deployment-walkthrough.md](evidence/deployment-walkthrough.md) |
| Screenshots and logs that prove it works | [evidence/](evidence/) |
| Who did what, week by week | [BUILD-LOG.md](BUILD-LOG.md) |

## Status

| Milestone | Due | Content | Status |
|---|---|---|---|
| 1 | Sun 13 Dec | repository structure · architecture.md with a first diagram · 2 decisions · both nodes ping each other | completed |
| 2 | Sun 27 Dec | onboarding in both shells · inventory · hardware-standard.md | - |
| 3 | Sun 10 Jan | scheduled job runs by itself · 3 runbooks · deployment walkthrough · build log | - |

## Two shells — which job goes where, and why

*(Filled in Milestone 2, when the scripts exist. One line per script: which shell, and why that shell fits that job.)*

| Script | Shell | Runs on | Why this shell |
|---|---|---|---|
| | | | |

## AI use

Claude AI: repository setup
