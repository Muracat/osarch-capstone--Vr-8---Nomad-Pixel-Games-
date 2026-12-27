# Milestone 2 evidence: Windows employee onboarding

- **Project:** Nomad Pixel Games (Capstone, variant 8)
- **Date:** 27.12.2026
- **Machine:** Windows 11 VM `lab02-windows` (hostname `DESKTOP-F2Q5IDF`; this is the node `ws-art-01`, 10.20.30.21, in `docs/architecture.md`), Windows PowerShell 5.1, run as Administrator
- **Script:** `scripts/PowerShell/onboard-windows.ps1`
- **Input:** `data/employees.csv` (12 employees)
- **Note:** the runs below were made with the files directly in `scripts/`. They were later moved to `scripts/bash/` and `scripts/PowerShell/`; only the usage comments and the default path to `data/employees.csv` changed.

## What the script does

- creates the local team groups and a local account for each employee;
- adds each account to its team group and to the built-in `Users` group;
- creates a private folder `C:\Company\Users\<username>` (SYSTEM and Administrators: full control, employee: modify);
- asks once for a temporary password, only if some accounts do not exist yet (the password is not stored in the script).

## Run 1: first onboarding

Runs 1 and 2 used the first version of the script.

```
PS C:\nomad> .\scripts\onboard-windows.ps1
Processing alex (programmers)...
  Created group: programmers
  Created user: alex
  Added alex to programmers
  Personal folder ready: C:\Company\Users\alex
Processing daniel (programmers)...
  Group already exists: programmers
  Created user: daniel
  Added daniel to programmers
  Personal folder ready: C:\Company\Users\daniel
Processing sarah (programmers)...
  Group already exists: programmers
  Created user: sarah
  Added sarah to programmers
  Personal folder ready: C:\Company\Users\sarah
Processing mark (programmers)...
  Group already exists: programmers
  Created user: mark
  Added mark to programmers
  Personal folder ready: C:\Company\Users\mark
Processing james (programmers)...
  Group already exists: programmers
  Created user: james
  Added james to programmers
  Personal folder ready: C:\Company\Users\james
Processing emma (artists)...
  Created group: artists
  Created user: emma
  Added emma to artists
  Personal folder ready: C:\Company\Users\emma
Processing olivia (artists)...
  Group already exists: artists
  Created user: olivia
  Added olivia to artists
  Personal folder ready: C:\Company\Users\olivia
Processing sophia (artists)...
  Group already exists: artists
  Created user: sophia
  Added sophia to artists
  Personal folder ready: C:\Company\Users\sophia
Processing mia (artists)...
  Group already exists: artists
  Created user: mia
  Added mia to artists
  Personal folder ready: C:\Company\Users\mia
Processing noah (testers)...
  Created group: testers
  Created user: noah
  Added noah to testers
  Personal folder ready: C:\Company\Users\noah
Processing liam (testers)...
  Group already exists: testers
  Created user: liam
  Added liam to testers
  Personal folder ready: C:\Company\Users\liam
Processing dina (producers)...
  Created group: producers
  Created user: dina
  Added dina to producers
  Personal folder ready: C:\Company\Users\dina
Windows onboarding completed.
```

## Run 2: running it again creates nothing twice

```
PS C:\nomad> .\scripts\onboard-windows.ps1
Processing alex (programmers)...
  Group already exists: programmers
  User already exists: alex
  alex is already in programmers
  Personal folder ready: C:\Company\Users\alex
Processing daniel (programmers)...
  Group already exists: programmers
  User already exists: daniel
  daniel is already in programmers
  Personal folder ready: C:\Company\Users\daniel
Processing sarah (programmers)...
  Group already exists: programmers
  User already exists: sarah
  sarah is already in programmers
  Personal folder ready: C:\Company\Users\sarah
Processing mark (programmers)...
  Group already exists: programmers
  User already exists: mark
  mark is already in programmers
  Personal folder ready: C:\Company\Users\mark
Processing james (programmers)...
  Group already exists: programmers
  User already exists: james
  james is already in programmers
  Personal folder ready: C:\Company\Users\james
Processing emma (artists)...
  Group already exists: artists
  User already exists: emma
  emma is already in artists
  Personal folder ready: C:\Company\Users\emma
Processing olivia (artists)...
  Group already exists: artists
  User already exists: olivia
  olivia is already in artists
  Personal folder ready: C:\Company\Users\olivia
Processing sophia (artists)...
  Group already exists: artists
  User already exists: sophia
  sophia is already in artists
  Personal folder ready: C:\Company\Users\sophia
Processing mia (artists)...
  Group already exists: artists
  User already exists: mia
  mia is already in artists
  Personal folder ready: C:\Company\Users\mia
Processing noah (testers)...
  Group already exists: testers
  User already exists: noah
  noah is already in testers
  Personal folder ready: C:\Company\Users\noah
Processing liam (testers)...
  Group already exists: testers
  User already exists: liam
  liam is already in testers
  Personal folder ready: C:\Company\Users\liam
Processing dina (producers)...
  Group already exists: producers
  User already exists: dina
  dina is already in producers
  Personal folder ready: C:\Company\Users\dina
Windows onboarding completed.
```

## Problem found and fixed

The check after run 2 showed that the personal folders kept inherited permissions, so other users could read and change the files:

```
PS C:\nomad> icacls C:\Company\Users\alex
C:\Company\Users\alex DESKTOP-F2Q5IDF\alex:(OI)(CI)(M)
                      BUILTIN\Administrators:(I)(OI)(CI)(F)
                      NT AUTHORITY\SYSTEM:(I)(OI)(CI)(F)
                      BUILTIN\Users:(I)(OI)(CI)(RX)
                      NT AUTHORITY\Authenticated Users:(I)(M)
                      NT AUTHORITY\Authenticated Users:(I)(OI)(CI)(IO)(M)

Successfully processed 1 files; Failed processing 0 files
```

The script was changed to remove inherited rights (`icacls /inheritance:r`) and to add accounts to `Users`.

## Run 3: fixed script on the existing accounts

The first attempt was blocked by the execution policy, because it was a new PowerShell window. After `Set-ExecutionPolicy -Scope Process` it ran:

```
PS C:\nomad> Set-ExecutionPolicy -Scope Process Bypass -Force
PS C:\nomad> .\scripts\onboard-windows.ps1
Processing alex (programmers)...
  Group already exists: programmers
  User already exists: alex
  alex is already in programmers
  Personal folder ready: C:\Company\Users\alex
Processing daniel (programmers)...
  Group already exists: programmers
  User already exists: daniel
  daniel is already in programmers
  Personal folder ready: C:\Company\Users\daniel
Processing sarah (programmers)...
  Group already exists: programmers
  User already exists: sarah
  sarah is already in programmers
  Personal folder ready: C:\Company\Users\sarah
Processing mark (programmers)...
  Group already exists: programmers
  User already exists: mark
  mark is already in programmers
  Personal folder ready: C:\Company\Users\mark
Processing james (programmers)...
  Group already exists: programmers
  User already exists: james
  james is already in programmers
  Personal folder ready: C:\Company\Users\james
Processing emma (artists)...
  Group already exists: artists
  User already exists: emma
  emma is already in artists
  Personal folder ready: C:\Company\Users\emma
Processing olivia (artists)...
  Group already exists: artists
  User already exists: olivia
  olivia is already in artists
  Personal folder ready: C:\Company\Users\olivia
Processing sophia (artists)...
  Group already exists: artists
  User already exists: sophia
  sophia is already in artists
  Personal folder ready: C:\Company\Users\sophia
Processing mia (artists)...
  Group already exists: artists
  User already exists: mia
  mia is already in artists
  Personal folder ready: C:\Company\Users\mia
Processing noah (testers)...
  Group already exists: testers
  User already exists: noah
  noah is already in testers
  Personal folder ready: C:\Company\Users\noah
Processing liam (testers)...
  Group already exists: testers
  User already exists: liam
  liam is already in testers
  Personal folder ready: C:\Company\Users\liam
Processing dina (producers)...
  Group already exists: producers
  User already exists: dina
  dina is already in producers
  Personal folder ready: C:\Company\Users\dina
Windows onboarding completed.
PS C:\nomad> icacls C:\Company\Users\alex
C:\Company\Users\alex BUILTIN\Administrators:(OI)(CI)(F)
                      NT AUTHORITY\SYSTEM:(OI)(CI)(F)
                      DESKTOP-F2Q5IDF\alex:(OI)(CI)(M)

Successfully processed 1 files; Failed processing 0 files
PS C:\nomad> Get-LocalGroupMember -SID S-1-5-32-545

ObjectClass Name                             PrincipalSource
----------- ----                             ---------------
User        DESKTOP-F2Q5IDF\alex             Local
User        DESKTOP-F2Q5IDF\daniel           Local
User        DESKTOP-F2Q5IDF\dina             Local
User        DESKTOP-F2Q5IDF\emma             Local
User        DESKTOP-F2Q5IDF\james            Local
User        DESKTOP-F2Q5IDF\liam             Local
User        DESKTOP-F2Q5IDF\mark             Local
User        DESKTOP-F2Q5IDF\mia              Local
User        DESKTOP-F2Q5IDF\noah             Local
User        DESKTOP-F2Q5IDF\olivia           Local
User        DESKTOP-F2Q5IDF\sarah            Local
User        DESKTOP-F2Q5IDF\sophia           Local
Group       NT AUTHORITY\Authenticated Users Unknown
Group       NT AUTHORITY\INTERACTIVE         Unknown
```

## Run 4: running the fixed script again changes nothing

The first command in this block disconnects the share that was used for the test in "Access to the server share" below.

```
PS C:\nomad> net use \\10.20.30.10\assets /delete
>> .\scripts\onboard-windows.ps1
\\10.20.30.10\assets was deleted successfully.

Processing alex (programmers)...
  Group already exists: programmers
  User already exists: alex
  alex is already in programmers
  Personal folder ready: C:\Company\Users\alex
Processing daniel (programmers)...
  Group already exists: programmers
  User already exists: daniel
  daniel is already in programmers
  Personal folder ready: C:\Company\Users\daniel
Processing sarah (programmers)...
  Group already exists: programmers
  User already exists: sarah
  sarah is already in programmers
  Personal folder ready: C:\Company\Users\sarah
Processing mark (programmers)...
  Group already exists: programmers
  User already exists: mark
  mark is already in programmers
  Personal folder ready: C:\Company\Users\mark
Processing james (programmers)...
  Group already exists: programmers
  User already exists: james
  james is already in programmers
  Personal folder ready: C:\Company\Users\james
Processing emma (artists)...
  Group already exists: artists
  User already exists: emma
  emma is already in artists
  Personal folder ready: C:\Company\Users\emma
Processing olivia (artists)...
  Group already exists: artists
  User already exists: olivia
  olivia is already in artists
  Personal folder ready: C:\Company\Users\olivia
Processing sophia (artists)...
  Group already exists: artists
  User already exists: sophia
  sophia is already in artists
  Personal folder ready: C:\Company\Users\sophia
Processing mia (artists)...
  Group already exists: artists
  User already exists: mia
  mia is already in artists
  Personal folder ready: C:\Company\Users\mia
Processing noah (testers)...
  Group already exists: testers
  User already exists: noah
  noah is already in testers
  Personal folder ready: C:\Company\Users\noah
Processing liam (testers)...
  Group already exists: testers
  User already exists: liam
  liam is already in testers
  Personal folder ready: C:\Company\Users\liam
Processing dina (producers)...
  Group already exists: producers
  User already exists: dina
  dina is already in producers
  Personal folder ready: C:\Company\Users\dina
Windows onboarding completed.
```

## Permissions on all 12 personal folders

Checked after run 3 and before run 4. Every folder allows only Administrators, SYSTEM and its own employee; there are no inherited entries, marked `(I)`, left.

```
PS C:\nomad> Get-ChildItem C:\Company\Users | ForEach-Object { icacls $_.FullName }
C:\Company\Users\alex BUILTIN\Administrators:(OI)(CI)(F)
                      NT AUTHORITY\SYSTEM:(OI)(CI)(F)
                      DESKTOP-F2Q5IDF\alex:(OI)(CI)(M)

Successfully processed 1 files; Failed processing 0 files
C:\Company\Users\daniel BUILTIN\Administrators:(OI)(CI)(F)
                        NT AUTHORITY\SYSTEM:(OI)(CI)(F)
                        DESKTOP-F2Q5IDF\daniel:(OI)(CI)(M)

Successfully processed 1 files; Failed processing 0 files
C:\Company\Users\dina BUILTIN\Administrators:(OI)(CI)(F)
                      NT AUTHORITY\SYSTEM:(OI)(CI)(F)
                      DESKTOP-F2Q5IDF\dina:(OI)(CI)(M)

Successfully processed 1 files; Failed processing 0 files
C:\Company\Users\emma BUILTIN\Administrators:(OI)(CI)(F)
                      NT AUTHORITY\SYSTEM:(OI)(CI)(F)
                      DESKTOP-F2Q5IDF\emma:(OI)(CI)(M)

Successfully processed 1 files; Failed processing 0 files
C:\Company\Users\james BUILTIN\Administrators:(OI)(CI)(F)
                       NT AUTHORITY\SYSTEM:(OI)(CI)(F)
                       DESKTOP-F2Q5IDF\james:(OI)(CI)(M)

Successfully processed 1 files; Failed processing 0 files
C:\Company\Users\liam BUILTIN\Administrators:(OI)(CI)(F)
                      NT AUTHORITY\SYSTEM:(OI)(CI)(F)
                      DESKTOP-F2Q5IDF\liam:(OI)(CI)(M)

Successfully processed 1 files; Failed processing 0 files
C:\Company\Users\mark BUILTIN\Administrators:(OI)(CI)(F)
                      NT AUTHORITY\SYSTEM:(OI)(CI)(F)
                      DESKTOP-F2Q5IDF\mark:(OI)(CI)(M)

Successfully processed 1 files; Failed processing 0 files
C:\Company\Users\mia BUILTIN\Administrators:(OI)(CI)(F)
                     NT AUTHORITY\SYSTEM:(OI)(CI)(F)
                     DESKTOP-F2Q5IDF\mia:(OI)(CI)(M)

Successfully processed 1 files; Failed processing 0 files
C:\Company\Users\noah BUILTIN\Administrators:(OI)(CI)(F)
                      NT AUTHORITY\SYSTEM:(OI)(CI)(F)
                      DESKTOP-F2Q5IDF\noah:(OI)(CI)(M)

Successfully processed 1 files; Failed processing 0 files
C:\Company\Users\olivia BUILTIN\Administrators:(OI)(CI)(F)
                        NT AUTHORITY\SYSTEM:(OI)(CI)(F)
                        DESKTOP-F2Q5IDF\olivia:(OI)(CI)(M)

Successfully processed 1 files; Failed processing 0 files
C:\Company\Users\sarah BUILTIN\Administrators:(OI)(CI)(F)
                       NT AUTHORITY\SYSTEM:(OI)(CI)(F)
                       DESKTOP-F2Q5IDF\sarah:(OI)(CI)(M)

Successfully processed 1 files; Failed processing 0 files
C:\Company\Users\sophia BUILTIN\Administrators:(OI)(CI)(F)
                        NT AUTHORITY\SYSTEM:(OI)(CI)(F)
                        DESKTOP-F2Q5IDF\sophia:(OI)(CI)(M)

Successfully processed 1 files; Failed processing 0 files
```

## Access to the server share

Also done before run 4. The workstation connected to the Samba share `\\10.20.30.10\assets` with the Samba account `alex`. Writing a file to the `alex` folder worked. Opening the folder of `mia`, who is in another team, was denied.

```
PS C:\nomad> net use \\10.20.30.10\assets /user:alex *
>> "test" > \\10.20.30.10\assets\alex\test.txt
>> dir \\10.20.30.10\assets\alex
Type the password for \\10.20.30.10\assets:
The command completed successfully.



    Directory: \\10.20.30.10\assets\alex


Mode                 LastWriteTime         Length Name
----                 -------------         ------ ----
-a----        12/27/2026   3:05 AM             14 test.txt


PS C:\nomad> dir \\10.20.30.10\assets\mia
dir : Access to the path '\\10.20.30.10\assets\mia' is denied.
At line:1 char:1
+ dir \\10.20.30.10\assets\mia
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : PermissionDenied: (\\10.20.30.10\assets\mia:String) [Get-ChildItem], UnauthorizedAccessException
    + FullyQualifiedErrorId : DirUnauthorizedAccessError,Microsoft.PowerShell.Commands.GetChildItemCommand
```

Only the `alex` account was tested, and only against these two folders. `test.txt` is a test file.

## Notes

- The password prompt of the onboarding script is not shown in the run 1 transcript. In runs 2 to 4 all accounts already existed, so the script did not ask for a password.
- Transcript times come from the VM clock, which is set to another time zone.

## Row for the "AI use" table in README.md

| Tool | What for |
|---|---|
| Claude | formatting this evidence |
