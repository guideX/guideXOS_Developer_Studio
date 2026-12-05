# TOOLS_RECOVERY2 Guest Prerequisites

**Date:** 2026-12-04
**Outcome:** **C — TOOLS_RECOVERY2_SERVER_BLOCKER**

This recovery restored the generated debugger fixtures, complete hosted verification, the accepted Developer Studio package candidate, the guarded guest runner, and an isolated directory-backed ESP. The previously accepted Server bridge commits are not available in the inspected Git object stores. The available v0.3 Server has a real base Native ELF window bridge, but lacks services required by Developer Studio and does not resolve the declared 0.5.0 platform minimum. No compatible Server integration was made, so the guest is not ready to launch.

No QAC reservation or guest execution was requested. The recovered runner was only used in preparation mode and in a fail-closed authorization check. No QEMU process was started by RECOVERY2.

## 1. Repository discovery and Git integrity

The Tools repository is **D:\dev\DeveloperStudio_TOOLS**, branch **DEVELOPER_STUDIO_TOOLS**, starting HEAD **48f2da543517bd7238378c5a18769be148b10863**, tracking **origin/DEVELOPER_STUDIO_TOOLS** at the start of recovery. Its origin is **git@github.com:guideX/guideXOS_Developer_Studio.git**. The branch was not switched, reset, cleaned, stashed, rebased, or merged.

The only pre-existing non-ignored Tools worktree change was the untracked **docs/TOOLS_AUDIT1_RECOVERY_AND_GUEST_READINESS.md**. It has been preserved without edits. Tools had one registered worktree. New build outputs, package artifacts, generated fixture ELFs, and the candidate ESP are ignored beneath **out/** or fixture **build/** directories.

Related checkouts and observed identities:

| Checkout | Branch / HEAD | State and relevance |
|---|---|---|
| **D:\dev\DeveloperStudio_MAIN** | **main**, **058c83fe1ae270a103eadc7caca961328e8abe2a** | Clean; separate application checkout. |
| **D:\dev\DeveloperStudio_DEBUG** | **DEVELOPER_STUDIO_DEBUGGING**, **90aa7646e8b81dbe81c24e904c6c22481adccbbc** | Existing untracked Debugging recovery reports preserved; not modified. |
| **D:\dev\guideXOSServer_DEVELOPER_STUDIO** | **v0.5_DEVELOPER_STUDIO**, **801b4763aa09ddd6cab06bf726610063ca0389de** | Clean selected v0.5 checkout; lacks the recovered window bridge and has no local Mbed TLS source/profile. |
| **D:\dev\guideXOSServer** | **main**, **36b396fcc834a5dd976439c19a4c1f2e9d360776** | Clean current mainline Server checkout; inspected read-only. |
| **D:\dev\guideXOSServer_TOOLS_RECOVERY2** | Detached at **36b396fcc834a5dd976439c19a4c1f2e9d360776** | Isolated Server candidate worktree; tracked source remains unchanged. |
| **D:\dev\QAC** | **main**, **1ea193258690f9e7b39390b101a117166ef8bbdd** | Existing untracked **.vs/** preserved; no QAC files changed. |

The candidate Server worktree is registered separately and did not replace or modify either active Server checkout. Both reported accepted bridge commits, **37c15be49342ed833972ac819e88c88af144548d** and **e712106509473247eba959a494b65595769372a6**, are absent from the inspected Tools and Server object stores. The Server commit that contained the historical guest runner and helper, **460a3864b505deb11df67f99f8a40e7a32385d4d**, was available and used to restore those scripts.

At closeout, Tools contains the recovery changes listed below and is committed locally. The final Tools HEAD is reported in the RECOVERY2 task closeout.

## 2. Debugger ELF fixture recovery

The original four CTest failures were:

- **developer_studio_debugger_structured_variables_test**
- **developer_studio_debugger_variables_test**
- **developer_studio_debugger_watches_test**
- **developer_studio_debugger_conditional_breakpoints_test**

They consume three generated, ignored ELF fixtures:

- **tests/fixtures/debugger-phase8/build/bin/amd64/debugger-phase8.elf**
- **tests/fixtures/debugger-phase9/build/bin/amd64/debugger-phase9.elf**
- **tests/fixtures/debugger-phase10/build/bin/amd64/debugger-phase10.elf**

Each fixture has checked-in C/C++ sources and a source-based **build.ps1**. The outputs are build artifacts, not tracked source files. The CMake test configuration previously did not arrange fixture generation before the tests. The scripts compile/link for AMD64 with Clang++ and LLD using DebugSymbols, the guideXOS SDK include tree, and validate the result with readelf.

Added **tests/build-debugger-elf-fixtures.ps1** to call all three checked-in build procedures and reject outputs that are not little-endian ELF64, AMD64, ET_EXEC files. On Windows, CMake now discovers SDK/tool paths and adds **developer_studio_debugger_fixtures_setup** as a CTest fixture setup dependency for the four DWARF tests. The four C++ tests also now resolve their fixture roots from the configured test working directory instead of the obsolete hard-coded **D:\dev\guideXOS_Developer_Studio** path. Assertions were not changed.

The Debug CTest fixture setup generated phase 8 (11,168 bytes), phase 9 (10,288 bytes), and phase 10 (11,552 bytes). All three passed ELF identity validation and all four previously failing tests executed and passed in both configurations.

## 3. Hosted validation

Fresh isolated builds completed successfully:

| Configuration | Build | CTest |
|---|---:|---:|
| Debug, **out/TOOLS-RECOVERY2-debug-final** | **124/124 steps** | **42/42 passed** |
| Release, **out/TOOLS-RECOVERY2-release-final** | **124/124 steps** | **42/42 passed** |

The additional CTest case is the debugger fixture setup step. No new failures were found.

Real hosted Server UI acceptance tests were also run against the isolated experimental hosted Server executable and recovered Developer Studio package:

- **developer_studio_task_list_hosted_ui_test** — passed.
- **developer_studio_project_symbols_hosted_ui_test** — passed.
- Hosted UI CTest result — **2/2 passed**.

These hosted Windows UI results do not qualify the Server v0.3 Native ELF runtime for the Developer Studio guest.

## 4. Developer Studio AMD64 package identity

The regenerated package is in **out/TOOLS-AUDIT1-reproduced-package/Apps/DeveloperStudio** and was copied into the isolated recovery ESP. The AMD64 ELF identity is:

| Property | Verified value |
|---|---|
| Size | **1,262,228 bytes** |
| SHA-256 | **9CBC32163417A553B38A1F01EF69CDBAF49B99C58B9D63D0F06E2E9A31C1AC16** |
| Format | ELF64, little-endian, ET_EXEC, EM_X86_64 |
| Entry | **0x500d36f0** |
| Sections | Stripped; no section metadata |

The package manifest is **2,217 bytes**, SHA-256 **47A9C855AE32A372CC7674350A9E7255BB58927FF943798CC929F6EDFCBCF1BE**. It declares app version **0.1.0**, **minGuideXOSVersion 0.5.0**, ABI label **guidexos-c-abi-v1**, and AMD64 and ARM64 NativeElf targets. The companion ARM64 ELF is 1,448,964 bytes with SHA-256 **9CEB966F4AD74EE70E138F7A2BA1797FCE9B50A007F3E57E74BD3C5EAD365AB7**. The package validator passed with exactly the manifest and the two architecture ELFs.

AUDIT1 records the regeneration provenance: the production compile/link/strip recipe and ordered 38-source list from **build.ps1** were executed directly into the isolated reproduced-package output because the standard package target had source-list/linker configuration issues. RECOVERY2 reran that checked-in recipe with the selected v0.5 SDK and obtained the same expected bytes. The exact PowerShell command used was:

    $id=[guid]::NewGuid().ToString('N'); $root=Join-Path 'out' "TOOLS-RECOVERY2-elf-v05-repro-$id"; & '.\build.ps1' -ServerRoot 'D:\dev\guideXOSServer_DEVELOPER_STUDIO' -SdkInclude 'D:\dev\guideXOSServer_DEVELOPER_STUDIO\sdk\include' -ToolchainRoot 'C:\Program Files\LLVM\bin' -StagingRoot (Join-Path $root 'staging') -BuildRoot (Join-Path $root 'build') -Configuration DebugSymbols -TargetArchitecture amd64 -SkipModelTest -SkipProjectTest

The run produced **out/TOOLS-RECOVERY2-elf-v05-repro-e99df9d1afcb4ce18820171f2fcef894/staging/Apps/DeveloperStudio/bin/amd64/developerstudio.elf** with the expected 1,262,228-byte size and SHA-256 **9CBC32163417A553B38A1F01EF69CDBAF49B99C58B9D63D0F06E2E9A31C1AC16**. Its source provenance is the 38 translation units, freestanding Clang++ compile flags, static LLD link, fixed entry **gx_main** and image base **0x50000000**, then **llvm-objcopy --strip-sections**, as defined in **build.ps1**. The hash and size exactly match the previously accepted AMD64 identity, but the file is a regenerated candidate, not the original missing file.

## 5. Server window bridge and integration assessment

The selected **v0.5_DEVELOPER_STUDIO** Server checkout remains untouched. Its Native ELF **request_window** implementation is a stub and does not provide the accepted real compositor window lifecycle.

The accepted repair and integrated candidate commits named in the recovery request were checked directly in the inspected Git object stores and are unavailable. The historical implementation therefore could not be applied or compared at source level.

The available Server mainline at **36b396fcc834a5dd976439c19a4c1f2e9d360776** contains a genuine base bridge in **kernel/core/native_elf_baremetal.cpp**. It creates a **KernelWindow**, registers it with **KernelCompositor**, uses compositor window identity, supports drawing/frame presentation, input/focus ownership, close/teardown, and validates application memory spans. This is meaningful base window functionality, but it is not an equivalent compatible substitute for the accepted v0.5 repair.

An additional isolated source-build comparison confirmed the SDK boundary. Running **build.ps1** with **ServerRoot D:\dev\guideXOSServer_TOOLS_RECOVERY2** and its v0.3 **sdk/include** failed while compiling the current **src/main.cpp**. The v0.3 SDK lacks the Development Debug types used by the app, including **gx_development_debug_expression**, **gx_development_debug_call_stack**, **gx_development_debug_variables**, and **gx_development_debug_breakpoint**, and lacks host-call fields **bare_metal_file_stat** and **bare_metal_file_read_workspace**. The failure occurred before linking or package staging and did not modify either Server checkout or the accepted package. This is an independent compile-time incompatibility result; it is not a failure in the v0.5 source reproduction below.

A fresh isolated **ServerV03PacManOnly** AMD64 build succeeded in the detached candidate. It produced build ID **6de8978c-0c79-4a3d-868d-b8aa2f5dc725** and a fresh kernel ELF of 2,850,784 bytes, SHA-256 **4AB6CFF2B1F8992CD664050014AC63C67AF33B746B26B8DA00128AF46F42D4D4**. The fresh bootloader is 58,368 bytes, SHA-256 **F7EC6820A81EE374002F2BFE3579FBEA5A0BA4976DD9F16FB538C401819BDA7C**. Build outputs remain isolated. Process-local make environment overrides were needed for this Windows/Git Bash setup; no tracked Server build script was changed.

The isolated candidate passed these hosted Server regressions:

- Native ABI layout.
- Native present-buffer validation.
- Native ELF security policy.
- Native debugger runtime.
- Settings native runtime (**908/908**).
- Compositor pointer buttons.
- Native filesystem contract.

The hosted UI executable was built using a private copy of the existing experimental batch script with its omitted existing **settings_presentation_core.cpp** translation unit included. The tracked Server script was not changed. These passes validate hosted regressions and the available v0.3 implementation; they do not establish v0.5 guest compatibility.

The v0.3 qualification records state that the runtime lacks the workspace filesystem, build, Run, and debugger host services required by Developer Studio. Its release target is Server **0.3.0**. A package launch or a successful base window creation would not validate those required workflows. The exact accepted v0.5 bridge must be recovered or replaced by a Server-owner-approved compatible implementation in an isolated integration candidate before guest testing.

## 6. Server dependency provenance

The v0.3 Server candidate’s tracked profile specifies Mbed TLS **4.1.0**, commit **0fe989b6b514192783c469039edd325fd0989806**, and TF-PSA-Crypto **1.1.0**, commit **29160dd877d29658279fd683b2ae57b320ddcf09**, plus three tracked guideXOS patches. The pinned source trees were available in the isolated candidate; **scripts/verify-mbedtls-profile.ps1** passed with **MBEDTLS_PROFILE_VERIFY=PASS** and **MBEDTLS_PATCH_COUNT=3**. No security-disabled substitute or arbitrary dependency version was used.

The selected v0.5 checkout has neither **third_party/mbedtls** nor **guidexos/mbedtls_profile.json**. Its actual dependency lock/profile cannot be verified from that checkout. The v0.3 pins match the historical pins supplied for the previous guest build, but that match does not prove the same pins are the v0.5 build contract. The Server owner must restore or identify the correct v0.5 dependency sources and profile before any compatible v0.5 integration build.

## 7. Reconstructed directory-backed ESP

The isolated ESP is **out/TOOLS-RECOVERY2-guest-image/ESP**. It was assembled from the fresh v0.3 candidate profile plus the verified Developer Studio package and source fixture. It contains the bootloader, fresh kernel, ramdisk, PacMan package/resources, desktop configuration, startup script, Developer Studio manifest and both ELFs, and the disposable fixture at **TOOLS13R1C/workspace** with README, main.cpp, helpers.cpp, and helpers.h. Server build identity and symbol audit records are kept separately under **out/TOOLS-RECOVERY2-guest-image/provenance/**.

| ESP identity | Value |
|---|---|
| Files | **23** |
| Total file bytes | **74,220,848** |
| Canonical tree SHA-256 | **3A6F841FF079BB827939E5BE9C880CD78E0882D637E25C0A908BA18D4BE465E4** |

The original ESP identity was 33 files, 72,774,398 bytes, SHA-256 **DDB26BB2D986A331963971492C87EF2F5F9643AC07AB791E513DA966D2F59CDD**. The reconstruction differs by 10 fewer files, 1,446,450 more bytes, and a different canonical digest. The original inventory was unavailable, so no per-file reconciliation is claimed. The reconstructed directory is a preparation artifact only; it is not a verified bootable ISO or raw disk image, and it was not booted.

## 8. Guest acceptance runner

The runner **scripts/run-tools13r1h-guest-acceptance.ps1** and helper **scripts/DeveloperStudio.QacAcceptance.psm1** were recovered from the historical Server commit above. Relocation defaults now point to the current Tools source, isolated ESP, isolated Server candidate, local QAC CLI fallback, and this report. The runner’s stored ESP and AMD64 expectations match the verified artifacts.

Validation performed:

- PowerShell parser reported no syntax errors.
- Preparation-only invocation passed package validation and reported 23 files, 74,220,848 bytes, ESP digest **3A6F841F…E465E4**, and accepted AMD64 size/hash. It found the QAC executable, QEMU executable, Server OVMF firmware, package manifest, and fixture files.
- Preparation-only output explicitly stated that no QAC reservation was requested and no QEMU process was launched.
- A **-RunGuest** invocation with an explicit nonexistent authorization JSON path reached the expected rejection, **Guest launch is blocked: provide a recorded TOOLS13R1H QAC authorization JSON before reservation.** The path remained absent. The check stopped before QAC process start, and no QAC run request or reservation was made.
- A **-RunGuest** invocation with an explicit nonexistent authorization JSON path reached the expected rejection, **Guest launch is blocked: provide a recorded TOOLS13R1H QAC authorization JSON before reservation.** The path remained absent. The check stopped before QAC process start, and no QAC run request or reservation was made.
- The helper’s QAC command shape was checked against the local CLI interface: **run --project DeveloperStudio --mode acceptance -- <QEMU executable and arguments>**.
- Static review confirmed the authorization check precedes QAC process start; reservation identity and owner PID are checked; the QEMU executable must be the QAC-owned direct child; the runner records serial/debug output and screenshots; and shutdown, reservation release, and owned-process cleanup are verified.
- The authorization gate is fail-closed. It requires this report’s unresolved-version experimental disposition marker and a separate recorded Tools-lane authorization JSON before the runner can reach process launch.

The marker **TOOLS13R1H_EXPERIMENTAL_NONRELEASE_APPROVED** records the previously approved experimental non-release testing disposition. It does not certify production compatibility and is not a QAC reservation authorization. RECOVERY2 did not supply an authorization JSON or call the QAC run interface.

## 9. Version and authorization safeguards

The version fields remain unchanged and distinct:

| Field | Observed value |
|---|---|
| Developer Studio application version | **0.1.0** |
| App manifest minimum platform metadata | **0.5.0** |
| Available Server mainline release target | **0.3.0** |
| Available Server kernel version string | **0.1.0** |
| Developer Studio Native ELF ABI label | **guidexos-c-abi-v1** |
| Available v0.3 SDK GX_API_VERSION | **0** |

The Server v0.3 qualification documentation says the minimum-version declaration is unresolved and loader enforcement is not established. No app version, kernel version, compatibility metadata, or ABI value was changed, and no loader check was bypassed. Previous experimental approval does not provide production compatibility certification.

A read-only QAC **status** check on 2026-12-04 reported the coordinator online, one already-managed session and one QEMU process, with no queued or blocked requests. This was a status observation only; no process or session was touched. No current Tools-lane authorization record or formal .NET Support handoff was found in the inspected audit records. An idle or available coordinator is not permission to launch. The managed session currently reported by QAC reinforces that RECOVERY2 must not request or start a guest.

## 10. Remaining gates and recommended next phase

The primary blocker is a compatible Server integration:

1. The Server owner should recover the exact accepted v0.5 repair/candidate history or provide the approved successor source and integration baseline.
2. The owner should confirm the real compositor window bridge behavior, ABI table/layout compatibility, full-buffer validation, and Developer Studio workspace/build/Run/debug service set on that baseline.
3. The owner should identify the v0.5 dependency profile and restore its legitimate pinned Mbed TLS and TF-PSA-Crypto sources.
4. Build and run the hosted bridge, Native ELF security, ABI, and Developer Studio workflow regressions in a separate Server worktree. Resolve only compatibility issues relevant to that baseline.
5. Reconstruct and re-audit the directory-backed ESP from the compatible Server build and the accepted application package.
6. Resolve the **minGuideXOSVersion 0.5.0** policy with the Server and Developer Studio owners without changing metadata or bypassing loader enforcement.
7. Obtain a fresh independent Tools-lane QAC authorization or documented .NET Support handoff. Then handle reservation and the first native guest smoke test in a separately authorized phase.

Until those gates are met, the current ESP and runner are useful for static preparation checks only. The runner must not be treated as guest-ready.

## 11. Local recovery change set

The local Tools recovery change set contains:

- CMake debugger fixture setup and CTest fixture dependencies.
- Relocation-safe fixture root selection in the four debugger tests.
- Source-based debugger ELF fixture build/identity helper.
- Recovered and relocated guest runner and QAC acceptance helper.
- This report and the preserved AUDIT1 report.

No Server, QAC, application-feature, package-version, or production Server checkout changes were committed. No changes were pushed.
