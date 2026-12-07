# TOOLS_RECOVERY4 Native Guest Acceptance

**Outcome: `TOOLS_RECOVERY4_ENVIRONMENT_BLOCKED`**

The hosted window bridge regressions passed in both configurations. The single authorized guarded-runner attempt timed out at QAC admission before a QEMU child or guest boot. This is an experimental native compatibility qualification, not production release certification.

Captured 2026-12-07 15:33 PST (2026-12-07 23:33 UTC).

## Authorization and QAC status

The user explicitly authorized one Tools Recovery4 run and priority over the .NET Support testing baton, conditional on not interrupting an active QAC session. The guard recorded this as `user-priority-authorization` in `out/TOOLS-RECOVERY4-guest-acceptance/TOOLS_RECOVERY4-authorization.json`. The policy marker `TOOLS_RECOVERY4_EXPERIMENTAL_NONRELEASE_APPROVED` records only the previously approved experimental, non-release version disposition; it does not certify production compatibility.

The fresh pre-run status/list/queue snapshot at `2026-12-07T23:28:49Z` showed QAC Online (2.0.0, PID 13956), zero QEMU processes, zero managed sessions, zero reservations, and an empty queue. No active session was interrupted. The snapshot is preserved at `D:\dev\guideXOSServer_TOOLS_RECOVERY3_BUILD2\out\TOOLS-RECOVERY4-guest-acceptance\qac-pre-run-status-list-queue.txt`.

The guarded `qac run` request then failed with exit code 2 and `Coordinator unavailable: Coordinator operation timed out.` It produced no reservation ID and no QEMU child. The runner stopped at `qac-ended-before-qemu-ready`; no retry was made. A separate post-run status/list/queue check at `2026-12-07T23:33:17Z` showed QAC Online, zero QEMU processes, zero managed sessions, zero reservations, and an empty queue. The post-run snapshot is preserved beside the pre-run snapshot. No existing session was interrupted and no owned reservation or QEMU resource remained.

## Repository preflight

| Checkout | Branch | Preflight HEAD | Preflight state |
| --- | --- | --- | --- |
| `D:\dev\DeveloperStudio_TOOLS` | `DEVELOPER_STUDIO_TOOLS` | `c756aad7dbbf7a0ce28566a53f694db64d8e7194` | Expected HEAD; only this report and the runner adaptation are changed. |
| `D:\dev\guideXOSServer_TOOLS_RECOVERY3_BUILD2` | `codex/tools-recovery3-server-runtime` | `fd34f6e4e2df569f7ca2db1e78c17b12cab129cc` | Expected recovered runtime HEAD; pre-existing untracked `out/TOOLS-RECOVERY3-guest-image/` and `out/TOOLS-RECOVERY3-validation/` were preserved. |
| `D:\dev\guideXOSServer` | `main` | `36b396fcc834a5dd976439c19a4c1f2e9d360776` | Expected active Server historical HEAD; not modified. |
| `D:\dev\QAC` | `main` | `1ea193258690f9e7b39390b101a117166ef8bbdd` | Expected QAC historical HEAD; pre-existing untracked `.vs/` was preserved. |

No reset, clean, stash, rebase, branch switch, push, or production Server change was made. The QAC CLI status build used ignored build output only; no QAC source was changed.

The post-run status check found that `D:\dev\guideXOSServer` had advanced from its preflight HEAD `36b396fcc834a5dd976439c19a4c1f2e9d360776` to `0ad340eb6e003c589d4de3efc93d2a9bb1f0de88` (matching `origin/main`). Its working tree also has modifications to `kernel/core/main.cpp` and `kernel/core/pit.cpp`, plus untracked `docs/PHYSICAL1.md`. These changes appeared after initial preflight and were preserved without inspection or modification by this qualification.

## ESP and application identity

Prepared ESP: `D:\dev\guideXOSServer_TOOLS_RECOVERY3_BUILD2\out\TOOLS-RECOVERY3-guest-image\ESP`.

The 12-file manifest was recalculated using its stated canonical rule: ordinal relative-path order and LF-terminated UTF-8-without-BOM records of `path<TAB>decimal-bytes<TAB>uppercase-file-SHA256`.

- Files: 12.
- Aggregate file bytes: 72,782,257.
- Canonical tree SHA256: `B8144426A586412E4294F9EEF400591EE26947FF4043525456A86B48AFE627A4` — matches provenance.
- Every file size and hash matches `provenance/package-manifest.json`.

Key identities:

| Artifact | Bytes | SHA256 |
| --- | ---: | --- |
| `kernel.elf` | 2,912,416 | `D412CA995E6D182623ADF6E116FA5589EC89E8B2200A4C5A1B9C1929B0F021A6` |
| `ramdisk.img` | 67,108,864 | `7E93E34732526DBFFEE097912F776467B0DD03C989CBDA06F4AA24B0945A969B` |
| `EFI/BOOT/BOOTX64.EFI` | 46,592 | `1A3B289229101D141D293339F99AA55C42597C001A228FB7555FBFB4104818AB` |
| `Apps/DeveloperStudio/app.json` | 2,217 | `47A9C855AE32A372CC7674350A9E7255BB58927FF943798CC929F6EDFCBCF1BE` |
| Accepted AMD64 ELF | 1,262,228 | `9CBC32163417A553B38A1F01EF69CDBAF49B99C58B9D63D0F06E2E9A31C1AC16` |
| ARM64 ELF | 1,448,964 | `9CEB966F4AD74EE70E138F7A2BA1797FCE9B50A007F3E57E74BD3C5EAD365AB7` |

The package audit passed: the manifest and the AMD64 and ARM64 ELF files are the complete three-file Developer Studio package; both images are little-endian ELF64 `ET_EXEC` files with no section metadata. No separate app resource files are packaged. Manifest values remain application `0.1.0`, minimum guideXOS `0.5.0`, and ABI `guidexos-c-abi-v1`; none were changed.

The four-file fixture exists at ESP root `TOOLS13R1C/workspace` (`README.md`, `main.cpp`, `helpers.cpp`, `helpers.h`). The recovered runtime exposes native `stat`, `read`, and directory listing through VFS and mounts persistent storage at `/`; the runner presents the QEMU FAT ESP as the persistent disk. Therefore `/TOOLS13R1C/workspace` is supported by the selected VFS path model. Actual FAT discovery and guest access remain unverified until boot.

The package validator reported `package_content_audit=PASS`. The accepted AMD64 size and hash match the request. The ELF was not modified.

## Recovered runtime review

Source review in the recovered Server checkout found the native window bridge connected through the loader's `request_window` and `request_window_ex` host calls. The bridge allocates a real `KernelApp` window, verifies the returned ID against the compositor-owned window, retains each live window under its runtime identity, paints and presents frames, and routes paint, focus/blur, keyboard down/up, mouse, and close events. Invalid or foreign handles are rejected by runtime-and-window lookup; cleanup closes that runtime's windows and removes its events. Host-call pointer checks constrain callback spans to the loaded ELF image or stack, with full-frame source-span validation on presentation.

The recovered host-test script was rerun before requesting the guest slot. It passed **56/56 checks in Debug** and **56/56 in Release**, both with exit code 0. Full output is preserved at [window-bridge-Debug.log](D:/dev/guideXOSServer_TOOLS_RECOVERY3_BUILD2/out/TOOLS-RECOVERY4-hosted-regressions/window-bridge-Debug.log) (SHA256 `B6DE39C598B2A3A5E9E13D92D591D61BE331D04FD9B63B90DF014CDCF5535743`) and [window-bridge-Release.log](D:/dev/guideXOSServer_TOOLS_RECOVERY3_BUILD2/out/TOOLS-RECOVERY4-hosted-regressions/window-bridge-Release.log) (SHA256 `822407E8907F2FA62FBDEE229D58FFDA72EBA65AB187B07B2CF70627AC961236`); the corresponding binaries are in the new `out/validation/` directory. The test source covers compositor creation, distinct returned handles, focus and input routing, invalid handles, cleanup, and memory-span boundary checks. ABI layout assertions keep the 57 host-call slots append-only and `sizeof(gx_host_calls) == 464`. These checks do not establish equivalence to the unavailable historical bridge.

The Server input path includes key-up events. Modifier behavior is still unverified in the guest, so the planned acceptance prefers menu navigation until input is observed. No guest runtime result for the GUI, compositor startup, loader, allocation, crash, or cleanup can be claimed from this static review.

## Runner preparation

The recovered [QAC guest acceptance runner](../scripts/run-tools13r1h-guest-acceptance.ps1) originally hard-coded a Recovery2 ESP and TOOLS13R1H authorization scope. It now accepts `-Task TOOLS_RECOVERY4`, validates the Recovery3 image identity and its canonical hash recipe, uses Recovery4 authorization scope and experimental marker, accepts the explicit user-priority authorization basis, and records the selected task. The existing TOOLS13R1H defaults and hash procedure remain selected by default.

Preparation was validated by parsing the PowerShell script and invoking it without `-RunGuest` using the Recovery3 ESP, recovered Server root, QAC CLI, QEMU executable, and this report path. The runner validated the ESP and package and ended with:

`PREPARE_ONLY: no QAC reservation requested; no QEMU process launched.`

The guarded run used the verified ESP and the recorded authorization. It revalidated the source and private ESP hashes and package, then started QAC CLI PID 22812. The QAC operation timed out before it returned a reservation or launched QEMU. Runner ID: `20b321182d634c3baed041d7f72b2ce4`; QMP port 62037 was only a candidate and was never owned by QEMU. The run manifest records `qacExitCode=2`, empty reservation ID, `qemuPid=0`, and `qualificationOutcome=NO_GUEST_RUN`. The runner's own final QAC CLI snapshots timed out too; the later external post-run snapshot succeeded and confirmed zero sessions and QEMU processes. The CLI process exited, no QAC reservation was created, and no QEMU process remained.

The runner's managed path uses `qac.exe run --project DeveloperStudio --mode acceptance`, verifies QAC child identity, captures serial/QMP/screenshots, and provides paced, bounded keyboard and mouse input. Observation records require a screenshot after input; QMP acknowledgement alone is not accepted as GUI evidence. Shutdown uses QMP `quit`, then verifies the QEMU child exit and terminal QAC reservation state. Admission and guest-runtime bounds remain 1,800 and 1,200 seconds.

## Guest boot and application acceptance

No guest boot occurred. Bootloader startup, kernel initialization, FAT availability, desktop/compositor initialization, package discovery, ELF load, application entry, window creation, first frame, and input response are all **not observed**. There are no guest serial logs, QMP transcript, screenshots, or guest diagnostics. The run directory retains the private ESP, manifest, authorization hash, host trace, and QAC timeout logs.

| Essential test | Result |
| --- | --- |
| A — Tools menu | Not run |
| B — Go to File, fixture open and source search | Not run |
| C — Go to Line and caret location | Not run |
| D — Task List TODO/FIXME navigation | Not run |
| E — Back/Forward navigation history | Not run |

Optional checks were not attempted. No guest runtime failure was observed because there was no boot. No shutdown or reservation release was necessary because QAC never returned a reservation or launched QEMU; the post-run QAC census confirmed no owned or unrelated session remained active.

The fixture's four source files contain no TODO or FIXME markers. Even if the guest had started, Test D could not navigate to a task result using this unchanged fixture. The verified ESP was not modified to add markers.

## Remaining gate and next phase

The single authorized runner attempt was consumed by the QAC operation timeout before guest startup. Do not retry automatically. Further guest execution requires a new explicit instruction and a responsive QAC admission path. Test D also needs a fixture with TODO/FIXME results or must remain unverified; this qualification did not alter the verified fixture. Do not start a subsequent phase automatically. Do not change version metadata or bypass loader enforcement. The unresolved minimum-version semantics remain experimental and non-release.

Runner, report, and this run-outcome update are committed locally in the Tools repository; no push was made. Commit IDs are included in the final handoff. The Server's pre-existing untracked Recovery3 evidence remains intact; Recovery4 logs and run artifacts are new untracked evidence under `out/TOOLS-RECOVERY4-hosted-regressions/` and `out/TOOLS-RECOVERY4-guest-acceptance/`.
