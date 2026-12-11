<!-- AI-generated documentation (not reviewed by a human) -->
# User-scripts Suite

A personal collection of Bash scripts for Arch Linux. The **Suite** reports maintenance status, creates backups, checks Git repositories, and reminds the user when maintenance is due on the **Local machine** or a **Remote host**.

<!-- AI-generated documentation (not reviewed by a human) -->
## Language

<!-- AI-generated documentation (not reviewed by a human) -->
### Suite and machines

**Suite**:
The collection of **Local scripts**, **Remote scripts**, **Config templates**, **Installer**, and **Uninstaller** in this repository.
_Avoid_: project, toolkit, toolset

**Local machine**:
The computer where the **Local scripts**, **Installer**, and **Uninstaller** run.
_Avoid_: local host, workstation, client

**Remote host**:
A machine that runs **Remote scripts**, including each machine in the **Remote server list**. The **Remote script** names use "server" for this role.
_Avoid_: target, node, machine, server (except in the remote server list and script names)

**Local script**:
A script in `local/` that runs on the **Local machine**.
_Avoid_: local tool, client script

**Remote script**:
A script in `remote/` that runs on a **Remote host**.
_Avoid_: remote tool, server-side script

<!-- AI-generated documentation (not reviewed by a human) -->
### Installation and deployment

**Installer**:
The root script that installs the **Local scripts**, deploys the **Remote scripts**, and writes the **Installed config**.
_Avoid_: setup script, deploy script

**Uninstaller**:
The root script that removes the **Local scripts** from the **Local install directory** and leaves the **Installed config** in place.
_Avoid_: remover, cleanup script

**Local install directory**:
The fixed directory `/usr/local/bin` where the **Installer** places the **Local scripts**.
_Avoid_: bin directory, install path

**Remote install directory**:
The directory where the **Installer** places the **Remote scripts** on each **Remote host**.
_Avoid_: target directory, remote bin

**Remote server list**:
The set of **Remote hosts** that receive **Remote deployment**. An empty list disables remote deployment.
_Avoid_: host list, targets

**Remote deployment**:
The **Installer** phase that places the **Remote scripts** and **Remote host config** on each **Remote host**.
_Avoid_: push, sync, remote install

<!-- AI-generated documentation (not reviewed by a human) -->
### Configuration

**Config file**:
A Bash file that sets values for the **Suite**. The scripts load it as shell code, so it must be trusted.
_Avoid_: settings file, settings, configuration

**Config template**:
A **Config file** in the repository that is used for fresh installs or **Remote deployment**.
_Avoid_: sample config, default config

**Local config template**:
The `local/config` **Config template**. It is the source for the **Installed config**.
_Avoid_: local settings, default local config

**Remote config template**:
The `remote/config` **Config template**. It is the source for each **Remote host config**.
_Avoid_: remote settings, server config

**Installed config**:
The copy of the **Local config template** in the user config directory.
_Avoid_: user config, live config

**Remote host config**:
The copy of the **Remote config template** on a **Remote host**.
_Avoid_: remote config, server config

**Legacy config**:
The old `config.conf` filename for a local **Config file**. The **Installer** migrates it to the **Installed config**.
_Avoid_: old config, previous config

**Explicit config**:
A **Config file** selected by `USER_SCRIPTS_CONFIG` or by a script's `-c`/`--config-file` option. The command-line option takes precedence over the environment variable.
_Avoid_: custom config, override config

**Config lookup**:
The search for an **Installed config**, then a **Legacy config**, then a **Config template** in the repository when no **Explicit config** is given.
_Avoid_: config search, fallback chain

**Config precedence**:
The rule that an environment variable overrides a **Config file** value, which overrides a built-in default.
_Avoid_: override order, priority

<!-- AI-generated documentation (not reviewed by a human) -->
### Maintenance

**Maintenance target**:
The **Local machine** or a **Remote host** whose **Maintenance state** is tracked.
_Avoid_: target, endpoint, node

**Local maintenance**:
Maintenance for the **Local machine**.
_Avoid_: local check

**Remote maintenance**:
Maintenance for a **Remote host**.
_Avoid_: remote check, server maintenance

**Maintenance script**:
A script that performs a **Maintenance run** for a **Maintenance target**.
_Avoid_: checker, audit tool

**Maintenance run**:
One execution of a **Maintenance script**.
_Avoid_: maintenance job, check run

**Completed maintenance run**:
A **Maintenance run** that reaches its end and resets the target's **Maintenance state**. A completed run does not mean that all **Maintenance checks** passed.
_Avoid_: successful maintenance, clean run

**Maintenance report**:
The output of a **Maintenance run**. It lists warnings and **Cleanup candidates** but changes no packages, caches, or configuration files.
_Avoid_: audit, scan

**Maintenance check**:
One inspection in a **Maintenance report**, such as package updates, failed services, **Backup freshness**, or **Git check**.
_Avoid_: test, scan

**Cleanup candidate**:
A package, cache entry, file, or service that a **Maintenance check** reports for manual review. A **Maintenance run** does not remove it.
_Avoid_: junk, garbage, cleanup item

**Maintenance interval**:
The number of days after which a **Maintenance target** is due. The `DAYS_DUE` setting controls it.
_Avoid_: period, schedule, frequency

**Maintenance countdown**:
The remaining time in the **Maintenance interval** before a **Maintenance target** is due.
_Avoid_: timer, schedule

**Maintenance due**:
The state of a **Maintenance target** when its **Maintenance interval** has elapsed since its **Last-reminder timestamp**. A **Pending marker** also keeps the target due.
_Avoid_: overdue maintenance, pending

**Pending marker**:
A **Maintenance state** marker that shows maintenance was reported as due and has not been completed.
_Avoid_: pending flag, pending file

**Last-reminder timestamp**:
The recorded time from which the next **Maintenance interval** is measured. A missing record is initialized to the current time, and a **Completed maintenance run** sets it to the completion time.
_Avoid_: last-run time, last-maintenance time

**Maintenance state**:
The **Pending marker** and **Last-reminder timestamp** for one **Maintenance target**.
_Avoid_: reminder state, status files

**Maintenance reminder**:
A notification that reports the maintenance status of a **Maintenance target**.
_Avoid_: alert, alarm, notification

**State directory**:
The directory that holds a **Maintenance target**'s **Maintenance state**.
_Avoid_: state folder, state path

**Remote state directory**:
The **State directory** on a **Remote host**, relative to the host's home directory.
_Avoid_: remote state path

**Timeshift snapshot**:
A system snapshot managed by Timeshift. A **Maintenance check** compares the snapshot count and age with configured limits.
_Avoid_: backup, archive

<!-- AI-generated documentation (not reviewed by a human) -->
### Backup

**Backup script**:
A script that creates a **Backup archive** from the **Backup sources**.
_Avoid_: archiver, dump tool

**Backup run**:
One execution of a **Backup script**.
_Avoid_: backup job, dump

**Backup archive**:
A gzip-compressed tar archive of the **Backup sources** with the **Excludes** applied.
_Avoid_: dump, snapshot

**Backup source**:
A directory included in a **Backup archive**.
_Avoid_: input, target

**Exclude**:
A path omitted from a **Backup archive**.
_Avoid_: skip path, filter

**Archive header**:
The prefix of a **Backup archive** filename before its timestamp.
_Avoid_: prefix, archive name

**Backup directory**:
The directory that contains **Backup archives**.
_Avoid_: destination, target directory

**Backup freshness**:
The status of the newest **Backup archive** relative to the configured maximum age.
_Avoid_: backup age, backup status

**Overdue backup**:
A **Backup archive** at or beyond the configured maximum age.
_Avoid_: stale backup, old backup

**Backup verification**:
The check that a new **Backup archive** can be listed.
_Avoid_: archive test, integrity check

<!-- AI-generated documentation (not reviewed by a human) -->
### Git checks

**Git checker**:
The script that performs a **Git check**.
_Avoid_: repo scanner, git audit tool

**Git check**:
A report of working-tree changes and upstream status for Git repositories under the **Search directory**.
_Avoid_: repo scan, git audit

**Search directory**:
The root directory searched by the **Git checker**.
_Avoid_: scan root, repo root

**Ignore directory**:
A directory subtree skipped by the **Git checker**.
_Avoid_: excluded directory, skip list
