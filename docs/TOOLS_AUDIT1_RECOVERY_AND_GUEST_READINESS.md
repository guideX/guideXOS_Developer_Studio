# TOOLS-AUDIT1 — Repository Recovery and Guest Readiness

**Audit date:** 2026-12-03  
**Repository:** D:\dev\DeveloperStudio_TOOLS  
**Recovery outcome:** RECOVERED_WITH_GAPS  
**Guest readiness:** GUEST_PREPARATION_INCOMPLETE

## Executive summary

The Developer Studio Tools source repository is healthy, its expected TOOLS12 commits and source are present, and its starting HEAD matches the current GitHub Tools branch. Repository object checks passed. Debug and Release hosted builds both complete all 124 build steps. The accepted AMD64 ELF is absent as an original staged file, but the current source and toolchain reproduce its exact size and SHA-256; a separate ARM64 candidate also matches the recorded TOOLS12 identity.

Recovery is incomplete because four default CTest cases need generated debugger fixture ELFs that are absent, the selected Server checkout lacks the functional window bridge and its expected historical commits, and the final ESP, guest fixture, and runner are not present at their historical paths. The historical TOOLS13R1H runner and qualification report can be read from a Server repository commit, but they have not been restored or run against the missing inputs. QAC is online and idle; there is no current Tools-lane authorization or recorded .NET Support handoff. No QEMU, guest, QAC reservation, or QAC request action was performed.

## 1. Repository identity and integrity

| Property | Audit observation |
|---|---|
| Repository root | D:\dev\DeveloperStudio_TOOLS |
| Branch | DEVELOPER_STUDIO_TOOLS |
| Starting HEAD | 48f2da543517bd7238378c5a18769be148b10863 |
| Origin | git@github.com:guideX/guideXOS_Developer_Studio.git |
| Upstream | origin/DEVELOPER_STUDIO_TOOLS |
| Initial worktree | Clean |
| Initial ahead/behind count | 0/0 against the stored upstream tracking ref |
| GitHub branch check | GitHub API reported DEVELOPER_STUDIO_TOOLS at 48f2da543517bd7238378c5a18769be148b10863, equal to local HEAD |
| Tags | None |
| Worktree registrations | One: the current checkout only |
| Object integrity | git fsck --full --no-reflogs --unreachable produced no errors or unreachable-object output |

The GitHub branch endpoint was readable and confirmed the branch tip. A direct Git transport check using the configured SSH remote was denied because the local SSH key was not accepted; the GitHub API result independently confirmed the current branch SHA. The repository was synchronized at the start of this audit. This report is a new uncommitted documentation file; it has not been pushed.

Both historical TOOLS12 source commits, de921d3d2ba49f630295443d2236dfa7da34fec0 and 3d3feba2a460e52a765d713c876eda455e0bcc47, are ancestors of HEAD. The source comparison from de921d3d2ba49f630295443d2236dfa7da34fec0 through HEAD found no changes in src, app, CMakeLists.txt, build.ps1, or tests; later changes are documentation and preflight updates. No local-only application changes were found.

The current Tools, Main, and Debug directories are separate clones with independent Git object stores; they are not linked worktrees and have no alternates configured. The available related checkouts are:

| Checkout | Branch / state | Relationship |
|---|---|---|
| D:\dev\DeveloperStudio_TOOLS | DEVELOPER_STUDIO_TOOLS, clean at audit start | Recovered Tools source |
| D:\dev\DeveloperStudio_MAIN | main, clean | Separate Developer Studio clone |
| D:\dev\DeveloperStudio_DEBUG | DEVELOPER_STUDIO_DEBUGGING, clean | Separate Developer Studio clone |
| D:\dev\guideXOSServer_DEVELOPER_STUDIO | v0.5_DEVELOPER_STUDIO, clean | Selected Server integration candidate |
| D:\dev\QAC | main; coordinator online | Separate QAC repository |
| D:\dev\guideXOSServer | Has unrelated pre-existing uncommitted CPU/interrupt changes | Read-only inspection only; left untouched |

The former paths D:\dev\guideXOS_DeveloperStudio_Tools_Source, D:\dev\guideXOS_DeveloperStudio_Tools, D:\dev\guideXOSServerV0.5_TOOLS13R1E_INTEGRATION, D:\dev\guideXOSServerV0.5_TOOLS13_WINDOW_BRIDGE, and D:\dev\guideXOS_QAC are absent. The current repository has no obsolete worktree registration pointing to them. Their absence is not evidence of permanent data loss.

## 2. Recovery completeness

| Evidence class | Components |
|---|---|
| **A. Present and verified** | Application source and manifest; Tools registry; Find in Files; Go to File and Go to Line; project text-file navigation; Replace in Files preview; TODO/FIXME Task List; Document Outline; Project Symbols; cross-tool Back/Forward navigation; build scripts; hosted test sources; Native ELF package validation scripts; TOOLS1R–12 source history and documentation. |
| **B. Present but unverified or incomplete** | Current Native ELF CMake target and build.ps1 exist, but their end-to-end flow is blocked by missing generated fixtures or target configuration/source-list issues. Historical TOOLS13R1H runner is present in a Git object but not in the current working tree or at its configured paths. Current Server package and manifest exist, but current Server UI integration and runtime compatibility are not qualified. |
| **C. Missing locally but recoverable from available Git** | Commit 460a3864b505deb11df67f99f8a40e7a32385d4d in the Server repository contains docs/TOOLS13R1H_FIRST_AMD64_GUEST_ACCEPTANCE.md and scripts/run-tools13r1h-guest-acceptance.ps1. These files were read from the commit and the script parsed without syntax errors. They were not restored. |
| **D. Not found in scanned working trees or available local Git history** | Original accepted staged AMD64 ELF, final TOOLS13R1G ESP, /TOOLS13R1C/workspace fixture, historical Server bridge commits e712106509473247eba959a494b65595769372a6 and 37c15be49342ed833972ac819e88c88af144548d, and an active guest-runner authorization record. The accepted ELF is reproducible from current source, but its regenerated candidate is not the original artifact. |

The current app manifest declares Developer Studio 0.1.0, minimum guideXOS version 0.5.0, ABI guidexos-c-abi-v1, and AMD64 and ARM64 NativeElf targets. The active build and test files do not contain the obsolete source-root path D:\dev\guideXOS_DeveloperStudio_Tools_Source. Historical reports and the recovered runner still refer to old checkout or output paths.

## 3. Development milestone audit

The current branch retains the TOOLS1R–TOOLS12 source history. Feature source remains in the current tree; the source comparison confirms that the later branch history did not replace or remove the TOOLS12 application implementation. Historical qualification reports describe earlier results and are not new results from this audit.

| Milestone | Source and commit evidence | Historical qualification evidence | Current status and remaining dependency |
|---|---|---|---|
| TOOLS1R | Registry and Find in Files source present in branch history and current source. | Historical milestone evidence remains in repository history. | Source recovered; no guest acceptance claimed. |
| TOOLS2 | Go to File and Go to Line source present. | Historical milestone evidence remains in repository history. | Source recovered; no guest acceptance claimed. |
| TOOLS3 | Extended project-file navigation source present. | Historical milestone evidence remains in repository history. | Source recovered; no guest acceptance claimed. |
| TOOLS4 | Replace in Files preview source present. | Historical milestone evidence remains in repository history. | Preview is present; safe application remains constrained by the TOOLS5 storage findings. |
| TOOLS5 | Guarded replacement documentation and source are present. | docs/TOOLS5_GUARDED_REPLACEMENT.md records the storage safety audit and disabled Apply behavior. | Multi-file Apply was not implemented; a durable recovery journal or filesystem transaction and failure qualification remain prerequisites. |
| TOOLS6 | TODO/FIXME Task List source present. | Historical milestone evidence remains in repository history. | Source recovered; no guest acceptance claimed. |
| TOOLS7 | Hosted UI feature and qualification records are present in the historical branch. | Historical reports record real hosted UI qualification. | The current experimental Server executable is absent, so this audit did not rerun the real hosted UI harness. |
| TOOLS8 | Release configuration and regression documentation are present. | docs/TOOLS8_RELEASE_REGRESSION.md records the earlier Release investigation and its result. | Current Debug and Release builds pass; current full CTest is limited by missing generated debugger fixtures. |
| TOOLS9 | Document Outline source present. | Historical UI qualification is documented with later hosted integration evidence. | Source recovered; no current Server UI run. |
| TOOLS10 | Project Symbols source present. | Historical UI qualification is documented with later hosted integration evidence. | Source recovered; no current Server UI run. |
| TOOLS11 | Native resource hardening source and docs/TOOLS11_NATIVE_RESOURCE_READINESS.md are present. | Historical report records bounded Native ELF resource work. | Current Native ELF candidates reproduce recorded hashes; standard builder and CMake target have issues described below. |
| TOOLS12 | Navigation history source and docs/TOOLS12_NAVIGATION_HISTORY.md are present; source commits are ancestors of current HEAD. | The report records Debug and Release CTest 43/43 including two UI tests, hosted navigation acceptance, and AMD64/ARM64 package audits. | Historical evidence only. Current default CTest includes 41 tests and passes 37 in each configuration; no hosted UI test was rerun. |
| TOOLS13R1C–E | The expected historical Server integration commits were not found in the scanned Server object stores. | Historical report references earlier bridge qualification. | Selected Server branch has a stub request-window implementation and is not ready for guest integration. |
| TOOLS13R1F–G | The former preparation checkout and output directory are absent. | Historical reports identify the final ESP and guest preparation. | ESP and fixture were not found; canonical ESP digest cannot be verified. |
| TOOLS13R1H | Qualification commit 460a3864b505deb11df67f99f8a40e7a32385d4d is available in the Server repository’s origin/DEVELOPER_STUDIO_TOOLS history. | The report describes preparation-only behavior and a fail-closed guest authorization gate. | Script source parses, but it was not run because its default input paths and ESP are absent. The authorization gate was not executed. |

## 4. Debug build and tests

Environment included CMake 4.3.1, Ninja 1.13.2, MinGW-w64 g++ 15.2.0, Clang 22.1.8, LLD 22.1.8, windres, GNU readelf, and Server SDK headers. Fresh isolated output directories were used under out/TOOLS-AUDIT1-debug. The Debug configure succeeded and the hosted build completed 124/124 steps.

Serial CTest result: **37/41 passed**. Four debugger tests failed before reading fixture data because their generated ELF inputs are missing:

- developer_studio_debugger_structured_variables_test
- developer_studio_debugger_variables_test
- developer_studio_debugger_watches_test
- developer_studio_debugger_conditional_breakpoints_test

Missing files are tests/fixtures/debugger-phase8/build/bin/amd64/debugger-phase8.elf, tests/fixtures/debugger-phase9/build/bin/amd64/debugger-phase9.elf, and tests/fixtures/debugger-phase10/build/bin/amd64/debugger-phase10.elf. Fixture sources and build scripts are present. The failures report input.good() at the fixture load point; they do not demonstrate a failure in the application feature under test. The generated fixture outputs were not created during this audit.

## 5. Release build and tests

A separate fresh output directory, out/TOOLS-AUDIT1-release, was used. Release configure succeeded and the hosted build completed 124/124 steps.

Serial CTest result: **37/41 passed**, with the same four debugger tests failing on the missing generated phase 8–10 fixture ELFs. The project-search test passed when rerun alone and in the serial full run; an earlier concurrent run had produced a transient project-search assertion failure, which did not reproduce in isolation or serially.

The default CTest suite contains 41 tests. The two hosted Server UI integration cases are disabled unless configured with the experimental Server executable and package root. D:\dev\guideXOSServer_DEVELOPER_STUDIO does not contain guideXOSServer.experimental.exe, so the real hosted UI harness was unavailable. The historical TOOLS12 result of 43/43, including those UI cases, is recorded separately above and was not rerun.

## 6. Native ELF and package reproducibility

The standard build.ps1 AMD64 flow was attempted with isolated staging and scratch paths. It stopped at the missing generated phase 10 debugger fixture before native compilation. Direct CMake Native ELF target attempts also exposed Windows Clang linker configuration issues and an incomplete target source list: developer_studio_tools.cpp, developer_studio_debug_tips.cpp, developer_studio_debug_editor.cpp, and developer_studio_app_activation.cpp are absent from that target’s link inputs.

To test reproducibility without changing tracked build files, the production compile/link/strip recipe and ordered 38-source list from build.ps1 were executed directly into a separate ignored output directory. This yielded:

| Architecture | Candidate path | Size | SHA-256 | ELF identity |
|---|---|---:|---|---|
| AMD64 | out/TOOLS-AUDIT1-reproduced-package/Apps/DeveloperStudio/bin/amd64/developerstudio.elf | 1,262,228 bytes | 9CBC32163417A553B38A1F01EF69CDBAF49B99C58B9D63D0F06E2E9A31C1AC16 | ELF64 little-endian ET_EXEC, EM_X86_64, entry 0x500d36f0 |
| ARM64 | out/TOOLS-AUDIT1-reproduced-package/Apps/DeveloperStudio/bin/arm64/developerstudio.elf | 1,448,964 bytes | 9CEB966F4AD74EE70E138F7A2BA1797FCE9B50A007F3E57E74BD3C5EAD365AB7 | ELF64 little-endian ET_EXEC, AArch64, entry 0x500f60d0 |

Both candidates have no section metadata after stripping. The app manifest was copied into the candidate package, and tests/validate-developer-studio-package.ps1 passed with package_content_audit=PASS and exactly app.json plus the two architecture ELFs.

The AMD64 candidate matches the expected accepted size and digest exactly, so the committed source and compiler prerequisites are sufficient to reproduce the recorded bytes. The original accepted ELF file was not found in available D:\dev trees. The candidate remains a newly regenerated artifact under ignored out/; it must not be described as the original accepted binary. The production Server AMD64 ELF is a different file (1,128,572 bytes; SHA-256 1387CB09F2026252E4A277E96256C2BB59D06AE70ACFAA56A84EFEFF2F9CF845) and was not modified.

## 7. Server window bridge and integration

The selected Server checkout is D:\dev\guideXOSServer_DEVELOPER_STUDIO, branch v0.5_DEVELOPER_STUDIO, HEAD 801b4763aa09ddd6cab06bf726610063ca0389de, clean and aligned with its stored upstream tracking ref. The expected integration and bridge repair commits e712106509473247eba959a494b65595769372a6 and 37c15be49342ed833972ac819e88c88af144548d were not found in the scanned Server repositories’ local objects.

In the selected branch, host_bare_request_window validates arguments, assigns output ID 1, and returns success when the framebuffer is available. host_bare_request_window_ex delegates to that function. These paths do not create a KernelCompositor window or return a compositor-assigned ID. Separate frame-presentation code exists, but it does not make the request-window bridge functional. No matching bridge test suite was found in this checkout. The current Server executable required by the real hosted UI harness is also absent.

The stub fails the real window-creation requirement. The selected branch has not demonstrated compositor-assigned IDs, focus/input dispatch, close/teardown, or full-buffer span validation. The historical 42/42 hosted bridge result is historical evidence only; it is not a result for the selected Server branch. The historical keyboard key-up limitation remains noted. No Server runtime source was changed.

## 8. Mbed TLS dependency

The selected Server integration checkout does not contain third_party/mbedtls, .gitmodules, or the related lock/profile setup. A separate Server checkout at D:\dev\guideXOSServer contains the requested Mbed TLS 4.1.0 commit 0fe989b6b514192783c469039edd325fd0989806 and TF-PSA-Crypto 1.1.0 commit 29160dd877d29658279fd683b2ae57b320ddcf09, plus guideXOS profile patches. Its scripts/verify-mbedtls-profile.ps1 check passed, including version, patch-series, and normalized source hash checks.

The pinned sources and patches remain locally recoverable, but the selected integration branch does not currently consume them. The separate Server checkout has unrelated uncommitted CPU/interrupt changes; it was inspected read-only and left unchanged.

## 9. ESP, fixture, and guest runner

The expected ESP root D:\dev\guideXOS_DeveloperStudio_Tools_Source\out\TOOLS13R1G-final-guest-image\ESP and its former parent checkout are absent. No ESP tree matching 33 files and 72,774,398 bytes was found. The expected canonical tree hash DDB26BB2D986A331963971492C87EF2F5F9643AC07AB791E513DA966D2F59CDD was therefore not computed or verified. The /TOOLS13R1C/workspace DeveloperStudioNavigationSmoke fixture was also not found at its historical path or elsewhere in the searched D:\dev trees.

The historical runner at commit 460a3864b505deb11df67f99f8a40e7a32385d4d parses without PowerShell syntax errors. Its defaults point to the absent former Tools source/output roots, Server integration root, and historical compatibility report path. Static inspection shows a RunGuest switch and a fail-closed authorization check involving the experimental disposition marker and scoped authorization data. The historical report describes a no-RunGuest preparation-only invocation. This audit did not execute the runner, preparation mode, or authorization gate because its configured inputs are absent. No live authorization file was found. No QEMU process was started.

## 10. Platform version and QAC state

The Developer Studio manifest declares app version 0.1.0 and minGuideXOSVersion 0.5.0. The selected Server branch name v0.5_DEVELOPER_STUDIO is provisional; its kernel/core/include/kernel/version.h declares platform version 0.1.0. This leaves the version-policy mapping unresolved. Inspection did not establish a loader comparison that proves a runtime rejection, so this is an unmet declared minimum and unproven compatibility, not a demonstrated guest incompatibility. No metadata was changed and no version gate was bypassed.

The latest read-only QAC status check reported:

- Coordinator online as guideXOS QAC 2.0.0, PID 10656.
- Zero QEMU processes, zero managed sessions, zero queued requests, and zero blocked requests.
- Same-day read-only list/queue census earlier in the audit reported zero reservations and zero managed sessions. A later repeated list/queue attempt did not return within ten seconds and was interrupted; no state-changing QAC command was issued.

The QAC coordination record docs/QAC_SHARED_QEMU_COORDINATION_PHASE4R2.md states that .NET Support retains first QEMU priority and requires a separately authorized handoff. No current explicit Tools-lane authorization or formal .NET Support handoff was found. An idle coordinator and empty queue are not authorization. No QAC reservation was requested.

## 11. Assessment and recovery checklist

### Recovery outcome: RECOVERED_WITH_GAPS

Core tracked sources, expected Tools commits, repository integrity, and the GitHub Tools branch tip are verified. The source builds in Debug and Release, and both Native ELF candidates can be reproduced with the recorded hashes. Recovery is not complete because required generated test inputs and guest artifacts are missing, the standard Native ELF build path has blockers, and the selected Server integration checkout lacks the expected bridge and dependency configuration.

### Guest readiness: GUEST_PREPARATION_INCOMPLETE

Preparation is incomplete because the ESP, guest fixture, current runner inputs, and functional Server bridge are absent or unavailable. The version mapping remains unresolved and QAC authorization is not present. The evidence does not establish a demonstrated runtime incompatibility, so GUEST_COMPATIBILITY_BLOCKED does not apply. GUEST_READY_PENDING_AUTHORIZATION does not apply because technical preparation is incomplete.

### Ordered checklist

1. **Recover or identify a usable Server integration candidate.** Verify the missing expected commits from an authoritative source or identify a later replacement. Confirm real compositor window creation, compositor IDs, input/focus, close/teardown, and full-buffer validation with the hosted bridge suite.
2. **Restore the pinned dependency setup in the chosen Server build environment.** Use the preserved Mbed TLS and TF-PSA commits and profile verification; do not change versions or cryptographic settings.
3. **Resolve the platform-version contract with the Server/platform owner.** Use a Server target whose declared version satisfies the manifest minimum, or obtain an explicit supported experimental disposition. Do not lower the minimum or bypass a loader check.
4. **Recover or rebuild the guest-preparation inputs.** Recover the TOOLS13R1G ESP and fixture, verify the canonical ESP digest, then place the TOOLS13R1H runner against current paths. Exercise preparation-only behavior and the authorization gate without launching QEMU.
5. **Complete hosted verification.** Generate missing debugger ELF fixtures in an isolated preparation flow, rerun all Debug and Release CTest cases, then run the actual experimental Server UI integration tests and bridge suite.
6. **Obtain explicit QAC lane authorization.** Record the .NET Support handoff or other current Tools-lane authorization, then recheck QAC status and reservations immediately before any future guest run.
7. **Perform one controlled native guest acceptance.** Only after the prior prerequisites pass, use the verified AMD64 package and disposable image under one QAC-managed reservation. This audit does not authorize that run and does not begin TOOLS13R2.

No repositories were reset, cleaned, switched, pruned, merged, rebased, cherry-picked, or cloned. No tracked source or Server runtime code was changed. Build and candidate package outputs were written only under ignored out/ directories in the Tools checkout. No accepted artifact was overwritten, no push was made, and no guest was launched.
