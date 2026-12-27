# OSArch Capstone — Variant 8: Nomad Pixel Games

IFT 103 · Operating System Architecture · Capstone, week 16 (18–21 January)

**Team:** Dinmukhamed Muratbek · Shaikenova Amira · Kelis Aiganym

**Client:** Dina A., producer, Nomad Pixel Games — 12 people: 5 programmers, 4 artists, 2 testers, 1 producer.

> "We need one place for our big files, and the PCs must stop filling up with junk."

**Special requirement:** a file server for large assets on the Linux node, and a nightly clean-up of build caches and temporary files, with a report.

## Who does what

| Member | Responsibilities |
|---|---|
| Dinmukhamed Muratbek | Repository, architecture.md, Linux node (srv-assets) |
| Shaikenova Amira | Windows node, network testing, evidence, runbooks |
| Kelis Aiganym | Decision log (decisions.md), employee data and user onboarding automation (Linux and Windows) |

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

| Script | Shell | Runs on | Why this shell |
|---|---|---|---|
| [onboard-linux.sh](scripts/bash/onboard-linux.sh) | bash | `srv-assets` | Linux users, groups, folder rights and Samba accounts are managed with command-line tools (`useradd`, `install`, `smbpasswd`) that bash calls directly |
| [onboard-windows.ps1](scripts/PowerShell/onboard-windows.ps1) | PowerShell | `ws-art-01` | Windows has built-in cmdlets for local accounts and groups (`New-LocalUser`, `Add-LocalGroupMember`); folder rights are set with `icacls` |
| [inventory-linux.sh](scripts/bash/inventory-linux.sh) | bash | `srv-assets` | Hardware data comes from Linux tools and files (`lscpu`, `lsblk`, `/proc/meminfo`); it also joins the rows of both machines into [data/inventory.csv](data/inventory.csv) |
| [inventory-windows.ps1](scripts/PowerShell/inventory-windows.ps1) | PowerShell | `ws-art-01` | `Get-CimInstance` reads Windows hardware data as objects, and `Export-Csv` writes them as a CSV row |

## User Onboarding — Participant 2

This part of the project automates the creation of employee accounts,
department groups, and personal directories on Linux and Windows systems.

### Employee Data

The employee database is stored in `data/employees.csv`.

It contains 12 employee records with the following information:
- Username
- Full name
- Department
- Role
- Group
  
The same CSV file is used by both onboarding scripts to keep employee
information consistent across operating systems.

### Linux Onboarding

File: `scripts/onboard-linux.sh`

The Bash script:
- Reads employee records from the CSV file.
- Creates department groups if they do not exist.
- Creates Linux user accounts if they do not exist.
- Adds existing users to their assigned groups.
- Creates personal directories under `/home/`.
- Sets directory ownership and permissions.
  
Run from the project root on the Linux node:

```bash
sudo bash scripts/onboard-linux.sh 
```
### Windows Onboarding

File: `scripts/onboard-windows.ps1`

The PowerShell script:
- Imports employee records from the CSV file.
- Creates local groups and user accounts when needed.
- Adds users to their assigned groups.
- Creates personal directories under C:\Company\Users.
- Configures directory access permissions using icacls.

Run PowerShell as Administrator from the project root:

```bash
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
& ".\scripts\onboard-windows.ps1"
```

### Testing and Verification

Both onboarding scripts were executed twice.

The tests confirmed that:
- All 12 employee records were processed.
- Required groups and user accounts were handled.
- Personal directories and permissions were configured.
- Repeated execution did not create duplicate accounts or groups.
- Both executions completed successfully.
  
The scripts are designed to be idempotent, meaning they can be
run repeatedly without recreating existing accounts and groups.
