# Hardware standard — Nomad Pixel Games

What the company buys, for which role, and why. All prices are in KZT from **shop.kz** (delivers across Kazakhstan), online price incl. VAT, taken on **2026-12-27**. Every price has a link and a dated screenshot (see "Parts and prices").

**Total for 12 workplaces, the server and the network: 19,316,590 KZT.** The server, switch and UPS cost **1,024,400 KZT** and are bought first, because they answer the client's request ("one place for our big files").

## Roles and their load

| Role | People | Load | Bottleneck |
|---|---|---|---|
| Programmer | 5 | game engine editor, code compilation, IDE | CPU cores, then memory |
| Artist | 4 | large textures and 3D scenes, colour work | graphics memory and monitor colour |
| Tester | 2 | running and recording game builds | graphics card |
| Producer | 1 | documents, browser, calls, task tracker | none |
| File server (`srv-assets`) | — | large assets for 12 people | disk capacity and disk reliability |

## Standard per role

| Role | CPU | RAM | Storage | GPU | Monitor | Price, KZT | Source, date |
|---|---|---|---|---|---|---|---|
| Programmer | Ryzen 9 9900X (12 cores) | 64 GB | 2 TB NVMe | RTX 5060 Ti 8 GB | 27" 2560x1440 | 1,787,790 | shop.kz, 2026-12-27 |
| Artist | Ryzen 7 7700 (8 cores) | 32 GB | 2 TB NVMe | RTX 5060 Ti 16 GB | 27" ProArt, calibrated | 1,624,490 | shop.kz, 2026-12-27 |
| Tester | Ryzen 7 7700 (8 cores) | 32 GB | 1 TB NVMe | RTX 5060 Ti 8 GB | 23.8" Full HD | 1,145,190 | shop.kz, 2026-12-27 |
| Producer | Ryzen 5 8500G (6 cores) | 16 GB | 1 TB NVMe | in the CPU | 23.8" Full HD | 564,900 | shop.kz, 2026-12-27 |

The price is for one complete workplace. It includes the parts that are the same for everyone (242,540 KZT): board, cooler, power supply, case, Windows 11 Pro, keyboard and mouse. One platform means one set of spare parts.

**Why these choices**

- **Programmer, 64 GB.** Epic's rough guideline for Unreal Engine is 2 GB of memory per CPU thread [1]: 24 threads x 2 GB = 48 GB, and the next standard size is 64 GB. If the studio does not use Unreal, 32 GB kits save 2,050,000 KZT for five machines.
- **Artist, 16 GB graphics card.** Scenes and textures must fit in graphics memory. An RTX 5070 is faster but has only 12 GB and costs from 586,990 KZT.
- **Tester, same card as the programmers.** A programmer can reproduce what the tester sees. Keep one or two old PCs for tests on weak hardware.
- **Producer, no graphics card.** The CPU has built-in graphics, which is enough for office work.

## File server

| Part | Choice | Why | Price, KZT | Source, date |
|---|---|---|---|---|
| Disks for `/srv/assets` | Seagate IronWolf 8 TB (NAS disk) | 12 people x 500 GB = 6 TB | 240,990 | shop.kz, 2026-12-27 |
| Disk for nightly copies | Seagate IronWolf 8 TB | second disk for decision D3 | 240,990 | shop.kz, 2026-12-27 |
| System disk | Kingston NV3 1 TB | the system is separate from the assets | 84,990 | shop.kz, 2026-12-27 |
| CPU | Ryzen 5 8500G | file sharing needs little CPU; built-in graphics | 62,390 | shop.kz, 2026-12-27 |
| Memory | 16 GB DDR5 | enough for Samba and the nightly jobs | 122,990 | shop.kz, 2026-12-27 |
| Case | DeepCool CC560 V2 | two 3.5" bays; the workstation case has one | 26,890 | shop.kz, 2026-12-27 |
| Board, cooler, power supply | same as the workstations | shared spare parts | 117,970 | shop.kz, 2026-12-27 |
| Operating system | Ubuntu LTS | free, same as in our lab | 0 | ubuntu.com |
| **Server total** | | | **897,210** | |
| Network switch | TP-Link SG1016D, 16 x 1 Gbit/s | 12 PCs + server + router = 14 ports | 47,990 | shop.kz, 2026-12-27 |
| UPS | APC Easy UPS BVX1200LI-GR | the server can shut down cleanly in a power cut | 79,200 | shop.kz, 2026-12-27 |

The second disk is in the same computer. It protects against a failed disk or a deleted file, not against fire or theft.

## Total

| Role | Machines | One machine, KZT | Total, KZT |
|---|---|---|---|
| Programmer | 5 | 1,787,790 | 8,938,950 |
| Artist | 4 | 1,624,490 | 6,497,960 |
| Tester | 2 | 1,145,190 | 2,290,380 |
| Producer | 1 | 564,900 | 564,900 |
| File server | 1 | 897,210 | 897,210 |
| Switch and UPS | 1 | 127,190 | 127,190 |
| **All** | | | **19,316,590** |

The full calculation is in [data/hardware-prices.csv](../data/hardware-prices.csv).

## Parts and prices

| Part | Model and link | Price, KZT | Evidence |
|---|---|---|---|
| CPU | [AMD Ryzen 9 9900X, AM5, OEM (12C/24T)](https://shop.kz/offer/protsessor-amd-ryzen-9-9900x-am5-oem/) | 214,990 | [screenshot](../evidence/screenshots/hardware/cpu-ryzen9-9900x.jpg) |
| CPU | [AMD Ryzen 7 7700, AM5, OEM (8C/16T)](https://shop.kz/offer/protsessor-amd-ryzen-7-7700-am5-oem/) | 98,990 | [screenshot](../evidence/screenshots/hardware/cpu-ryzen7-7700.jpg) |
| CPU | [AMD Ryzen 5 8500G, AM5, OEM (6C/12T, Radeon 740M)](https://shop.kz/offer/protsessor-amd-ryzen-5-8500g-am5-oem/) | 62,390 | [screenshot](../evidence/screenshots/hardware/cpu-ryzen5-8500g.jpg) |
| CPU cooler | [DeepCool AG400](https://shop.kz/offer/kuler-deepcool-ag400/) | 9,990 | [screenshot](../evidence/screenshots/hardware/cooler-ag400.jpg) |
| Motherboard | [Gigabyte B650M D3HP (REV1.3), AM5, mATX](https://shop.kz/offer/materinskaya-plata-gigabyte-b650m-d3hp-rev1-3-am5/) | 82,990 | [screenshot](../evidence/screenshots/hardware/motherboard-b650m-d3hp.jpg) |
| Memory | [G.SKILL Trident Z5 DDR5-6000, 64 GB (2 x 32), F5-6000J3238G32GX2-TZ5K](https://shop.kz/offer/ddr-5-dimm-64-gb-6000-mhz-g-skill-trident-z5-2x-32-gb-kit-black-box-f5-6000j3238g32gx2-tz5k/) | 739,990 | [screenshot](../evidence/screenshots/hardware/memory-64gb-gskill.jpg) |
| Memory | [AMD Radeon R7 Gamer DDR5-6000, 32 GB (2 x 16), R7S532G6000U1K](https://shop.kz/offer/ddr-5-dimm-32-gb-6000-mhz-amd-radeon-r7-gamer-2x-16-gb-kit-box-r7s532g6000u1k/) | 329,990 | [screenshot](../evidence/screenshots/hardware/memory-32gb-radeon.jpg) |
| Memory | [AMD Radeon R5 DDR5-5200, 16 GB (1 x 16), R5516G5200U1S-U](https://shop.kz/offer/ddr-5-dimm-16-gb-5200-mhz-amd-radeon-r5-entertainment-series-box-r5516g5200u1s-u/) | 122,990 | [screenshot](../evidence/screenshots/hardware/memory-16gb-radeon.jpg) |
| SSD | [Kingston NV3 2 TB, M.2, PCIe 4.0](https://shop.kz/offer/ssd-nakopitel-2-tb-kingston-nv3-m-2-pcie-4-0/) | 165,990 | [screenshot](../evidence/screenshots/hardware/ssd-nv3-2tb.jpg) |
| SSD | [Kingston NV3 1 TB, M.2, PCIe 4.0](https://shop.kz/offer/ssd-nakopitel-1-tb-kingston-nv3-m-2-pcie-4-0/) | 84,990 | [screenshot](../evidence/screenshots/hardware/ssd-nv3-1tb.jpg) |
| Graphics card | [Palit RTX 5060 Ti Infinity 3, 16 GB](https://shop.kz/offer/videokarta-palit-rtx-5060-ti-infinity-3-16-gb-geforse-rtx-5060-ti/) | 499,990 | [screenshot](../evidence/screenshots/hardware/gpu-rtx5060ti-16gb.jpg) |
| Graphics card | [Palit RTX 5060 Ti Dual OC, 8 GB](https://shop.kz/offer/videokarta-palit-rtx-5060-ti-dual-oc-8-gb-geforse-rtx-5060-ti/) | 336,690 | [screenshot](../evidence/screenshots/hardware/gpu-rtx5060ti-8gb.jpg) |
| Power supply | [MSI MAG A650BN, 650 W](https://shop.kz/offer/blok-pitaniya-atx-650-w-msi-mag-a650bn/) | 24,990 | [screenshot](../evidence/screenshots/hardware/psu-a650bn.jpg) |
| Case | [Ocypus Gamma C50 BK, mATX](https://shop.kz/offer/korpus-ocypus-gamma-c50-bk-black/) | 12,590 | [screenshot](../evidence/screenshots/hardware/case-gamma-c50.jpg) |
| Case | [DeepCool CC560 V2, two 3.5" bays](https://shop.kz/offer/korpus-deepcool-cc560-v2-black/) | 26,890 | [screenshot](../evidence/screenshots/hardware/case-server-cc560v2.jpg) |
| Monitor | [AOC Q27B36X, 27", 2560x1440](https://shop.kz/offer/monitor-27-aoc-q27b36x-black/) | 87,590 | [screenshot](../evidence/screenshots/hardware/monitor-aoc-q27b36x.jpg) |
| Monitor | [ASUS ProArt PA278CGV, 27", 2560x1440, calibrated](https://shop.kz/offer/monitor-27-asus-pa278cgv-black-gray/) | 286,990 | [screenshot](../evidence/screenshots/hardware/monitor-proart-pa278cgv.jpg) |
| Monitor | [Philips 24E1N1200A, 23.8", Full HD](https://shop.kz/offer/monitor-23-8-philips-24e1n1200a-01-black/) | 51,990 | [screenshot](../evidence/screenshots/hardware/monitor-philips-24.jpg) |
| Operating system | [Windows 11 Professional 64-bit, DVD (OEM)](https://shop.kz/offer/microsoft-windows-11-professional-64-bit-dvd/) | 102,990 | [screenshot](../evidence/screenshots/hardware/os-windows-11-pro.jpg) |
| Keyboard + mouse | [Logitech MK120, USB](https://shop.kz/offer/klaviatura-logitech-mk120-black-usb-mysh/) | 8,990 | [screenshot](../evidence/screenshots/hardware/keyboard-mouse-mk120.jpg) |
| Hard disk | [Seagate IronWolf NAS 8 TB, ST8000VN002](https://shop.kz/offer/zhestkiy-disk-hdd-8-tb-seagate-ironwolf-nas-st8000vn002-3-5-256-mb-sata-iii/) | 240,990 | [screenshot](../evidence/screenshots/hardware/hdd-ironwolf-8tb.jpg) |
| Network switch | [TP-Link SG1016D V13.0, 16 x 1 Gbit/s](https://shop.kz/offer/switch-16-port-tp-link-sg1016d-v13-0/) | 47,990 | [screenshot](../evidence/screenshots/hardware/switch-sg1016d.jpg) |
| UPS | [APC Easy UPS BVX1200LI-GR](https://shop.kz/offer/ups-apc-easy-bvx1200li-gr/) | 79,200 | [screenshot](../evidence/screenshots/hardware/ups-apc-bvx1200.jpg) |

The captions above the screenshots (item, time, link) were added afterwards; the shop pages are unedited.

**Second vendor check, 2026-12-27:**

| Part | shop.kz | Other vendor | Evidence |
|---|---|---|---|
| Palit RTX 5060 Ti 16 GB | 499,990 | [345.kz](https://345.kz/p131813005-videokarta-palit-rtx5060ti.html): 483,990 | [screenshot](../evidence/screenshots/hardware/compare-345kz-rtx5060ti-16gb.jpg) |
| Seagate IronWolf 8 TB | 240,990 | [neom.kz](https://neom.kz/catalog/pc-accessories/hdd/seagate-hdd-ironwolf-nas-3-5-8tb-sata-6gb-s-rpm-5400/): 234,780, out of stock | [screenshot](../evidence/screenshots/hardware/compare-neom-hdd-8tb.jpg) |

345.kz would save 64,000 KZT on four cards. We keep one vendor: one order, one invoice, one warranty contact.

## Compatibility

- **CPU and board:** Gigabyte lists Ryzen 7000, 8000 and 9000 for this board [2]. Check the BIOS version before assembly.
- **Graphics card and case:** the 16 GB card is 292 mm long, the case takes 340 mm.
- **Cooler and case:** 150 mm, the case takes 160 mm.
- **Power:** about 400 W at full load on a 650 W unit.

## Assumptions (the client has not confirmed them)

- The budget is unknown.
- All 12 PCs are replaced. The inventory of the real office may show that some can stay.
- The studio uses Unreal Engine 5.
- Each person needs about 500 GB on the server.

Before ordering, check quantities: the shop does not show how many pieces it has, and we need five 64 GB kits. Some prices are temporary sale prices. Assembly, office and art software, cables and off-site backup are not included.

## Sources

1. [Epic: Unreal Engine hardware recommendations](https://dev.epicgames.com/community/learning/tutorials/orWB/unreal-engine-hardware-and-software-recommendations)
2. [Gigabyte: B650M D3HP rev. 1.3](https://www.gigabyte.com/Motherboard/B650M-D3HP-rev-13/sp)
