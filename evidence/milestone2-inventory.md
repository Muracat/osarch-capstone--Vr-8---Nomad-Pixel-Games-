# Milestone 2 evidence: hardware inventory

- **Project:** Nomad Pixel Games (Capstone, variant 8)
- **Date:** 27.12.2026
- **Machines:** Windows 11 VM `lab02-windows` (hostname `DESKTOP-F2Q5IDF`, 10.20.30.21) and Ubuntu VM `lab01-ubuntu` (hostname `dimax`, 10.20.30.10)
- **Scripts:** `scripts/PowerShell/inventory-windows.ps1`, `scripts/bash/inventory-linux.sh`
- **Result:** `data/inventory.csv` (one row per machine)
- **Note:** the runs below were made with the files directly in `scripts/`. They were later moved to `scripts/bash/` and `scripts/PowerShell/`; only the usage comments changed.

## How it works

1. `inventory-windows.ps1` reads the CPU, RAM, disk and OS of the PC and saves one row to the share as `inventory-<hostname>.csv`.
2. `inventory-linux.sh` saves the same columns for the server, then joins all `inventory-*.csv` files from `/srv/assets/shared` into `data/inventory.csv` with one header.

## Step 1: Windows workstation

Windows PowerShell, connected to the share as `alex`:

```
PS C:\nomad> net use \\10.20.30.10\assets /user:alex *
Type the password for \\10.20.30.10\assets:
The command completed successfully.

PS C:\nomad> copy \\10.20.30.10\assets\shared\inventory-windows.ps1 .\scripts\
PS C:\nomad> Set-ExecutionPolicy -Scope Process Bypass -Force
PS C:\nomad> .\scripts\inventory-windows.ps1
Saved: \\10.20.30.10\assets\shared\inventory-DESKTOP-F2Q5IDF.csv
"hostname","os","cpu","cpu_threads","ram_gb","disk_gb","disk_free_gb","collected_on"
"DESKTOP-F2Q5IDF","Microsoft Windows 11 Enterprise Evaluation","AMD Ryzen 7 5800H with Radeon Graphics","2","2","65","30","2026-12-27"
```

## Step 2: Ubuntu server, one CSV for both machines

```
dima@dimax:~/nomad$ sudo bash scripts/inventory-linux.sh
Machines in data/inventory.csv: 2
"hostname","os","cpu","cpu_threads","ram_gb","disk_gb","disk_free_gb","collected_on"
"DESKTOP-F2Q5IDF","Microsoft Windows 11 Enterprise Evaluation","AMD Ryzen 7 5800H with Radeon Graphics","2","2","65","30","2026-12-27"
"dimax","Ubuntu 26.04.1 LTS","AMD Ryzen 7 5800H with Radeon Graphics","4","2","28","5","2026-12-27"
```

## How to read the numbers

- Sizes are rounded to whole GB (1 GB = 1024^3 bytes). `ram_gb` is the memory visible to the OS.
- `disk_gb` is the total size of all disks. `disk_free_gb` is the free space on the system volume only (`C:` or `/`).
- Both VMs run on the same host, so they show the same CPU model. `cpu_threads` is what each VM was given.

## Finding

The server has only 5 GB free on `/`. That is enough for this lab, but not for a studio's large game files.

## Not covered by this document

- Only one run on each machine is shown here.
- The inventory runs by hand, not on a schedule.

## Row for the "AI use" table in README.md

| Tool | What for |
|---|---|
| Claude | formatting this evidence |
