$t = @'
# Lab 8: Bandit 0 to 12, and my first bash script

Pair: Nurbolat Adilkhan (worked alone) · Date: December 2026

## Levels

| Level | Command | Reasoning |
|-------|---------|-----------|
| 0 → 1 | `cat readme` | The goal said the password is in a file called readme in the home folder. |
| 1 → 2 | `cat ./-` | The file is called `-`, and `cat -` would read the keyboard, so I used the path `./-`. |
| 2 → 3 | `cat "name with spaces"` | The file name has spaces, so I put it in quotes to make it one name. |
| 3 → 4 | `ls -la`, `cat ./...Hiding-From-You` | The file is hidden (its name starts with a dot), and `ls -la` shows hidden files. |
| 4 → 5 | `file ./*`, then `cat` | Only one file had readable text, and `file` shows the type of each one. |
| 5 → 6 | `find . -type f -size 1033c ! -executable` | The goal gave three properties, and find can select files by type, size and the executable bit. |
| 6 → 7 | `find / -user bandit7 -group bandit6 -size 33c 2>/dev/null` | The file could be anywhere, so I searched from `/` by owner, group and size and hid the permission errors. |
| 7 → 8 | `grep millionth data.txt` | The password is on the line with the word millionth in a huge file. |
| 8 → 9 | `sort data.txt \| uniq -u` | `uniq -u` shows lines that are not repeated, but it only sees neighbours, so I sorted first. |
| 9 → 10 | `strings data.txt \| grep ==` | `strings` takes the readable parts out of a binary file, and `grep` keeps the line with the equal signs. |
| 10 → 11 | `base64 -d data.txt` | The data is encoded in base64, and `-d` decodes it. |
| 11 → 12 | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | The letters were rotated by 13 places, and `tr` swaps each letter back. |
| 12 → 13 | `xxd -r`, then `file`, `gzip -d`, `bzip2 -d`, `tar -xf` many times | The file is a hexdump of a file packed many times, so `xxd -r` brings the data back and `file` tells me which unpacker to use each time. |

## The script

`scripts/bandit.sh` takes one argument, the level number, and connects me to that level with ssh on port 2220. It replaces the connection command I typed at every level, where only the user name changed. It refuses to run in three cases: no argument or too many arguments, an argument that is not a number, and a number above 34. The refusal messages go to standard error and the exit code is 1. There are no passwords in the script: ssh asks for the password by itself.

## What did not work the first time

- Level 3: I typed `cat /...`, which is a path from the root of the disk, not the file in the current folder. I used `cat ./...Hiding-From-You`.
- Level 5: `cat ./*` failed with "Is a directory", because the maybehere folders hold the files. `find` solved it.
- Level 12: I used `cat` on a tar archive and the terminal filled with garbage. `file` showed it was an archive and `tar -xf` unpacked it.
- Script: I first tried to create the script on the Bandit server, which does not allow writing, and got an error. I wrote it in my own Debian machine.

## Evidence

- evidence/script-run-level-5.txt: the script connecting as bandit5.
- evidence/script-run-no-argument.txt: the refusal and its exit code.
- evidence/shellcheck-clean.txt: ShellCheck with no findings.

## AI use

- scripts/bandit.sh: Claude (Anthropic) wrote the first version of the script and explained each line. I tested it, ran ShellCheck on it and ran it against the game myself.
- Levels 0 to 12 (the Levels table): Claude gave hints about which commands to read about and, on some levels, suggested the command and explained its parts. I ran every command on the Bandit server myself, found the passwords myself and kept them in a private file outside the repository.
- README.md: Claude drafted the table and the section texts, and I checked them against what I did.
'@
[IO.File]::WriteAllText("$PWD\repo_starter\labs\lab08-bandit\README.md", $t, (New-Object Text.UTF8Encoding $false))
Get-Content repo_starter\labs\lab08-bandit\README.md -TotalCount 6
