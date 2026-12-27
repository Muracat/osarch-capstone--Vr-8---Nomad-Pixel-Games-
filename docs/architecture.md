# Architecture — Nomad Pixel Games

Client: Dina A., producer · 12 people: 5 programmers, 4 artists, 2 testers, 1 producer
Request: *"We need one place for our big files, and the PCs must stop filling up with junk."*
Special requirement: a file server for large assets on the Linux node, and a nightly clean-up of build caches and temporary files, with a report.

Status: **Milestone 2** (both nodes reach each other, the file share works, onboarding and inventory run on both nodes). Milestone 3 adds the scheduled jobs.

## 1. What we are building

The real office has 12 workstations and one file server. In the lab we build the smallest version that still shows every part of the design: **one Linux file server** and **one Windows workstation** standing in for the 12 PCs, on one network that we designed.

| Node | Role in the real office | OS | Hostname | IP address |
|---|---|---|---|---|
| Linux node | File server for large assets (`/srv/assets`), runs the server-side scheduled job, collects reports | Ubuntu LTS (our Lab 1 guest) | `srv-assets` | **10.20.30.10** |
| Windows node | A typical artist / programmer workstation - the one that "fills up with junk" | Windows 11 (our Lab 2 guest) | `ws-art-01` | **10.20.30.21** |
| Gateway | VirtualBox NAT Network router: the way out to the internet | - | - | 10.20.30.1 |

**Names in the evidence.** We did not rename the lab VMs. In transcripts and in `data/inventory.csv`, `srv-assets` appears as `dimax` and `ws-art-01` as `DESKTOP-F2Q5IDF`.

## 2. Diagram

```mermaid
flowchart LR
    internet(("Internet<br/>(updates only)"))
    subgraph host["Host laptop - VirtualBox"]
        gw["NAT Network gateway<br/>10.20.30.1"]
        subgraph lan["NAT Network 'nomad-office' · 10.20.30.0/24 · DHCP off"]
            srv["srv-assets<br/>Ubuntu LTS<br/>10.20.30.10<br/>/srv/assets (big files)"]
            ws["ws-art-01<br/>Windows 11<br/>10.20.30.21"]
        end
    end
    ws <-- "ping, SMB share (TCP 445)" --> srv
    srv --- gw
    ws --- gw
    gw --- internet
    hostpc["Host: ssh -p 2222 localhost"] -. "port forward 2222 -> 10.20.30.10:22" .-> srv
```

The same in plain text, for anyone reading the file outside GitHub:

```
                 Internet (updates only)
                          |
              +-----------+------------------------------+
              |  Host laptop - VirtualBox                |
              |                                          |
              |   NAT Network "nomad-office"             |
              |   10.20.30.0/24, gateway 10.20.30.1      |
              |      |                        |          |
              |  srv-assets               ws-art-01      |
              |  Ubuntu LTS               Windows 11     |
              |  10.20.30.10  <-- ping -->  10.20.30.21  |
              |  /srv/assets  <-- SMB share, TCP 445     |
              +------------------------------------------+
   host -> ssh -p 2222 localhost  ==port forward==>  10.20.30.10:22
```

## 3. Addressing plan

| Range | Use |
|---|---|
| 10.20.30.0/24 | the office network (NAT Network `nomad-office`) |
| 10.20.30.1 | gateway (VirtualBox) - fixed, we do not use it for anything else |
| 10.20.30.10 - 10.20.30.19 | servers (`srv-assets` = .10) |
| 10.20.30.21 - 10.20.30.60 | workstations (`ws-art-01` = .21; the real office's 12 PCs fit here) |
| DNS | 8.8.8.8 and 1.1.1.1 - the lab has no DNS server of its own (see decisions.md, D1) |

All addresses are **static** and DHCP is off - see decisions.md, D1 for why.

## 4. How traffic flows

| From -> To | What | Port | Milestone |
|---|---|---|---|
| ws-art-01 <-> srv-assets | ping (reachability test) | ICMP | 1 |
| ws-art-01 -> srv-assets | file share for big assets (`\\10.20.30.10\assets`) | TCP 445 (SMB) | 2 |
| host -> srv-assets | administration over SSH | host 2222 -> 22 | 1 |
| both nodes -> internet | updates, packages | via 10.20.30.1 | 1 |

## 5. Open questions for the next milestones

- **The gap in the client's request.** Putting all big files in "one place" also makes that place a **single point of failure**: if the server's disk dies, the studio loses every asset at once. The client did not ask about backup or about how much each person may store. See decisions.md, D3; it is built in Milestone 3.
- How large is "big"? We assume 500 GB per person, 6 TB in total (hardware-standard.md). The client has not confirmed it.

