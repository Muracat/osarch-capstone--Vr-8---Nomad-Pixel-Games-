# Milestone 2 evidence: Linux employee onboarding

- **Project:** Nomad Pixel Games (Capstone, variant 8)
- **Date:** 27.12.2026
- **Machine:** Ubuntu VM `lab01-ubuntu` (hostname `dimax`; this is the node `srv-assets`, 10.20.30.10, in `docs/architecture.md`), user `dima`, working directory `~/nomad`
- **Script:** `scripts/bash/onboard-linux.sh`
- **Input:** `data/employees.csv` (12 employees: 5 programmers, 4 artists, 2 testers, 1 producer)

Prerequisite on the server: `sudo apt install -y samba`
- **Note:** the runs below were made with the files directly in `scripts/`. They were later moved to `scripts/bash/` and `scripts/PowerShell/`; only the usage comments and the default path to `data/employees.csv` changed.

## What the script does

- creates the team groups and the studio group `nomad`;
- creates a Linux user for each employee;
- creates `/srv/assets/<username>` (owner and team can write) and `/srv/assets/shared` (all staff);
- creates a Samba account with a temporary password (typed twice at run time, only if some accounts do not exist yet; not stored in the script);
- adds the `[assets]` share, open only to members of `nomad`, to `/etc/samba/smb.conf` once.

## Run 1: first onboarding

```
$ sudo bash scripts/onboard-linux.sh
Processing alex (programmers)...
  Created group: programmers
  Created user: alex
  Folder ready: /srv/assets/alex
  Created Samba account: alex
Processing daniel (programmers)...
  Group already exists: programmers
  Created user: daniel
  Folder ready: /srv/assets/daniel
  Created Samba account: daniel
Processing sarah (programmers)...
  Group already exists: programmers
  Created user: sarah
  Folder ready: /srv/assets/sarah
  Created Samba account: sarah
Processing mark (programmers)...
  Group already exists: programmers
  Created user: mark
  Folder ready: /srv/assets/mark
  Created Samba account: mark
Processing james (programmers)...
  Group already exists: programmers
  Created user: james
  Folder ready: /srv/assets/james
  Created Samba account: james
Processing emma (artists)...
  Created group: artists
  Created user: emma
  Folder ready: /srv/assets/emma
  Created Samba account: emma
Processing olivia (artists)...
  Group already exists: artists
  Created user: olivia
  Folder ready: /srv/assets/olivia
  Created Samba account: olivia
Processing sophia (artists)...
  Group already exists: artists
  Created user: sophia
  Folder ready: /srv/assets/sophia
  Created Samba account: sophia
Processing mia (artists)...
  Group already exists: artists
  Created user: mia
  Folder ready: /srv/assets/mia
  Created Samba account: mia
Processing noah (testers)...
  Created group: testers
  Created user: noah
  Folder ready: /srv/assets/noah
  Created Samba account: noah
Processing liam (testers)...
  Group already exists: testers
  Created user: liam
  Folder ready: /srv/assets/liam
  Created Samba account: liam
Processing dina (producers)...
  Created group: producers
  Created user: dina
  Folder ready: /srv/assets/dina
  Created Samba account: dina
Share [assets] added to /etc/samba/smb.conf.
Linux onboarding completed: 12 employees.
```

## Run 2: running it again changes nothing

```
$ sudo bash scripts/onboard-linux.sh
Processing alex (programmers)...
  Group already exists: programmers
  User already exists: alex
  Folder ready: /srv/assets/alex
  Samba account already exists: alex
Processing daniel (programmers)...
  Group already exists: programmers
  User already exists: daniel
  Folder ready: /srv/assets/daniel
  Samba account already exists: daniel
Processing sarah (programmers)...
  Group already exists: programmers
  User already exists: sarah
  Folder ready: /srv/assets/sarah
  Samba account already exists: sarah
Processing mark (programmers)...
  Group already exists: programmers
  User already exists: mark
  Folder ready: /srv/assets/mark
  Samba account already exists: mark
Processing james (programmers)...
  Group already exists: programmers
  User already exists: james
  Folder ready: /srv/assets/james
  Samba account already exists: james
Processing emma (artists)...
  Group already exists: artists
  User already exists: emma
  Folder ready: /srv/assets/emma
  Samba account already exists: emma
Processing olivia (artists)...
  Group already exists: artists
  User already exists: olivia
  Folder ready: /srv/assets/olivia
  Samba account already exists: olivia
Processing sophia (artists)...
  Group already exists: artists
  User already exists: sophia
  Folder ready: /srv/assets/sophia
  Samba account already exists: sophia
Processing mia (artists)...
  Group already exists: artists
  User already exists: mia
  Folder ready: /srv/assets/mia
  Samba account already exists: mia
Processing noah (testers)...
  Group already exists: testers
  User already exists: noah
  Folder ready: /srv/assets/noah
  Samba account already exists: noah
Processing liam (testers)...
  Group already exists: testers
  User already exists: liam
  Folder ready: /srv/assets/liam
  Samba account already exists: liam
Processing dina (producers)...
  Group already exists: producers
  User already exists: dina
  Folder ready: /srv/assets/dina
  Samba account already exists: dina
Share [assets] already configured.
Linux onboarding completed: 12 employees.
```

## Result on the server

```
$ sudo ls -l /srv/assets
total 52
drwxrws--- 2 alex   programmers 4096 Dec 27 10:28 alex
drwxrws--- 2 daniel programmers 4096 Dec 27 10:28 daniel
drwxrws--- 2 dina   producers   4096 Dec 27 10:28 dina
drwxrws--- 2 emma   artists     4096 Dec 27 10:28 emma
drwxrws--- 2 james  programmers 4096 Dec 27 10:28 james
drwxrws--- 2 liam   testers     4096 Dec 27 10:28 liam
drwxrws--- 2 mark   programmers 4096 Dec 27 10:28 mark
drwxrws--- 2 mia    artists     4096 Dec 27 10:28 mia
drwxrws--- 2 noah   testers     4096 Dec 27 10:28 noah
drwxrws--- 2 olivia artists     4096 Dec 27 10:28 olivia
drwxrws--- 2 sarah  programmers 4096 Dec 27 10:28 sarah
drwxrws--- 2 root   nomad       4096 Dec 27 10:28 shared
drwxrws--- 2 sophia artists     4096 Dec 27 10:28 sophia
$ sudo pdbedit -L
alex:1001:
sarah:1003:
james:1005:
daniel:1002:
mark:1004:
emma:1006:
olivia:1007:
sophia:1008:
mia:1009:
noah:1010:
liam:1011:
dina:1012:
$ systemctl is-active smbd
active
```

The `$` lines in this block are labels printed with `echo`. The original labels left out `sudo`; they were corrected here to match the commands that were run. The output is unchanged. The file times are the VM clock, not Almaty time.

The Samba password prompt of the script is not shown in the run 1 transcript. In run 2 all accounts already existed, so the script did not ask for a password.

## Related evidence

`milestone2-windows-onboarding.md` covers the Windows onboarding and the test of this share from the Windows workstation: `alex` could write to the `alex` folder and was denied access to the `mia` folder.

## Row for the "AI use" table in README.md

| Tool | What for |
|---|---|
| Claude | formatting this evidence |
