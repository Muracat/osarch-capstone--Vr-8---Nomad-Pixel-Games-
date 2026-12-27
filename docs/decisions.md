# Decision log - Nomad Pixel Games

Every real choice: the options we looked at, what we chose, why, and what it costs. Newest at the bottom.

---

## D1 - The network between the nodes: VirtualBox NAT Network with static addresses

**Decided by:** Dinmukhamed Muratbek , Shaikenova Amira , Kelis Aiganym · **Milestone:** 1

**Problem.** The Windows workstation must reach the Linux file server, both need the internet for updates, and the setup must work the same on all three of our laptops (the swap test in week 15 and the defence happen on different machines and different Wi-Fi).

**Options considered**

| Option | Nodes see each other? | Internet? | Same on every laptop and every Wi-Fi? | Problem |
|---|---|---|---|---|
| NAT (VirtualBox default) | **No** - each VM is alone behind its own NAT | yes | yes | fails the basic requirement |
| Bridged | yes | yes | **no** - the VMs get addresses from whatever Wi-Fi the laptop is on; the classroom network may block client-to-client traffic | addresses change between home, class and defence |
| Host-only | yes | **no** (a second NAT adapter is needed) | yes | two adapters on every VM, two places to get wrong |
| Internal network + NAT adapter | yes | via the second adapter | yes | same: two adapters |
| **NAT Network** | **yes** | **yes**, through one adapter | **yes** - it lives inside VirtualBox, not on the Wi-Fi | the host cannot reach the VMs directly |

**Choice.** One VirtualBox **NAT Network** called `nomad-office`, 10.20.30.0/24, with **DHCP switched off** and static addresses (srv-assets = .10, ws-art-01 = .21).

**Why.**
- It is the only option where both nodes see each other **and** the internet with **one adapter each**.
- It does not depend on the Wi-Fi: the same IP addresses at home, in class and at the defence, so the runbooks and scripts can use fixed addresses.
- **DHCP off:** a file server must always be at the same address (`\\10.20.30.10\assets`). With DHCP on, VirtualBox could hand .10 to another VM. Static addresses also make the network plan in architecture.md the real one, not a guess.

**Cost.**
- 0 KZT (built into VirtualBox).
- The host cannot reach the VMs directly, so SSH to the server needs a **port-forwarding rule** (host 2222 -> 10.20.30.10:22).
- Every new machine needs its address set by hand. For a 12-PC office this would be the wrong choice; there a DHCP server with reservations would be used. We write this down so it is clearly a lab decision, not an office recommendation.
- No DNS server in the lab: the nodes use public DNS (8.8.8.8, 1.1.1.1) for the internet and reach each other by IP address.

---

## D2 — How workstations will reach the big files: Samba (SMB) share on the Linux node

**Decided by:** Dinmukhamed Muratbek , Shaikenova Amira , Kelis Aiganym · **Milestone:** 1 (decided now, built in Milestone 2–3)

**Problem.** The client wants "one place for our big files" on the Linux node. The people using it sit at Windows PCs (artists, testers) and work with large binary files (art, builds) by opening and saving them directly.

**Options considered**

| Option | Windows client built in? | Opens files in place (Explorer, Photoshop)? | Problem |
|---|---|---|---|
| **Samba (SMB)** | **yes** - `\\10.20.30.10\assets` or a mapped drive `Z:` | **yes** | one more service to configure and secure on Linux |
| NFS | only "Client for NFS" in Windows **Pro/Enterprise**; not in Home | yes | Linux-style permissions on Windows are confusing; depends on the Windows edition |
| SFTP / SCP | needs an extra program (WinSCP) | **no** - copy down, edit, copy back | the "copy everywhere" problem the client already has |
| Git LFS / git server | needs git on every PC | no - artists would have to learn git | right for code, wrong for 4 artists and 2 testers |
| Cloud drive (Google Drive, etc.) | yes | partly | files leave the office; upload of large files is slow and costs money; the client asked for a place in the office |

**Choice.** A **Samba share** `assets` on `srv-assets`, folder `/srv/assets`, reached from Windows as `\\10.20.30.10\assets`.

**Why.** It is the protocol Windows already speaks, so artists and testers keep working in Explorer and their usual programs with no new tools to learn — the smallest change for the people who have the problem. Linux permissions and groups (from our onboarding script) control who can write.

**Cost.**
- 0 KZT (Samba is free software, in the Ubuntu repositories).
- Admin time: one more service, one more firewall port (TCP 445) on the server only, a Samba password per user — our onboarding script must create it (`smbpasswd`).
- SMB over the network is slower than a local disk for very large files. Accepted: one shared copy instead of the same file on 12 PCs is exactly what the client asked for.

---

## D3 — The gap in the client's request: nightly copies and a storage limit per person

**Date:** 2026-12-27 · **Decided by:** proposed, waiting for all three of us · **Milestone:** 2 (decided now, built in Milestone 3)

**Problem.** The client asked for one place for all big files. If that disk fails, the studio loses everything at once. Nothing stops one person from filling the disk for everyone. The client did not mention either risk.

**Options considered**

| Option | What it gives | Problem |
|---|---|---|
| Do nothing | no work, no cost | one failed disk stops the studio |
| RAID 1 only | the share keeps working when one disk fails | a deleted or damaged file is gone from both disks |
| **Nightly copy to a second disk + limit per person** | files from the last 7 nights can be restored; nobody can fill the disk alone | up to one day of work can be lost |
| Cloud backup | survives fire and theft | about 6 TB to upload, a monthly fee |

**Choice.** Every night the server copies `/srv/assets` to a second disk and keeps the last **7 nights**. Each person gets a limit of **500 GB**. The copies are **incremental**: a file that did not change is stored once.

**Why.**
- It protects from the two most likely losses: a failed disk and a file deleted by mistake.
- Seven full copies of 6 TB do not fit on an 8 TB disk. Incremental copies leave about 2 TB for files changed during the week.
- With limits, 12 x 500 GB = 6 TB, so the 8 TB data disk cannot be filled by the staff folders.

**Cost.**
- 240,990 KZT for the second disk (hardware-standard.md).
- Admin time: a copy script, limits and a restore test in Milestone 3.
- The second disk is in the same computer, so fire or theft still destroys both. An off-site copy is a later step.

---

## D4 — Which shell each job goes to: bash on Linux, PowerShell on Windows

**Date:** 2026-12-27 · **Decided by:** proposed, waiting for all three of us · **Milestone:** 2

**Problem.** Onboarding and inventory must run on two different systems. Accounts, folder rights and hardware data work differently on each.

**Options considered**

| Option | What it gives | Problem |
|---|---|---|
| bash on both | one language | on Windows it needs WSL, which does not manage Windows accounts directly |
| PowerShell on both | one language | must be installed on the server; `New-LocalUser` exists only on Windows |
| **The native shell on each node** | tools that are already installed | two scripts for each job |

**Choice.** `scripts/bash/` for `srv-assets`, `scripts/powershell/` for `ws-art-01`. Both onboarding scripts read the same `data/employees.csv`.

**Why.** Each system is managed with its own tools: `useradd` and `smbpasswd` on Linux, `New-LocalUser` and `icacls` on Windows. Nothing extra has to be installed for scripting.

**Cost.**
- 0 KZT.
- Two scripts per job: a change in the rules must be made twice.
- Onboarding is one command on each node, not one command for both.

---

## D5 — Hardware: one platform, different parts by role

**Date:** 2026-12-27 · **Decided by:** proposed, waiting for all three of us · **Milestone:** 2

**Problem.** Twelve people in four roles put different loads on a PC. The company needs a rule for what to buy.

**Options considered**

| Option | What it gives | Problem |
|---|---|---|
| The same PC for everyone | easy to order and repair | too weak for programmers and artists, or too expensive for the producer |
| A different PC for each person | exact fit | no shared spare parts |
| **One platform, CPU / memory / graphics card / SSD / monitor by role** | shared spare parts, money goes where the role needs it | someone must assemble the machines |

**Choice.** AM5 platform with the same board, cooler and power supply in every machine. Builds and prices are in hardware-standard.md. The server, switch and UPS are bought first.

**Why.** The bottleneck is different for each role, but the board, cooler and power supply can be the same.

**Cost.**
- 1,024,400 KZT for the server, switch and UPS; 19,316,590 KZT if all 12 PCs are replaced.
- Assembly time, and a separate warranty for each part.
- We did not price ready-made PCs, so we do not know the exact difference.

---

## Template for the next decisions

```
## Dn — <short title>
**Date:** · **Decided by:** · **Milestone:**
**Problem.**
**Options considered** (table: option · what it gives · problem)
**Choice.**
**Why.**
**Cost.** (KZT and/or admin time, and what we give up)
```

Planned next: D6 — the clean-up job: what is "junk", what is never deleted (Milestone 3).
