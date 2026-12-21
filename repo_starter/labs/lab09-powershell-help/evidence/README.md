# Lab 9: The help-system scavenger hunt

Pair: Nurbolat Adilkhan (worked alone) · Date: December 2026
Environment: Windows 11 guest, PowerShell 7.7.1 with Update-Help done. Only the built-in help of PowerShell and CMD was used.

## Questions

### Q1: stop a service

**Answer:** Stop-Service stops a service. The parameter -Force makes it stop even when the service has dependent services. The help says: "Forces the cmdlet to stop a service even if that service has dependent services."

**Path:** Get-Command -Verb Stop → Get-Help Stop-Service -Examples → Get-Help Stop-Service -Parameter Force

**Note:** The first command showed a long list of Stop-* commands, and I picked Stop-Service from it. Example 3 already had -Force in it, and -Parameter Force confirmed what it does.

### Q2: list a folder and go into every subfolder

**Answer:** Get-ChildItem lists the contents of a folder. The parameter -Recurse makes it go into every subfolder. The help says: "Gets the items in the specified locations and in all child items of the locations."

**Path:** Get-Command *item* → Get-Help Get-ChildItem -Parameter Recurse

**Note:** Get-Command *item* gave a long list of Item commands (Copy-Item, Move-Item, Remove-Item and so on). I chose Get-ChildItem because its name says it gets the child items of a folder.

### Q3: hidden files

**Answer:** The parameter -Force shows hidden files. There is more than one way. The parameter -Hidden shows only the hidden items, and -Attributes Hidden does the same (the help also gives the short form H). -Force is different: it shows hidden and system files together with the normal ones.

**Path:** Get-Help Get-ChildItem -Parameter Force → Get-Help Get-ChildItem -Parameter Hidden → Get-Help Get-ChildItem -Parameter Attributes

**Note:** The help for -Force says it gets "items that otherwise can't be accessed by the user, such as hidden or system files". The help for -Hidden says: "To get only hidden items, use the Hidden parameter or the Attributes parameter with the Hidden property." That is where I found the other two ways. -Hidden and -Attributes only work in the FileSystem provider.

### Q4: the 20 newest events from the System log

**Answer:** `Get-WinEvent -LogName System -MaxEvents 20`. The help for -MaxEvents says: "Specifies the maximum number of events that are returned." I ran the command and it gave 20 events, from the newest (3:38 PM) down to the oldest of the 20 (3:22 PM).

**Path:** Get-Help Get-WinEvent -Examples → Get-Help Get-WinEvent -Parameter MaxEvents → Get-WinEvent -LogName System -MaxEvents 20

**Note:** The examples have no ready command for the System log. Example 13 uses -MaxEvents 100 and says the events are displayed "from newest to oldest", so I knew -MaxEvents gives the newest ones. The output is grouped by provider name, which looks confusing, but the time column still goes from new to old.

### Q5: wildcards in -Name of Get-Process

**Answer:** Yes. The help for -Name says "You can specify multiple process names separated by commas and use wildcard characters", and the line in the parameter table says: "Accept wildcard characters? true".

**Path:** Get-Help Get-Process -Parameter Name

### Q6: what is gci, and its other aliases

**Answer:** gci is an alias of Get-ChildItem. The other aliases of the same command on my machine are dir and ls.

**Path:** Get-Alias gci → Get-Alias -Definition Get-ChildItem

**Note:** The first command only told me what gci points to. The second one lists all the aliases of Get-ChildItem, which is what the question asks for.

### Q7: all cmdlets with the noun Item

**Answer:** There are 9: Clear-Item, Copy-Item, Get-Item, Invoke-Item, Move-Item, New-Item, Remove-Item, Rename-Item and Set-Item.

**Path:** Get-Command -Noun Item → (Get-Command -Noun Item).Count

**Note:** The earlier search Get-Command *item* gave more names, because it also matched nouns like ItemProperty (Copy-ItemProperty and so on). -Noun Item matches only the exact noun, so the count is 9.

### Q8: Create or New

**Answer:** The verb should be New. The list of approved verbs has New ("Creates a resource") and has no Create. The command that shows the list is Get-Verb. The built-in command for creating a user, New-LocalUser, is named the same way.

**Path:** Get-Verb → Get-Help New-LocalUser

**Note:** Get-Verb prints a long list grouped by Common, Communications, Data, Diagnostic, Lifecycle, Security and Other. I looked through it for a verb that creates things, and New in the Common group is the one.

### Q9: which properties of a process hold its memory use

**Answer:** There are many. Some of them: WorkingSet64 (alias WS), PagedMemorySize64 (alias PM), VirtualMemorySize64 (alias VM), PrivateMemorySize64, NonpagedSystemMemorySize64 (alias NPM) and PeakWorkingSet64. There are also the older versions without 64, such as WorkingSet, which are int and not long.

**Path:** Get-Process | Get-Member

**Note:** The output is long, so I looked for names with Memory and WorkingSet in them. The AliasProperty rows at the top (WS, PM, VM, NPM) show which real property each short name points to.

### Q10: the type of the objects that Get-Service returns

**Answer:** Get-Member prints the type name System.Service.ServiceController#StartupType. In the same output, the DependentServices property is of type System.ServiceProcess.ServiceController[], so the objects are service controller objects. The "#StartupType" part is added to the name, because the objects also have the extra properties StartupType, Description and BinaryPathName.

**Path:** Get-Service | Get-Member

**Note:** I found the answer in the TypeName line at the very top of the Get-Member output.

### Q11: comparison operators in about_ and the case-sensitive one

**Answer:** The topic is about_Comparison_Operators. The operator that compares two strings for equality and is case-sensitive is -ceq. The help says: "To make a comparison operator case-sensitive, add a c after the -. For example, -ceq is the case-sensitive version of -eq."

**Path:** Get-Help about_* → Get-Help about_Comparison_Operators

**Note:** Get-Help about_* only prints the names of the topics, so I picked the one with Comparison_Operators in its name and then read it. It is a long page, and the case-sensitive part is in the "Common features" section.

### Q12: a cmdlet that tests TCP port 443

**Answer:** Test-NetConnection (alias TNC). The command for example.com is `Test-NetConnection -ComputerName example.com -Port 443`. The help for -Port says it is an int, it is required in the RemotePort parameter set, and its alias is RemotePort.

**Path:** Get-Command -Verb Test → Get-Help Test-NetConnection -Examples → Get-Help Test-NetConnection -Parameter Port

**Note:** Dead end: Get-Help Test-NetConnection -Examples did not show any examples. It said "Get-Help cannot find the Help files for this cmdlet on this computer. It is displaying only partial help." and told me to use Update-Help. So I used -Parameter Port, which still worked. The list from Get-Command -Verb Test also had Test-Connection, but the Test-NetConnection name made me think of connection to a port.

### Q13: what -WhatIf does

**Answer:** -WhatIf "displays a message that describes the effect of the command, instead of executing the command". The topic that explains it once for every command that has it is about_CommonParameters, in the part called "Risk management parameters". The example there is `Remove-Item Date.csv -WhatIf`.

**Path:** Get-Help about_* → Get-Help about_CommonParameters

**Note:** about_CommonParameters is the topic with the parameters that work with any cmdlet. WhatIf and Confirm are listed in it as risk management parameters.

### Q14: write objects to a CSV file without overwriting

**Answer:** Export-Csv writes objects to a CSV file. The parameter -NoClobber stops it from overwriting a file that already exists. The help says: "Use this parameter so that Export-Csv does not overwrite an existing file. By default, if the file exists in the specified path, Export-Csv overwrites the file without warning."

**Path:** Get-Command -Verb Export → Get-Help Export-Csv -Parameter NoClobber

**Note:** The list of Export commands is long and also has Export-Clixml. I chose Export-Csv because the question says CSV.

### Q15: the execution policy

**Answer:** The execution policy on my machine is RemoteSigned. It is set at the LocalMachine scope, and all the other scopes are Undefined. The cmdlet that changes it is Set-ExecutionPolicy. To change it only for my user, the parameter is -Scope and the value is CurrentUser. The help says CurrentUser "affects only the current user".

**Path:** Get-ExecutionPolicy → Get-ExecutionPolicy -List → Get-Command *ExecutionPolicy* → Get-Help Set-ExecutionPolicy -Parameter Scope

**Note:** Get-ExecutionPolicy alone only shows the effective policy. With -List I could see that the policy comes from the LocalMachine scope.

## The same three questions in CMD

I used cmd.exe and only its own help. The raw output is in evidence/cmd-equivalents.txt.

### Q1 in CMD: stop a service

**Answer:** `net stop service` stops a Windows service. I could not find any switch that stops a service together with the services that depend on it, like -Force in PowerShell. The help only says: "Some services are dependent on others. Stopping one service can stop others."

**Help I read:** `sc stop /?` and `net help stop`

**What I could not find:** `sc stop /?` did not show any help. It printed "[SC] OpenService FAILED 123: The filename, directory name, or volume label syntax is incorrect.", because sc took /? as the name of a service. `net help stop` is short and mostly a list of service names. Neither page has a parameter list or an example.

### Q2 in CMD: list a folder and go into subfolders

**Answer:** `dir` lists a folder, and `dir /S` goes into all subfolders. The help says: "/S Displays files in specified directory and all subdirectories."

**Help I read:** `dir /?`

**What I could not find:** nothing missing here. The help is one long block, and I had to read all of it to find /S.

### Q3 in CMD: hidden files

**Answer:** `dir /A:H` shows hidden files. In the help, /A takes attributes, and "H Hidden files" is one of them.

**Help I read:** `dir /?` (and a second run with findstr to pick out the lines about attributes and hidden)

**What I could not find:** the help does not say what plain `dir /A` does without attributes, so I did not find a way to see hidden and normal files together. I also found no parameter that works like -Force. The `-` prefix means "not", so `/A:-H` hides hidden files.

## Which help was harder to use

CMD help was harder for me. In PowerShell I could find a command without knowing its name: Get-Command -Verb Stop showed Stop-Service, and Get-Command -Noun Item gave me exactly 9 commands. Then Get-Help Stop-Service -Parameter Force gave me one exact line about what -Force does, and Get-Process | Get-Member showed me every property of a process object, such as WorkingSet64. CMD only returns text, so nothing like Get-Member exists there. In CMD the help let me down on the first question: `sc stop /?` did not print any help, it tried to open a service called "/?" and failed with error 123, and `net help stop` only listed service names and had no parameters. dir /? is complete, but it is one long block that I had to read from top to bottom. PowerShell was not easy either: I had to run Update-Help first, I opened Windows PowerShell 5.1 before I found PowerShell 7, and Get-Help Test-NetConnection -Examples showed no examples at all. Still, every dead end in PowerShell told me what to do next, while the dead end in CMD was only an error code.
