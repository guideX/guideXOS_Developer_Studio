# TOOLS_RECOVERY4R1 — QAC Admission and Guest Fixture

**Outcome: `TOOLS_RECOVERY4R1_QAC_DEFECT_IDENTIFIED` (C).** Recovery4's timeout did not mean QAC was offline. Its retained coordinator log proves an acceptance reservation was created and granted after the CLI had timed out, but the response never reached the client. The runner treated the missing client-side ID as proof of cleanup; that was unsafe and is corrected here. The corrected fixture and private ESP candidate are ready. No reservation was requested in this phase and no QEMU or guest was launched.

Captured 2026-12-13 (Pacific). This is an offline recovery report, not guest acceptance.

`TOOLS_RECOVERY4R1_EXPERIMENTAL_NONRELEASE_APPROVED` records the experimental, nonrelease disposition only. It does not authorize a guest run.

## Repositories and preservation

| Checkout | Branch / HEAD | Work performed |
| --- | --- | --- |
| D:\dev\DeveloperStudio_TOOLS | DEVELOPER_STUDIO_TOOLS / 38e369921c19e7d9a6bde219ae8de831a71a5bf1 at preflight | Tools-owned changes only. |
| D:\dev\guideXOSServer_TOOLS_RECOVERY3_BUILD2 | codex/tools-recovery3-server-runtime / fd34f6e4e2df569f7ca2db1e78c17b12cab129cc | Read-only. Existing out artifacts, historical trace and accepted ESP preserved. |
| D:\dev\QAC | main / 1ea193258690f9e7b39390b101a117166ef8bbdd | Read-only source, logs and CLI. Existing .vs preserved. |
| D:\dev\guideXOSServer | main / f7e298ef2d0e66f3e83ff88de980f18adea5f9b9 when inspected | No write operations. |

The active Server HEAD differed from the value in the Recovery4 handoff. No reset, checkout, stash, clean, process termination, QAC restart, lock removal, database change, push or Server/QAC source edit was performed.

## Preserved Recovery4 failure

Evidence root: D:\dev\guideXOSServer_TOOLS_RECOVERY3_BUILD2\out\TOOLS-RECOVERY4-guest-acceptance. Its manifest, host trace, stderr, pre/post snapshots, private ESP and original report were read without modification.

| UTC | Evidence |
| --- | --- |
| 2026-12-07T23:28:49.0192519Z | Pre-run status/list/queue succeeded. QAC 2.0.0 PID 13956 was online; zero QEMU, sessions, reservations and queue entries. |
| 2026-12-07T23:30:59.4223877Z | Runner started QAC CLI PID 22812 (run 20b321182d634c3baed041d7f72b2ce4). |
| 2026-12-07T23:31:03.7436313Z | Runner failed at qac-ended-before-qemu-ready. CLI exit 2; stderr: Coordinator unavailable: Coordinator operation timed out. |
| 2026-12-07T23:31:22.3720408Z | Coordinator later logged reservation 03289b64638d4301817c0380cc77761e: DeveloperStudio / acceptance / owner PID 22812 / Granted. This was about 18.6 seconds after the runner had failed. |
| 2026-12-07T23:31:23Z | The same coordinator log recorded nine ClientTimeout warnings and one ClientRequestFailed (IOException) in the affected IPC window. The runner's final status/list/queue captures all timed out. |
| 2026-12-07T23:33:17.2039817Z | External post-run census succeeded: QAC online, zero QEMU, sessions, reservations and queue entries. |

The reservation entry is in %LOCALAPPDATA%\guideXOS\QAC\logs\coordinator-20261204-053121-064-13956.jsonl. The manifest has an empty qacReservationId, qacExitCode=2, qemuPid=0, cleanupVerified=true, qualificationOutcome=NO_GUEST_RUN. The host trace has no QEMU launch and the coordinator log has no ChildRegistered event for this ID. QAC did create the reservation, but did not return its ID to the CLI. No QEMU child or guest boot occurred.

This corrects the historical [Recovery4 report](TOOLS_RECOVERY4_NATIVE_GUEST_ACCEPTANCE.md), which says no reservation ID was created. That report and its failure trace remain unchanged. The post-run snapshot proves the reservation was gone by 23:33:17Z; the log does not show which reconciliation transition removed it.

### Original invocation and bounds

QAC apphost: D:\dev\QAC\src\GuideXOS.QAC.Cli\bin\Debug\net10.0-windows\GuideXOS.QAC.Cli.exe; working directory: D:\dev\guideXOSServer_TOOLS_RECOVERY3_BUILD2.

The exact argument vector reconstructed from the runner, run manifest and host trace:

```text
run --project DeveloperStudio --mode acceptance --
"C:\Program Files\qemu\qemu-system-x86_64.exe"
-machine pc,usb=off
-drive if=pflash,format=raw,readonly=on,file=D:\dev\guideXOSServer_TOOLS_RECOVERY3_BUILD2\OVMF.fd
-drive file=fat:rw:D:\dev\guideXOSServer_TOOLS_RECOVERY3_BUILD2\out\TOOLS-RECOVERY4-guest-acceptance\20b321182d634c3baed041d7f72b2ce4\ESP,format=raw,if=ide,index=0
-m 4096M -vga std
-serial file:<run-directory>\serial.log
-debugcon file:<run-directory>\debugcon.log
-display none -no-reboot -no-shutdown
-qmp tcp:127.0.0.1:62037,server=on,wait=off
```

Port 62037 was only a candidate; QEMU PID was 0 and no process bound it. The original ESP was validated and copied privately with its original hash.

Runner admission bound was 1800 seconds; guest-runtime bound was 1200 seconds. QAC's named-pipe operation bound is separate: Protocol.OperationTimeout is four seconds. The CLI uses local pipe \\.\pipe\guidexos-qac-v1; there is no TCP coordinator endpoint. Current %LOCALAPPDATA%\guideXOS\QAC\coordinator.json was absent on 2026-12-13, so documented defaults apply now, including waitTimeoutSeconds=1800. The historical Dec 7 config file was not captured.

## QAC diagnosis

**Classification: QAC implementation defect identified; latency trigger not isolated.**

- The coordinator process and endpoint were online in pre-run and post-run snapshots. The CLI reported operation timeout, and the server log proves it accepted and granted the request.
- QAC CLI run performs one request, waits for the reservation response, then calls prepareLaunch and starts QEMU. The Granted log came after the runner failure, so this caller could not reach launch.
- Inspected QAC source handles request by synchronously calling QemuCensus.Read(), then mutating state via _reservations.Request(...), then writing the response. The census does not accept the request cancellation token. The pipe handler has a four-second timeout but does not recheck cancellation before that state mutation. This explains the late grant and failed response behavior.
- Evidence cannot isolate what made the synchronous handler slow; process enumeration, process identity inspection or coordinator scheduling delay remain possibilities. The proven defect is that a timed-out request can still mutate reservation state, leaving a grant invisible to its caller.
- Authentication/ownership did not reject the request: the coordinator logged client PID 22812 and state Granted. The pre-run queue was empty. The runner used the correct CLI, work directory, documented command, and direct-child argument builder. It made no retry.
- This is not explained by QAC being offline, invalid invocation, a pre-existing queue item, pre-run foreign QEMU, missing artifact, stale lock, corrupt metadata, missing dependency or auth failure.

No QAC restart or repair was attempted. The QAC owner needs to bound or cancel the census path, check cancellation before scheduler mutation, add a regression proving a timed-out request cannot create an unreturned reservation, and identify the Dec 7 latency trigger. The later census showed no active reservation requiring manual cleanup.

### Current read-only QAC observations

On 2026-12-13 at 15:09:47Z, the built CLI was invoked once each with status, list and queue; each exited 0. Coordinator QAC 2.0.0 PID 24008 started 2026-12-12T15:47:09Z. Status showed zero managed sessions, queued and blocked work, and one foreign QEMU at that instant. List showed zero reservations and managed sessions; queue was empty. The QEMU count was not stable across the sequential snapshots, so this is a blocker signal, not proof of a persistent process.

Windows process census showed the QAC GUI and coordinator. QAC uses the local named pipe and had no QAC-owned TCP listener. The data directory had reservations.json and logs; coordinator.json was absent. Current read-only responsiveness does not prove acceptance admission is healthy. No reservation request was made.

## Runner audit and corrections

Runner: [run-tools13r1h-guest-acceptance.ps1](../scripts/run-tools13r1h-guest-acceptance.ps1).

The Recovery4 path selected the documented QAC apphost/protocol, Recovery3 OVMF and ESP, correct DeveloperStudio acceptance mode, and package validator. Admission/runtime bounds were 1800/1200 seconds; admission is attempted once, and uncertain QAC/QEMU resources are not killed.

A demonstrated runner defect matched Recovery4: when QAC exited without emitting an ID, it marked cleanup verified without requiring final status/list/queue to succeed. The run manifest also shows runner success despite qacExitCode=2. A late grant could therefore be missed.

The runner now adds Task TOOLS_RECOVERY4R1 and its corrected tree identity; validates exact comment lines, UTF-8 encoding, no BOM and LF for all four fixture files; rejects guest launch with the historical Recovery4 authorization; and requires current same-day owner and lane approvals for R1. Cleanup without an ID requires successful final status/list/queue, no reservation owned by that CLI PID, and no owned QEMU PID. If the CLI exits 2 without an ID, cleanup remains unverified even when the immediate list is empty because a late grant can follow that snapshot. Failed census leaves cleanup unverified and does not kill processes. Nonzero QAC exit codes are propagated after verified cleanup. Timeouts were not increased.

## Corrected fixture

Tools source: tests/fixtures/tools13r1c/workspace; candidate path: ESP\TOOLS13R1C\workspace.

| File | Bytes | Purpose |
| --- | ---: | --- |
| main.cpp | 226 | Go to File/Line, call target, TODO. |
| helpers.cpp | 173 | Existing definition and second-file FIXME. |
| helpers.h | 43 | Existing symbol declaration target. |
| README.md | 989 | Target map, line numbers, encoding and line-ending notes. |

Saved comment targets:
- main.cpp:4 — // TODO: Verify Task List navigation to this source line.
- helpers.cpp:4 — // FIXME: Verify Task List navigation across project files.

Comments are saved C++ line comments, not unsaved editor contents. Go to File target: main.cpp. Go to Line and history call target: main.cpp:6. Symbol targets: helpers.h:3 declaration and helpers.cpp:3 definition. Back/Forward: main.cpp:6 ↔ helpers.cpp:3. All four files are UTF-8 without BOM and LF terminated; scoped .gitattributes keeps that line ending on Windows checkouts, and the runner rejects CR bytes before use. The existing scanner unit test covers LF and CRLF input, so source line numbering stays consistent if another project uses either form. No production source changed.

## ESP and accepted ELF identities

Historical Recovery4 ESP was not modified. New private candidate: D:\dev\DeveloperStudio_TOOLS\out\TOOLS_RECOVERY4R1\ESP.

| ESP | Files | Aggregate file bytes | Canonical SHA256 |
| --- | ---: | ---: | --- |
| Historical Recovery4 ESP at D:\dev\guideXOSServer_TOOLS_RECOVERY3_BUILD2\out\TOOLS-RECOVERY3-guest-image\ESP | 12 | 72,782,257 | B8144426A586412E4294F9EEF400591EE26947FF4043525456A86B48AFE627A4 |
| Corrected candidate | 12 | 72,783,013 | 413D392C81EC0DEF668605DC65D5B19E29F4216EEF4FB5D8D9528D7F84B5F169 |

Canonical hash uses ordinal relative-path order and LF-terminated UTF-8-without-BOM records: path<TAB>decimal-bytes<TAB>uppercase-file-SHA256. The new tree hash differs from the original.

Unchanged payloads verified against the historical ESP:

| Artifact | Bytes | SHA256 |
| --- | ---: | --- |
| kernel.elf | 2,912,416 | D412CA995E6D182623ADF6E116FA5589EC89E8B2200A4C5A1B9C1929B0F021A6 |
| AMD64 developerstudio.elf | 1,262,228 | 9CBC32163417A553B38A1F01EF69CDBAF49B99C58B9D63D0F06E2E9A31C1AC16 |
| ARM64 developerstudio.elf | 1,448,964 | 9CEB966F4AD74EE70E138F7A2BA1797FCE9B50A007F3E57E74BD3C5EAD365AB7 |

Manifest and package file set are unchanged. No ELF was rebuilt or replaced.

## Offline A–E guest plan

No guest test ran. These steps are planned for one separately authorized AMD64 boot. Save runner screenshots after UI transitions plus serial boot/runtime logs, and stop on the first bounded failure.

| Test | Expected result and observation | Bounded failure |
| --- | --- | --- |
| A — Tools menu | Open Tools menu. Screenshot shows menu; serial records boot/app startup. | App/window not visible within 120 seconds of QEMU launch or a modal/crash blocks input. Save final screenshot and serial. |
| B — Go to File | Use Tools menu → Go to File, open main.cpp, see double_value call at line 6. Screenshot shows source and call. | Dialog/file not open within 30 seconds; capture dialog/error and serial. |
| C — Go to Line | Use menu command to navigate to main.cpp line 6. Screenshot shows active line and caret. | File/line not active within 30 seconds; capture editor and serial. |
| D — Task List | Use Tools menu → Task List, scan saved sources. Expect TODO main.cpp:4 and FIXME helpers.cpp:4, two tasks total; open both. Capture task rows and screenshot after each navigation; retain available scan/navigation app-state markers and serial. | Scan exceeds 45 seconds, counts are not 1 TODO + 1 FIXME, path/line differs, navigation is wrong or results truncate. |
| E — Back/Forward | From main.cpp:6 navigate to helpers.cpp:3; Back returns to main.cpp:6; Forward returns to helpers.cpp:3. Capture both destinations. | Either history action fails to restore target within 30 seconds; capture final editor and serial. |

Total guest bound is 1200 seconds; QAC wait bound is 1800 seconds. No automatic admission or guest retries.

Native ELF key-up/modifier behavior remains unverified. Use visible menus and ordinary typed characters; do not rely on Ctrl shortcuts or modifier chords. Use mouse menu navigation for Back/Forward too.

The existing hosted Task List smoke is tests/smoke-developer-studio-task-list.ps1 and uses its own generated 22-file fixture. It requires guideXOSServer.experimental.exe at ServerRoot, which is absent from the recovered Server checkout; the hosted smoke therefore could not run without building a Server-owned binary. The exact corrected fixture is checked by prepare-only for comments, paths, line numbers, encoding and line endings. No GUI scanner result is claimed.

## Authorization and next-run procedure

The Dec 7 one-time authorization is consumed. The R1 runner rejects the historical Recovery4 launch scope. A later run requires both current-date approvals:

```json
{
  "scope": "TOOLS_RECOVERY4R1",
  "status": "approved",
  "authorizedOperation": "one AMD64 guest acceptance run",
  "projectOwnerAuthorization": {
    "authorizedBy": "project owner",
    "date": "YYYY-MM-DD",
    "evidence": "current approval reference"
  },
  "qacLaneAuthorization": {
    "authorizedBy": "QAC lane owner",
    "date": "YYYY-MM-DD",
    "architecture": "AMD64",
    "mode": "acceptance",
    "evidence": "current lane approval reference"
  }
}
```

Before boot, QAC owner must fix the late-grant defect or provide verified safe recovery. Fresh status/list/queue must respond; list must show no reservations, and acceptance census must show no foreign QEMU or incomplete census. Recheck candidate identity and run prepare-only first. This phase's status probe saw one foreign QEMU, so the lane is not certified ready.

Recommended one-run command, after those gates and approvals, from interactive PowerShell at the Tools root:

```powershell
pwsh -NoProfile -File .\scripts\run-tools13r1h-guest-acceptance.ps1 `
  -Task TOOLS_RECOVERY4R1 `
  -EspPath .\out\TOOLS_RECOVERY4R1\ESP `
  -SourceRoot D:\dev\DeveloperStudio_TOOLS `
  -ServerRoot D:\dev\guideXOSServer_TOOLS_RECOVERY3_BUILD2 `
  -QacCliPath D:\dev\QAC\src\GuideXOS.QAC.Cli\bin\Debug\net10.0-windows\GuideXOS.QAC.Cli.exe `
  -QemuPath 'C:\Program Files\qemu\qemu-system-x86_64.exe' `
  -CompatibilityDispositionReport .\docs\TOOLS_RECOVERY4R1_QAC_AND_FIXTURE.md `
  -QacAuthorizationPath .\out\TOOLS_RECOVERY4R1\authorization.json `
  -EvidenceRoot .\out\TOOLS_RECOVERY4R1\guest-acceptance `
  -AdmissionTimeoutSeconds 1800 `
  -GuestRuntimeSeconds 1200 `
  -RunGuest
```

Do not automatically invoke again after admission timeout. If cleanup is unverified, QAC owner must inspect coordinator census and journal before another attempt.

## Validation and commit

Validation completed:

- PowerShell parser: PASS.
- R1 prepare-only: PASS with 12 files, 72,783,013 bytes and canonical SHA256 413D392C81EC0DEF668605DC65D5B19E29F4216EEF4FB5D8D9528D7F84B5F169.
- Developer Studio package validator: PASS for AMD64 and ARM64 ELF64, little-endian ET_EXEC images; package content audit PASS.
- Runner checked both exact saved comments, their line 4 locations, UTF-8 decoding, no BOM and LF endings.
- Existing hosted Task List smoke: NOT RUN; its required host Server executable is absent. This is an offline fixture/runner validation, not hosted scanner or guest acceptance.
- No QAC reservation command or QEMU launch was issued.

Tools changes and report committed locally in 054d729cfb12e36360aaab5e9d409d48a90b50f8. This documentation closeout is a follow-up local commit; neither commit was pushed.
