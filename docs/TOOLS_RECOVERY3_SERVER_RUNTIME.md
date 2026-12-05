# TOOLS_RECOVERY3 — Server Runtime Recovery

Date: 2026-12-05 (client local date)  
Outcome: **B — TOOLS_RECOVERY3_PARTIAL**

## Result

The Developer Studio Native ELF window bridge is equivalently reconstructed in an isolated checkout based on the historical Developer Studio-compatible Server baseline. The reconstruction adds a real compositor-backed bridge and hosted regression coverage without changing the active Server mainline or Developer Studio application sources. The accepted AMD64 application artifact was staged unchanged.

Hosted bridge checks pass in Debug and Release, the existing Native ELF and ABI regressions pass, the Mbed TLS profile verifies, and a clean isolated AMD64 kernel build passes. A fresh private directory-backed ESP was assembled and audited. Full compatibility of the accepted ELF remains **partially verified** because it was not loaded and run in the reconstructed Server, and no guest execution was authorized. Outcome B reflects that gap and the unavailable historical test source.

QEMU was not launched. No QAC reservation was made. No push occurred.

## Repository inventory and safety

| Repository | Branch / HEAD | Remote | State |
|---|---|---|---|
| `D:/dev/DeveloperStudio_TOOLS` | `DEVELOPER_STUDIO_TOOLS` / `2a9d6295c4f27677da21bab6e8a3eea09eb6f4cf` | `origin` → `git@github.com:guideX/guideXOS_Developer_Studio.git` | Clean before this report; only this report is committed here |
| `D:/dev/guideXOSServer` | `main` / `36b396fcc834a5dd976439c19a4c1f2e9d360776` | `origin` → `git@github.com:guideX/guideXOS-Server.git` | Clean and untouched |
| `D:/dev/guideXOSServerV0.5_DEVELOPER_STUDIO` | — | — | User-supplied path does not exist |
| `D:/dev/guideXOSServer_DEVELOPER_STUDIO` | `v0.5_DEVELOPER_STUDIO` / `801b4763aa09ddd6cab06bf726610063ca0389de` | `origin` → `git@github.com:guideX/guideXOS-Server.git` | Historical checkout found at this alternate path; clean and untouched |
| `D:/dev/guideXOSServer_TOOLS_RECOVERY3` | `codex/tools-recovery3-server-runtime` / `fd34f6e4e2df569f7ca2db1e78c17b12cab129cc` | Local `origin` → `D:/dev/guideXOSServer_DEVELOPER_STUDIO` | Isolated integration; source commits listed below |
| `D:/dev/guideXOSServer_TOOLS_RECOVERY3_BUILD` | `codex/tools-recovery3-server-runtime` / `904c9acb56b54ef9036cc8de8740ac050c57d640` | Local `origin` → recovery checkout | Preserved first build clone and its failed pre-fix build evidence |
| `D:/dev/guideXOSServer_TOOLS_RECOVERY3_BUILD2` | `codex/tools-recovery3-server-runtime` / `fd34f6e4e2df569f7ca2db1e78c17b12cab129cc` | Local `origin` → recovery checkout | Successful clean build and private ESP output under `out/` |
| `D:/dev/QAC` | `main` / `1ea193258690f9e7b39390b101a117166ef8bbdd` | `origin` → `git@github.com:guideX/guideXOS_QAC.git` | Existing untracked `.vs/` preserved; read-only checks only |

The active Server repository registered the following pre-existing worktrees. None was switched, reset, cleaned, pruned, or modified during this recovery. The entries marked `prunable` had stale worktree metadata at discovery.

| Worktree path | HEAD | Branch / state |
|---|---|---|
| `D:/dev/guideXOSServer` | `36b396fcc834a5dd976439c19a4c1f2e9d360776` | `main` |
| `D:/dev/guideXOSServer_TOOLS_RECOVERY2` | `36b396fcc834a5dd976439c19a4c1f2e9d360776` | detached |
| `E:/CodexArtifacts/TASKBAR-INTEGRATION5/kernel-build-source` | `99959f17a709266a32c427d1e02e09e8a94da7ac` | detached |
| `E:/dev/guideXOSServer_SQL_RECOVERY_R3BM` | `9a4f61c827d09647bbbc75be1054fd065a6bb937` | `recovery/server-sql-r3bm-20261127` |
| `E:/dev/guideXOSServer_TASKBAR_INTEGRATION3` | `ff4794839e76f3145540b335a9717770c7a795de` | `integration/taskbar-integration3`; prunable |
| `E:/dev/guideXOSServer_TASKBAR_INTEGRATION4` | `348e04c70705d9ccc25dcb4e5e09e22ca4c701af` | `integration/taskbar-integration4`; prunable |
| `E:/dev/guideXOSServer_TASKBAR_INTEGRATION5` | `88d11981b9feca6c65bb7b0536e74d4cc4aedbab` | `integration/taskbar-integration5`; prunable |
| `E:/dev/guideXOSServer_TASKBAR_INTEGRATION5_CURRENT_MAIN` | `72d55e092a07db09acbed05897392bf0fbe7a1d1` | `integration/taskbar-integration5-current-main`; prunable |
| `E:/dev/guideXOSServer_TASKBAR_INTEGRATION5_CURRENT_REMOTE_MAIN_20261129` | `25d16fddc886af39108fb67bd2fcfe4a18b400a4` | `integration/taskbar-integration5-current-remote-main`; prunable |
| `E:/dev/guideXOSServer_TASKBAR_INTEGRATION5_DIAGNOSTIC_CLEAN` | `72d55e092a07db09acbed05897392bf0fbe7a1d1` | detached; prunable |
| `E:/dev/guideXOSServer_TASKBAR_INTEGRATION5_DIAGNOSTIC_CURRENT_REMOTE_MAIN` | `d77c21ad4f38b7793805d50855a7255eba68e95f` | detached; prunable |
| `E:/dev/guideXOSServer_TASKBAR_INTEGRATION5_DIAGNOSTIC_FINAL` | `09b5bc65d25b43cd6e87e2156217d1e476e3f7b5` | detached; prunable |
| `E:/dev/guideXOSServer_TASKBAR_INTEGRATION5_REMOTE_MAINLINE` | `09b5bc65d25b43cd6e87e2156217d1e476e3f7b5` | `integration/taskbar-integration5-remote-mainline`; prunable |
| `E:/gXOS_TASKBAR_I5_DIAG` | `4f005111668329e2ac0ef1037256bdeaa3899edb` | detached |
| `E:/gXOS_TASKBAR_I5_FINAL` | `d77c21ad4f38b7793805d50855a7255eba68e95f` | detached |
| `E:/gXOS_TASKBAR_I5_PREVIEW` | `4f005111668329e2ac0ef1037256bdeaa3899edb` | detached |
| `E:/gXOS_TASKBAR_I5_PROD` | `4f005111668329e2ac0ef1037256bdeaa3899edb` | detached |

## Historical recovery evidence

| Evidence class | Finding |
|---|---|
| Exact Git commits | Neither `37c15be49342ed833972ac819e88c88af144548d` nor `e712106509473247eba959a494b65595769372a6` was present in the searched local repository objects, refs, reflogs, registered worktrees, or retained local artifacts. |
| Original source files | The historical bridge implementation and `tests/native_elf_window_bridge_host_test.cpp` were not recovered from available local checkouts or artifacts. |
| Reconstructable evidence | Historical baseline `801b4763aa09ddd6cab06bf726610063ca0389de`, Native ELF loader interfaces, 57-slot ABI inventory, and prior qualification notes were available. |
| Documentation-only evidence | Historical notes report a 42-check Debug/Release suite and identify `docs/TOOLS13R1D_NATIVE_WINDOW_BRIDGE.md`; the cited report and original test source were not available for independent replay. |
| Implementation status | Exact implementation unavailable; focused equivalent behavior reconstructed and recorded below. The new 56-check test is not claimed equivalent to the historical 42-check test. |

The historical-compatible baseline is the clean v0.5 Developer Studio checkout at `801b4763aa09ddd6cab06bf726610063ca0389de`. The known v0.3 `main` checkout at `36b396fcc834a5dd976439c19a4c1f2e9d360776` was not used as the integration base because its runtime architecture does not supply the accepted Developer Studio workspace, Build, Run, and Debug service surface. No obsolete Server tree was imported into active mainline.

## Reconstructed implementation

Local Server commits:

- `904c9acb56b54ef9036cc8de8740ac050c57d640` — `Restore Native ELF window bridge`.
- `fd34f6e4e2df569f7ca2db1e78c17b12cab129cc` — `Use kernel heap for bridge surfaces`.

Implementation is in `kernel/core/native_elf/native_elf_window_bridge.{h,cpp}` and wired through `kernel/core/native_elf/native_elf_loader.cpp`, `kernel/core/kernel_compositor.cpp`, and `kernel/core/kernel_app.cpp`.

The bridge creates/acquires a real `KernelWindow`, returns its actual compositor ID for both `request_window` and `request_window_ex`, and keeps drawing and frame presentation tied to that window's surface. It routes keyboard/mouse events through the focused application, synchronizes focus ownership, rejects stale/invalid handles, and tears bridge resources down on close or application exit. Failed allocation returns failure; the kernel heap operators are used instead of unavailable C `malloc/free`. App-memory range checks cover the full requested buffer span. The host table remains 464 bytes with 57 slots; no slot or layout changed.

Behavioral differences from the unavailable historical implementation: this version is independently reconstructed from the v0.5 production interfaces; its regression is new; and the hosted harness links the production bridge and compositor code with hosted framebuffer/font and allocator fixtures. It does not boot a kernel or execute the accepted Developer Studio ELF.

## Hosted regression results

`tests/native_elf_window_bridge_host_test.cpp` exercises both creation callbacks, actual handle identity and ownership, drawing and presentation surface, keyboard and mouse dispatch, focus, invalid handles, forced allocation failure, normal close, app exit, repeated create/destroy, stale-handle rejection, complete-buffer memory-span checks, and ABI compatibility.

| Check | Result | Compiler diagnostics |
|---|---|---|
| Window bridge Debug (`-O0 -g`) | 56/56 checks pass | 64 warnings, 0 errors |
| Window bridge Release (`-O2 -DNDEBUG`) | 56/56 checks pass | 65 warnings, 0 errors |
| Native ELF validator host regression | Pass | 0 warnings, 0 errors |
| Native ELF runtime host regression | Pass | 0 warnings, 0 errors |
| Native ELF trampoline host regression | Pass | 0 warnings, 0 errors |
| Native ELF development app-model regression | Pass | 0 warnings, 0 errors |
| Native ABI layout regression | Pass; 464-byte, 57-slot table | 0 warnings, 0 errors |

The historical 42-check suite cannot be compared assertion-by-assertion because its source and report were unavailable. New check count is not treated as proof of historical equivalence.

## Native ELF and service compatibility

| Required service | Classification | Evidence and remaining gap |
|---|---|---|
| Native ELF format and loader | Partially verified | Accepted app is AMD64 ELF64 little-endian `ET_EXEC`; validator and runtime host regressions pass. The accepted ELF was not loaded in a guest. |
| Image mapping, entry point, application stack | Partially verified | Accepted ELF has entry `0x500d36f0` and 5 program headers; generic loader/runtime regressions and clean Server compile pass. No accepted-app entry/stack execution was observed. |
| Host table structure and callback signatures | Verified | Existing layout regression passes with the preserved 464-byte, 57-slot ABI; production callback code compiles in the Server build. |
| `request_window` and `request_window_ex` | Verified in hosted bridge path | Both return actual compositor IDs and are covered by the hosted production bridge test; no guest callback invocation was made. |
| Drawing and frame presentation | Verified in hosted bridge path | Surface identity and presentation are exercised against the production compositor bridge. |
| Keyboard, mouse, focus, close, and stale handles | Verified in hosted bridge path | Dispatch, focus ownership, close/teardown and stale rejection are checked by the bridge regression. Guest input was not observed. |
| Workspace and file APIs | Partially verified | Historical-compatible Server services and app-model regression are present; no accepted ELF exercised these callbacks end to end. |
| Build and Run host calls | Partially verified | Compatible service interfaces and app-model regression are present; accepted app Build/Run workflow was not run in the reconstructed Server. |
| Debugger host calls | Partially verified | Debug service surfaces remain in the historical baseline; the accepted ELF did not exercise them here. |
| Application cleanup | Partially verified | Bridge cleanup and repeated lifecycle paths pass; whole accepted-ELF process exit was not exercised. |

Overall accepted application compatibility is **partially verified** until an authorized guest run exercises the package through the Server loader and host services.

Application metadata remains unchanged: application version `0.1.0`, `minGuideXOSVersion` `0.5.0`, ABI `guidexos-c-abi-v1`. The minimum-platform policy and whether the provisional v0.5 Server branch is a production compatibility target remain unresolved.

## Dependency provenance

The original historical v0.5 checkout had no `third_party/mbedtls` tree or dependency profile. Exact pins and the guideXOS patch series remained available in the local v0.3 source/profile and were reconstructed for the isolated v0.5 integration; no v0.3 tree was copied wholesale.

- Mbed TLS 4.1.0: `0fe989b6b514192783c469039edd325fd0989806`.
- TF-PSA-Crypto 1.1.0: `29160dd877d29658279fd683b2ae57b320ddcf09`.
- Retained profile patches: `patches/mbedtls/0001-guidexos-phase8f.patch`, `0002-guidexos-phase8i-crypto-trace.patch`, `0003-guidexos-phase8j-crypto-diagnostics.patch`.
- The three patches pass `git apply --check` against the pinned dependency source. The adapted v0.5 `guidexos/mbedtls_profile.json` profile verifier passes with source and overlay hashes matched.
- No cryptographic stubs, verification bypass, or weakened security flags were used.

The fresh dependency tree is local to the isolated build clone at `third_party/mbedtls`; it is not tracked as a Server source commit. The profile, lock data, patch files, bootstrap script, and verifier are tracked in the recovery branch.

## Build qualification

| Build | Result | Warnings / errors |
|---|---|---|
| Clean isolated AMD64 Server kernel build (`mingw32-make -C kernel ARCH=amd64 SHELL=cmd.exe -j4 all`) | Pass; `kernel.elf` 2,912,416 bytes, SHA256 `D412CA995E6D182623ADF6E116FA5589EC89E8B2200A4C5A1B9C1929B0F021A6` | 270 warnings, 0 errors; warnings retained in `server-amd64-clean-build.log` |
| UEFI bootloader Release/x64 rebuild | Pass; 46,592-byte PE/COFF output, SHA256 `1A3B289229101D141D293339F99AA55C42597C001A228FB7555FBFB4104818AB` | 3 MSVC command-line override warnings, 0 errors |
| Mbed TLS/TF-PSA-Crypto profile and compile probe | Pass | Pinned revisions and profile hashes verified |

The clean kernel artifact was built in `D:/dev/guideXOSServer_TOOLS_RECOVERY3_BUILD2` from source HEAD `fd34f6e4e2df569f7ca2db1e78c17b12cab129cc`. No Debug kernel build was produced; focused bridge tests cover both Debug and Release.

## Private ESP audit

Fresh directory-backed ESP: `D:/dev/guideXOSServer_TOOLS_RECOVERY3_BUILD2/out/TOOLS-RECOVERY3-guest-image/ESP`. It was constructed from the selected Server baseline's desktop configuration, ramdisk and startup script, the newly built bootloader and kernel, the individually identity-checked Developer Studio application package, and the existing disposable `TOOLS13R1C/workspace` C/C++ fixture (`README.md`, `main.cpp`, `helpers.cpp`, `helpers.h`). The previous RECOVERY2 ESP was not promoted.

| ESP identity | Value |
|---|---|
| Files | 12 |
| Aggregate bytes | 72,782,257 |
| Canonical tree SHA256 | `B8144426A586412E4294F9EEF400591EE26947FF4043525456A86B48AFE627A4` |
| Accepted AMD64 Developer Studio ELF | 1,262,228 bytes; SHA256 `9CBC32163417A553B38A1F01EF69CDBAF49B99C58B9D63D0F06E2E9A31C1AC16` |
| Kernel | 2,912,416 bytes; SHA256 `D412CA995E6D182623ADF6E116FA5589EC89E8B2200A4C5A1B9C1929B0F021A6` |
| Source Server commit | `fd34f6e4e2df569f7ca2db1e78c17b12cab129cc` |

The per-file inventory is in `out/TOOLS-RECOVERY3-guest-image/provenance/package-manifest.json`; source and build notes are in `provenance/PROVENANCE.md`. The manifest records sizes and SHA256 for every ESP file. The canonical tree digest is SHA256 over UTF-8 without BOM of LF-terminated records ordered by ordinal relative-path comparison: `relative/path<TAB>decimal-bytes<TAB>uppercase-file-SHA256`. Manifest verification matched all 12 files. This is a static directory-backed preparation artifact, not boot evidence or a raw disk image.

## QAC and next prerequisite

Read-only QAC CLI `status` and `list` both succeeded. At the observed snapshot the coordinator was online (QAC 2.0.0, PID 13956), QEMU process count was 0 (0 foreign), managed sessions were 0, reservations were 0, and queued/blocked reservations were 0. No session was created or changed.

**Exact next guest-acceptance prerequisite:** obtain current explicit Tools-lane authorization for a managed QAC guest run, then recheck QAC readiness and use only the authorized managed launch path. This recovery did not authorize that run. No QEMU launch, QAC reservation, or unmanaged guest execution occurred.

## Remaining blockers

- Original commits, historical bridge source, cited qualification report, and historical regression source remain unavailable locally.
- The accepted Developer Studio ELF has not been run in the reconstructed Server; workspace, Build/Run, debugger, whole-application entry/stack, and process-exit compatibility remain partially verified.
- Minimum supported platform version policy is unresolved; no version metadata was changed.
- Guest acceptance remains pending explicit current Tools-lane authorization.
