# TOOLS_RECOVERY4 Native Guest Acceptance

**Outcome: `TOOLS_RECOVERY4_READY_PENDING_AUTHORIZATION`**

Preflight and preparation-only validation are complete. No guest boot or Developer Studio interaction was attempted. This report records an experimental native compatibility qualification, not production release certification.

Captured 2026-12-05 17:08 PST (2026-12-06 01:08 UTC).

## Authorization and QAC status

The request requires current, run-specific user authorization and evidence that the shared QAC lane was released by its current owner or that an independent Tools lane was authorized. The supplied recovery brief records prior approval for non-release testing with the unresolved platform minimum, but it does not supply current run-specific authorization or lane-handoff evidence. An empty QAC status is not treated as release of the .NET Support priority. The version-policy marker required by the runner is `TOOLS_RECOVERY4_EXPERIMENTAL_NONRELEASE_APPROVED`; it records only the prior experimental, non-release disposition and does not authorize a guest run.

QAC was checked read-only through its CLI at the time above:

- Coordinator: Online, guideXOS QAC 2.0.0, PID 13956.
- QEMU processes: 0, foreign QEMU processes: 0.
- Managed sessions: 0, queued reservations: 0, blocked reservations: 0.
- `list`: 0 reservations; `queue`: 0 queued reservations.
- Current owner handoff / independent Tools lane authorization: not evidenced.
- Run-specific Tools guest authorization: not evidenced.

No reservation was requested or queued, and no QEMU process was launched.

## Repository preflight

| Checkout | Branch | Preflight HEAD | Preflight state |
| --- | --- | --- | --- |
| `D:\dev\DeveloperStudio_TOOLS` | `DEVELOPER_STUDIO_TOOLS` | `c756aad7dbbf7a0ce28566a53f694db64d8e7194` | Expected HEAD; only this report and the runner adaptation are changed. |
| `D:\dev\guideXOSServer_TOOLS_RECOVERY3_BUILD2` | `codex/tools-recovery3-server-runtime` | `fd34f6e4e2df569f7ca2db1e78c17b12cab129cc` | Expected recovered runtime HEAD; pre-existing untracked `out/TOOLS-RECOVERY3-guest-image/` and `out/TOOLS-RECOVERY3-validation/` were preserved. |
| `D:\dev\guideXOSServer` | `main` | `36b396fcc834a5dd976439c19a4c1f2e9d360776` | Expected active Server historical HEAD; not modified. |
| `D:\dev\QAC` | `main` | `1ea193258690f9e7b39390b101a117166ef8bbdd` | Expected QAC historical HEAD; pre-existing untracked `.vs/` was preserved. |

No reset, clean, stash, rebase, branch switch, push, or production Server change was made. The QAC CLI status build used ignored build output only; no QAC source was changed.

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

The hosted bridge tests in the recovered checkout cover compositor creation, distinct returned handles, focus and input routing, invalid handles, cleanup, and memory-span boundary checks. ABI layout assertions keep the 57 host-call slots append-only and `sizeof(gx_host_calls) == 464`. The recovery brief reports 56/56 Debug and 56/56 Release checks; the preflight found the test sources but no stored result log to independently verify those totals. No test suite was run for this report. These checks do not establish equivalence to the unavailable historical bridge.

The Server input path includes key-up events. Modifier behavior is still unverified in the guest, so the planned acceptance prefers menu navigation until input is observed. No guest runtime result for the GUI, compositor startup, loader, allocation, crash, or cleanup can be claimed from this static review.

## Runner preparation

The recovered [QAC guest acceptance runner](../scripts/run-tools13r1h-guest-acceptance.ps1) originally hard-coded a Recovery2 ESP and TOOLS13R1H authorization scope. It now accepts `-Task TOOLS_RECOVERY4`, validates the Recovery3 image identity and its canonical hash recipe, uses Recovery4 authorization scope and experimental marker, and records the selected task. The existing TOOLS13R1H defaults and hash procedure remain selected by default.

Preparation was validated by parsing the PowerShell script and invoking it without `-RunGuest` using the Recovery3 ESP, recovered Server root, QAC CLI, QEMU executable, and this report path. The runner validated the ESP and package and ended with:

`PREPARE_ONLY: no QAC reservation requested; no QEMU process launched.`

For a later authorized run, the runner invokes QEMU through `qac.exe run --project DeveloperStudio --mode acceptance`, verifies the QAC-owned child identity, captures serial and QMP output and screenshots, and provides paced, bounded keyboard and mouse input. Observation records require a screenshot after input; QMP acknowledgement alone is not accepted as GUI evidence. Shutdown uses QMP `quit`, then verifies the QEMU child exit and terminal QAC reservation state. Admission and guest-runtime bounds default to 1,800 and 1,200 seconds. The tested preparation command did not include `-RunGuest` or an authorization record.

## Guest boot and application acceptance

No guest attempt occurred. Bootloader startup, kernel initialization, FAT availability, desktop/compositor initialization, package discovery, ELF load, application entry, window creation, first frame, and input response are all **not observed**. There are no Recovery4 serial logs, QMP transcripts, screenshots, or guest diagnostics.

| Essential test | Result |
| --- | --- |
| A — Tools menu | Not run |
| B — Go to File, fixture open and source search | Not run |
| C — Go to Line and caret location | Not run |
| D — Task List TODO/FIXME navigation | Not run |
| E — Back/Forward navigation history | Not run |

Optional checks were not attempted. No guest runtime failure was observed because there was no boot. QAC shutdown, QEMU exit verification, reservation release, and owned-session cleanup are not applicable; no reservation or session was created by this qualification attempt.

## Remaining gate and next phase

Remain at `TOOLS_RECOVERY4_READY_PENDING_AUTHORIZATION` until both of these are recorded for this run:

1. Current explicit user authorization for the Tools Recovery4 guest run.
2. Evidence of .NET Support lane release by its current owner, or authorization of an independent Tools lane.

At that point, take one fresh QAC status/list/queue snapshot, confirm the lane and ownership contract, and perform at most one QAC-managed AMD64 boot. Do not start another run or a subsequent phase automatically. Do not change version metadata or bypass loader enforcement. The unresolved minimum-version semantics remain experimental and non-release.

Runner and report changes are committed locally in the Tools repository; no push was made. The commit ID is included in the final handoff.
