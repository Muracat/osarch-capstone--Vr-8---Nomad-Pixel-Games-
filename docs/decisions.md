# Decision log - Nomad Pixel Games

Every real choice: the options we looked at, what we chose, why, and what it costs. Newest at the bottom.

---

## D1 - The network between the nodes: VirtualBox NAT Network with static addresses

**Decided by:** Dinmukhamed Muratbek , Shaikenova Amira , Kelis Ayganym · **Milestone:** 1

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

**Decided by:** Dinmukhamed Muratbek , Shaikenova Amira , Kelis Ayganym · **Milestone:** 1 (decided now, built in Milestone 2–3)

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

Planned next: D3 — the gap in the client's request (backup of the asset share / storage limits per user), D4 — which shell each job goes to, D5 — the clean-up job: what is "junk", what is never deleted.

