# Lab 7: CLI dojo

Pair: Nurbolat Adilkhan (worked alone) · Started: 04:57 PM · Finished: 05:25 PM
Environment: Windows 11 guest (Command Prompt, no graphical tools), 6 December 2026

| # | Challenge | Command | Time |
|---|-----------|---------|------|
| 1 | Print the full path of the current folder | `cd` | 04:57 PM |
| 2 | Create C:\dojo\a\b\c | `mkdir C:\dojo\a\b\c` | 04:57 PM |
| 3 | Write today's date into info.txt | `date /t > C:\dojo\info.txt` | 04:57 PM |
| 4 | Append the computer name, print the file | `hostname >> C:\dojo\info.txt` and `type C:\dojo\info.txt` | 04:57 PM |
| 5 | Print home folder and computer name | `echo %USERPROFILE% %COMPUTERNAME%` | 04:57 PM |
| 6 | List every net*.exe in System32 | `dir /b C:\Windows\System32\net*.exe` | 04:58 PM |
| 7 | Count the .dll files in System32 | `dir /b C:\Windows\System32\*.dll \| find /c /v ""` | 04:58 PM |
| 8 | Show IPv4 address and default gateway | `ipconfig \| findstr "IPv4 Gateway"` | 04:58 PM |
| 9 | Show the MAC address | `getmac` | 04:58 PM |
| 10 | Ping the default gateway twice | `ping -n 2 10.0.2.1` | 05:23 PM * |
| 11 | IP of ubuntu.com and the DNS server that answered | `nslookup ubuntu.com` | 05:23 PM * |
| 12 | Route to 8.8.8.8 without name lookups | `tracert -d 8.8.8.8` | 04:58 PM |
| 13 | Which PID listens on port 135 | `netstat -ano \| findstr :135` | 04:58 PM |
| 14 | Turn that PID into a program name | `tasklist /fi "PID eq 596"` | 05:23 PM * |
| 15 | Start Notepad, then end it | `start notepad` and `taskkill /f /im notepad.exe` | 05:24 PM * |
| 16 | List svchost.exe with the services inside | `tasklist /svc /fi "imagename eq svchost.exe"` | 05:25 PM * |
| 17 | Files in C:\Windows\Logs changed in the last 7 days | `forfiles /p C:\Windows\Logs /s /d +11/29/2026 /c "cmd /c echo @path @fdate"` | 05:07 PM |
| 18 | When the machine last booted (Administrator) | `systeminfo \| findstr /c:"Boot Time"` | 05:25 PM * |
| 19 | Mirror C:\dojo to C:\dojo-copy, skip *.txt, write a log | `robocopy C:\dojo C:\dojo-copy /MIR /XF *.txt /LOG:C:\dojo-robocopy.log` | 05:11 PM |
| 20 | Check system files without repairing (Administrator) | `sfc /verifyonly` | 05:20 PM |

\* The first run of these steps was in a console window that I closed by mistake, so the time is from a second run of the same command a few minutes later. The command is the same.

## Key results
- 7: 3441 .dll files in System32.
- 8: IPv4 address 10.0.2.4, default gateway 10.0.2.1.
- 11: DNS server 192.168.1.1 answered, ubuntu.com is 185.125.190.21 (and other addresses).
- 13 and 14: port 135 is listened to by PID 596, which is svchost.exe (RpcEptMapper, RpcSs).
- 16: 69 svchost.exe processes at 05:25 PM (the evidence file was made a little earlier and lists 71, because the number of processes changes while Windows runs).
- 18: the machine booted at 4:54:24 PM on 12/6/2026.
- 20: Windows Resource Protection did not find any integrity violations. It means the protected system files are not damaged. The check-only switch does not repair anything.

## Read the help
- 17: `forfiles /?` The /D switch selects files by date. With a plus sign and a date in MM/dd/yyyy format it selects files changed on or after that date, with a minus sign it selects older files. I used /D +11/29/2026 (7 days before 12/06/2026), because /D -7 would give files older than 7 days.
- 19: `robocopy /?` The switches I needed: /MIR mirrors the folder (copy plus delete extra files), /XF *.txt excludes files by mask, /LOG:file writes the result to a log file. I put the log outside the source folder so the log is not copied into the mirror.

## Five hardest
evidence/output-for-five-hardest.txt has the output of challenges 13, 16, 17, 18 and 19, each with a header line. It was made with redirection (>>), not screenshots.

## What did not work the first time
- 10: I pasted the command with the word for the gateway still in it, and Windows said it could not find the host. I replaced it with the real gateway address, 10.0.2.1.
- 14: the command was cut off while pasting, and the shell opened the "Enter the new time" prompt (time without /t). The input was rejected and I left it with Enter, the system time did not change. I ran the command again in full.
- 15: `taskkill /im notepad.exe` said the process can only be terminated forcefully. With /f it said the process was not found, because Notepad in Windows 11 starts as a small process that is replaced by another with a new PID. A wait of 3 seconds after `start notepad` (`timeout /t 3`) and then `taskkill /f /im notepad.exe` worked.
- 17: in the normal window forfiles printed Access is denied for two system folders (MeasuredBoot, Telephony). The list of files was still printed. For the evidence file I ran it in the Administrator window.
- 18: I opened the Administrator window in PowerShell, where the & character is not allowed. I switched to cmd and ran the command again.
- I closed the console window by mistake after finishing, so six of the times (10, 11, 14, 15, 16, 18) are from a second run.

## AI use
Claude (Claude Code) gave me the commands and a README template, and explained the errors. I typed and ran every command myself and pasted the output back.
