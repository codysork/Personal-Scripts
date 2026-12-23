# Automated Maintenance Brainstorm

**Status:** 
- Design decisions settled in a grilling session; no implementation yet.
 
**Problem:**
- Maintenance is easy to run but hard to act on. 
- The report is long, cleanup is manual, and "done" currently means the script finished, not that the system is clean.

**Scope:**
- This desktop (Local machine) and `sork.local` (Remote host). 
- Backup freshness is a maintenance check. 
- Backup creation stays a separate scheduled job.

## Decision log (Q1-Q15)

1. Primary pain: the long report and manual cleanup (not forgetting to run maintenance).
2. Adapt and harden the existing Suite scripts rather than rebuild.
3. Split deterministic from non-deterministic behavior
  - Scripts handle deterministic work (maintenance reports and logs).
  - An agent handles non-deterministic work (fixing system errors).
4. "Done" means warnings were reviewed or dismissed, not just that the report ran.
5. Findings get stable IDs of the form `<category>:<target>`.
  - Examples: `backup:overdue`, `service:failed:NetworkManager`, `pkg:missing:foo`. 
  - The user dismisses findings with `maintain ack <id>...`. 
  - Acknowledgments are stored in `STATE_DIR/acks.json` with a timestamp and pruned automatically when the finding disappears.
  - A fixed-then-rebroken problem warns again.
6. Scheduling uses systemd user timers: a weekly maintenance report plus reminder, and a separate weekly
   backup timer.
7. Visual prompt: a desktop notification via `notify-send` plus a terminal summary block whenever error-level findings
   exist.
8. Agent remediation boundary: the agent may execute fixes, but every system-changing command passes the
   user's approval prompt and is logged. Nothing runs unattended.
9. Remote hosts: 
  - Run the Suite over SSH on each host.
  - Save each host's report locally.
  - Aggregate into seperate summaries in one dated directory. 
  - Packed the summaries with the local maintenance summary. 
  - `sork.local` is the only remote host today.
10. Report history: timestamped reports under `~/.local/state/arch-maintenance/reports/`, keeping the last 10 runs per
    host so trends are visible.
11. Brainstorm documents live in `doc/brainstorm/` in the repository.

## Open questions and next steps

- Finding taxonomy and the exact report format.
- Where `maintain` lives: a new script or a subcommand of `arch-maintenance.sh`.
- Agent integration: which agent, how it receives the report, and how approvals are surfaced.
- systemd unit names and how `install.sh` installs the timers.
<!-- Human Question: What do you mean by "marker fix"? -->
- Tests for acknowledgment persistence and pruning, and for the marker fix.
