# Port EspressoCake BOFs into simaptic-pack-bof-espressocake — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Port six EspressoCake BOFs from simaptic-ce PR #1511 into this empty pack so it can cut a `1.0.0` release — building every `.o` from pinned upstream source, rewriting each module generator to the v8 `ModuleContext` API, and passing `make` plus `simaptic-pack-ci/ci/run_all.py`.

**Architecture:** One upstream per BOF cloned at a pinned commit into `src/<tool>/`, each with a vendored `beacon.h` and a `LICENSE` or `NOTICE`. A single root `Makefile` builds `.o` outputs under `pack/module_source/bof/<category>/<name>/` (gitignored). Each module ships a `pack/modules/bof/<category>/<name>.yaml` and — when it needs a custom entry point, named-enum translation, or non-default arg packing — a paired `.py` generator that uses `ModuleContext.read_source_bytes()` + `empire.server.utils.bof_packer.Packer` and returns a `ModuleResult`. `pack/plugin.yaml` depends on `csharp-core >=1.1.0` (the pack that ships RunCOFF, which Empire's `.NET` agents need to run BOF tasks).

**Tech Stack:** MinGW-w64 (`x86_64-w64-mingw32-gcc`, `i686-w64-mingw32-gcc`), Empire v8 plugin API (`ModuleContext`, `ModuleResult`, `empire.server.utils.bof_packer.Packer`), make, Python 3 (for CI scripts).

**Spec:** The user's briefing at the top of this conversation (the port scope table mapping six modules to upstream repos and simaptic-ce issues #1451–#1456, plus the "Common instructions" rules 1–7) and PR branch `origin/feat/espressocake-bof-bundle` on `/home/dredg/simaptic-ce` for the as-shipped v7 module code the port replaces.

## Global Constraints

- **Base repo state:** fresh scaffold; only `main` commit is `d1b24b1 Scaffold bof-espressocake pack`. Work on branch `port-initial-modules`.
- **Attribution on commits:** end messages with `Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>`.
- **No publishing:** never push, tag, open a PR, or touch GitHub issues/PRs — the owner releases.
- **Build-from-source rule:** every `.o` under `pack/module_source/bof/` must come from `make` run against `src/<tool>/` vendored source pinned in `UPSTREAM.yaml`. Built `.o` files are gitignored (`pack/module_source/bof/**/*.o`). Never commit one.
- **License rule:** copy upstream `LICENSE` verbatim into `src/<tool>/LICENSE` when upstream ships one; otherwise write `src/<tool>/NOTICE` recording author, upstream URL and the pinned commit (bof-management precedent). EspressoCake confirmed licensing (per PR #1511), but no EspressoCake repo has a `LICENSE` committed — only `ScreenshotBOF` is tagged MIT in the user's table, and its tree must be checked for an actual LICENSE file; the rest use NOTICE.
- **v8 module API:** every `.py` generator uses `generate(context: ModuleContext) -> ModuleResult`. Read BOF bytes with `context.read_source_bytes(context.module.bof.x64)` (or `.x86`). Call `context.main_menu.modulesv2.format_bof_output(...)`. Return `ModuleResult(data=output)` when the call returns a string, pass through when it returns a `ModuleExecutionRequest` already.
- **No v7 shims:** PR branch's generators call `main_menu.modulesv2.module_source_path / module.bof.x64` and use positional `generate(main_menu, module, params, ...)` — rewrite, do not port.
- **Module id format:** `bof_<category>_<name>`. Hyphens in YAML names collapse to underscores in the id: `defender_exclusions-bof.yaml` → `bof_situational_awareness_defender_exclusions_bof`. Follow PR filenames.
- **Dependency pin:** `pack/plugin.yaml` must declare `csharp-core >=1.1.0` (RunCOFF ships there; without it Empire refuses to serve BOF tasks on .NET agents).
- **CI simaptic-pack-ci pin stays at** `e5d088e947ce4c37712e5463015991bbce67b5dc` and matches `shared-sources.lock` `empire_pack_ci:`. Do not bump.
- **Release version:** bump `pack/plugin.yaml` version from `0.0.0` to `1.0.0` and add a `## [1.0.0]` section to `CHANGELOG.md` listing the ported modules.
- **shared-sources.lock roots:** list the module roots this pack owns — `bof/collection`, `bof/management`, `bof/privesc`, `bof/situational_awareness`. `files:` stays `{}` (no files shared with other packs).

## Review Focus

- **beacon.h ABI mismatch between vendored source and Empire's RunCOFF loader.** A BOF compiled against a different `beacon.h` layout than the agent-side loader expects will crash on `BeaconDataParse` or return empty args. Vendor the beacon.h EspressoCake upstream ships (or when absent, copy bof-management's `src/injectAmsiBypass/beacon.h`, which matches the Cobalt Strike 4.1 BOF ABI the Empire RunCOFF loader targets). A quick diff of the chosen `beacon.h` against bof-management's copy catches a silent ABI drift.
- **Hyphen-in-name module id resolution at validate time.** `defender_exclusions-bof.yaml` must load; Empire's id normalization lowercases and converts `/` and `-` to `_`, producing `bof_situational_awareness_defender_exclusions_bof` (the id the simaptic-ce test suite expects). `ci/validate.py` calling `ps-empire plugin validate` fails if the module can't be loaded — pins this.
- **Default BOF generator arg ordering for modules without `custom_generate`.** `generate_script_bof` iterates `params.items()` in insertion order, skipping `agent|dotnetversion|architecture|entrypoint`. For `readremoteprocesscommandline_bof` (format `i`) and `cidentifyservicedependencies_bof` (format `Z`) the YAML's option order must place the single typed argument immediately after `Architecture`. Any extra option on either module silently shifts the pack layout.
- **Module source path confinement.** `ModuleContext.source_path()` rejects absolute paths, `..`, and anything symlinking outside `module_source_dir`. Every `bof.x86`/`bof.x64` value in YAML is a relative POSIX path under `pack/module_source/`. `ci/validate.py`'s source-resolution check pins this on every module YAML.
- **x86 build parity for the four dual-arch modules.** Four of six (`defender_exclusions-bof`, `defender_exclusions_creator_bof`, `screenshotbof`, `cidentifyservicedependencies_bof`) list an x86 object in YAML. A Makefile target that silently drops the `i686-w64-mingw32-gcc` line builds only x64 and lets the YAML point at a missing file — `ci/validate.py` would catch this since the x86 .o would not exist, but only after CI restores the uploaded artifact. For local `make`, the per-module build task asserts both `.o` files are produced.

---

## Task 1: Scaffolding + `toggle_token_privileges_bof`

**Files:**
- Create: `src/toggle_token_privileges_bof/` (vendored source dir) with `LICENSE` or `NOTICE`, `beacon.h`, and the upstream `.c` files needed for the BOF.
- Modify: `Makefile` — replace the placeholder `all:` with a per-tool target structure (sibling `simaptic-pack-bof-management/Makefile` is the template) and add a `toggle_token_privileges_bof` target.
- Modify: `UPSTREAM.yaml` — replace `sources: {}` with a block keyed by src dir.
- Modify: `.gitignore` — already ignores `pack/module_source/bof/**/*.o` and `src/**/*.o`; leave as is.
- Modify: `README.md` — fill `<!-- sources:start -->` / `<!-- sources:end -->` table with the first row (schema matches `simaptic-pack-bof-management/README.md`).
- Create: `pack/modules/bof/privesc/toggle_token_privileges_bof.yaml`
- Create: `pack/modules/bof/privesc/toggle_token_privileges_bof.py`
- Built (not committed): `pack/module_source/bof/privesc/toggle_token_privileges_bof/toggle_privileges_bof.x64.o`

**Interfaces:**
- Consumes: nothing (first task).
- Produces: the `Makefile` structure (per-tool `.PHONY` target names joined into `all:`, `CC_x64`/`CC_x86`/`OUTBASE` top-level vars), the `UPSTREAM.yaml` schema (`sources.<key>: repo/commit/path/license/author/differs`), and the module generator pattern (`from empire.server.core.module_context import ModuleContext; from empire.server.core.module_models import ModuleResult; from empire.server.utils.bof_packer import Packer; class Module: @staticmethod def generate(context: ModuleContext) -> ModuleResult`).

Upstream: `https://github.com/EspressoCake/Toggle_Token_Privileges_BOF` — x64 only, no LICENSE file upstream → `NOTICE`. Has two entry points, `enable` and `disable`, selected by `Action` option.

- [ ] **Step 1: Resolve the upstream commit pin.** Clone `https://github.com/EspressoCake/Toggle_Token_Privileges_BOF` to a scratchpad dir, `git log -1 --format=%H main` (or default branch), note the SHA.

- [ ] **Step 2: Vendor the source files.** Copy every `.c`, `.h`, and `beacon.h` under upstream root (or `src/`) into `src/toggle_token_privileges_bof/`. If upstream has no `beacon.h`, copy `beacon.h` from `/home/dredg/orca/workspaces/empire-packs/packs/simaptic-pack-bof-management/src/injectAmsiBypass/beacon.h`. Write `src/toggle_token_privileges_bof/NOTICE` with author (`EspressoCake`), upstream URL, and the pinned commit — follow `simaptic-pack-bof-management/src/injectAmsiBypass/NOTICE` verbatim as the template, swapping in the new values.

- [ ] **Step 3: Rewrite `Makefile`.** Replace the whole file with the per-tool-target layout from `simaptic-pack-bof-management/Makefile` (header comment lists upstreams; `CC_x64`/`CC_x86`/`OUTBASE` vars at top; `.PHONY: all clean list`; `all:` depends on every tool; `clean:` removes `.o` under `$(OUTBASE)`; `list:` echoes each `src/*/`). Add one target for this BOF:

```make
toggle_token_privileges_bof:
	@echo "Building toggle_token_privileges_bof"
	@mkdir -p $(OUTBASE)/privesc/toggle_token_privileges_bof
	$(CC_x64) -o $(OUTBASE)/privesc/toggle_token_privileges_bof/toggle_privileges_bof.x64.o \
		-c src/toggle_token_privileges_bof/<entry.c>
```

Replace `<entry.c>` with the upstream entry filename (typically `toggle_privileges_bof.c` or similar — inspect the vendored dir). The output `.o` name must be `toggle_privileges_bof.x64.o` (matches the PR YAML `bof.x64`).

- [ ] **Step 4: Rewrite `UPSTREAM.yaml`.** Replace `sources: {}` with:

```yaml
sources:
  toggle_token_privileges_bof:
    repo: https://github.com/EspressoCake/Toggle_Token_Privileges_BOF
    commit: <pinned sha>
    path: ""
    license: none
    author: EspressoCake
    differs: []
```

- [ ] **Step 5: Fill `README.md` sources table.** Between `<!-- sources:start -->` and `<!-- sources:end -->` write the header (`| Source | Upstream | Commit | License |` and separator) plus the one row for this BOF. Match `simaptic-pack-bof-management/README.md`'s row formatting exactly (short SHA linked to the upstream tree, license `none`).

- [ ] **Step 6: Write the module YAML.** Create `pack/modules/bof/privesc/toggle_token_privileges_bof.yaml` with the body from PR branch `origin/feat/espressocake-bof-bundle:empire/server/modules/bof/privesc/toggle_token_privileges_bof.yaml` verbatim. The `bof.x64:` value is `bof/privesc/toggle_token_privileges_bof/toggle_privileges_bof.x64.o`. `format_string:` is empty; `entry_point:` is empty; `advanced.custom_generate: true`.

- [ ] **Step 7: Write the module generator.** Create `pack/modules/bof/privesc/toggle_token_privileges_bof.py` implementing:

```python
from empire.server.core.module_context import ModuleContext
from empire.server.core.module_models import ModuleResult
from empire.server.utils.bof_packer import Packer
import base64

class Module:
    @staticmethod
    def generate(context: ModuleContext) -> ModuleResult:
        # entry_point from Action; packer addint(PrivilegeIndex); call
        # context.main_menu.modulesv2.format_bof_output(entry_point=...)
```

Signature, imports, and return handling follow `simaptic-pack-bof-management/pack/modules/bof/management/patchit.py` exactly. The `Action` option selects `entry_point = "enable"` or `"disable"` (the only thing that differs from a typical BOF module). `PrivilegeIndex` is packed as a single `i` via `Packer().addint(int(context.params.get("PrivilegeIndex", "20") or "20"))`. Pass `entry_point=entry_point` to `format_bof_output`. Return `ModuleResult(data=output)` when the call returns a `str`; return the call directly when it is already a `ModuleResult`.

- [ ] **Step 8: Run the build to verify the target produces the .o.**

Run: `make toggle_token_privileges_bof`
Expected: exits 0; `pack/module_source/bof/privesc/toggle_token_privileges_bof/toggle_privileges_bof.x64.o` exists and is non-empty.

- [ ] **Step 9: Spot-check argument format matches the source.** `grep -E 'BeaconDataInt|BeaconDataExtract|BeaconDataShort' src/toggle_token_privileges_bof/*.c` — the source must read exactly one `BeaconDataInt` (`format_string: ''` + custom addint for PrivilegeIndex). If the source reads a string or more than one int, flag in the report and stop (do not reshape YAML to match the PR without the source backing it).

- [ ] **Step 10: Commit.**

```bash
git add Makefile UPSTREAM.yaml README.md src/toggle_token_privileges_bof \
    pack/modules/bof/privesc/toggle_token_privileges_bof.yaml \
    pack/modules/bof/privesc/toggle_token_privileges_bof.py
git commit -m "port(privesc): toggle_token_privileges_bof — vendored src, v8 ModuleContext port"
```

## Task 2: `screenshotbof` (collection)

**Files:**
- Create: `src/screenshotbof/` with `LICENSE` (upstream is MIT per the briefing — verify by cloning), `beacon.h`, and the upstream `.c`/`.h` files.
- Modify: `Makefile` — add `screenshotbof` target to `.PHONY all:` and define the target.
- Modify: `UPSTREAM.yaml` — add `screenshotbof` entry.
- Modify: `README.md` — add the row to the sources table.
- Create: `pack/modules/bof/collection/screenshotbof.yaml`
- Create: `pack/modules/bof/collection/screenshotbof.py`
- Built: `pack/module_source/bof/collection/screenshotbof/ScreenshotBOF.x64.o`, `.x86.o`.

**Interfaces:**
- Consumes: Task 1's `Makefile` (variables, `.PHONY`, `all:` list — append `screenshotbof`), `UPSTREAM.yaml` (add entry), `README.md` sources table (add row), and the generator pattern (`generate(context: ModuleContext) -> ModuleResult`).
- Produces: pattern for dual-arch builds (both `$(CC_x64)` and `$(CC_x86)` targets) and for packing raw bytes (`b`) plus integers (`iiiii`).

Upstream: `https://github.com/EspressoCake/ScreenshotBOF` — x86+x64, MIT per the briefing (confirm during vendoring). Options: `Architecture`, `Filename`, `SaveMethod`, `Pid`, `Grayscale`, `Quality`, `Scale`. format_string `biiiii`. Named enums: `SaveMethod` (`disk`→0, `download`→1, `screenshot`→2), `Grayscale` boolean → int 0/1.

- [ ] **Step 1: Resolve commit pin and vendor.** Clone upstream, note the current `HEAD` SHA for pinning. Copy `.c`/`.h`/`beacon.h` into `src/screenshotbof/`. Copy the upstream `LICENSE` (MIT) into `src/screenshotbof/LICENSE` verbatim.

- [ ] **Step 2: Add Makefile target.**

```make
screenshotbof:
	@echo "Building screenshotbof"
	@mkdir -p $(OUTBASE)/collection/screenshotbof
	$(CC_x64) -o $(OUTBASE)/collection/screenshotbof/ScreenshotBOF.x64.o \
		-c src/screenshotbof/<entry.c>
	$(CC_x86) -o $(OUTBASE)/collection/screenshotbof/ScreenshotBOF.x86.o \
		-c src/screenshotbof/<entry.c>
```

Append `screenshotbof` to the `all:` deps and `.PHONY:` line.

- [ ] **Step 3: Add UPSTREAM.yaml entry.**

```yaml
  screenshotbof:
    repo: https://github.com/EspressoCake/ScreenshotBOF
    commit: <pinned sha>
    path: ""
    license: MIT
    author: CodeX (codex_tf2)
    differs: []
```

- [ ] **Step 4: Add README.md source row.**

- [ ] **Step 5: Write `pack/modules/bof/collection/screenshotbof.yaml`.** Copy PR branch's YAML verbatim.

- [ ] **Step 6: Write `pack/modules/bof/collection/screenshotbof.py`.** Port PR branch's generator to `ModuleContext`:
  - `arch = context.params.get("Architecture", "x64").lower()`; `obj = context.module.bof.x86 if arch == "x86" else context.module.bof.x64`
  - `bof_data = context.read_source_bytes(obj)`
  - `packer = Packer(); packer.addWstr(filename); packer.addint(save_method_int); packer.addint(pid); packer.addint(grayscale_int); packer.addint(quality); packer.addint(scale)`
  - `save_method_int` from `{"download": 0, "disk": 1}`; `grayscale_int` from `1 if str(grayscale_raw).lower() in ("true", "1") else 0`
  - Call `context.main_menu.modulesv2.format_bof_output(bof_data_b64=..., hex_data=packer.getbuffer_data(), agent_language=context.agent_language, obfuscate=context.obfuscate)` and wrap in `ModuleResult(data=...)` if `str`.

- [ ] **Step 7: Build and verify.**

Run: `make screenshotbof`
Expected: exits 0; both `ScreenshotBOF.x64.o` and `ScreenshotBOF.x86.o` under `pack/module_source/bof/collection/screenshotbof/`.

- [ ] **Step 8: Commit.**

```bash
git add Makefile UPSTREAM.yaml README.md src/screenshotbof \
    pack/modules/bof/collection/screenshotbof.yaml \
    pack/modules/bof/collection/screenshotbof.py
git commit -m "port(collection): screenshotbof — vendored src (MIT), v8 ModuleContext port"
```

## Task 3: `defender_exclusions-bof` (situational_awareness)

**Files:**
- Create: `src/defender_exclusions-bof/` with `NOTICE`, `beacon.h`, upstream source.
- Modify: `Makefile`, `UPSTREAM.yaml`, `README.md` sources table.
- Create: `pack/modules/bof/situational_awareness/defender_exclusions-bof.yaml`
- Create: `pack/modules/bof/situational_awareness/defender_exclusions-bof.py`
- Built: `pack/module_source/bof/situational_awareness/defender_exclusions-bof/cEnumerateDefender.x64.o`, `.x86.o`.

**Interfaces:**
- Consumes: Task 1 patterns + Task 2's dual-arch Makefile pattern.
- Produces: nothing new.

Upstream: `https://github.com/EspressoCake/Defender_Exclusions-BOF` — x86+x64, no LICENSE → NOTICE. Options: `Architecture`, `EnumerationOption`. format_string `i`. Named enum: `EnumerationOption` (`path`→1, `process`→2, `extension`→3). entry_point `go`.

- [ ] **Step 1:** Clone, pin commit SHA, vendor source + `beacon.h`, write `NOTICE`.

- [ ] **Step 2:** Add Makefile target (same dual-arch shape as Task 2); mkdir path is `$(OUTBASE)/situational_awareness/defender_exclusions-bof/`.

- [ ] **Step 3:** Add UPSTREAM.yaml entry (`license: none`, `author: EspressoCake`).

- [ ] **Step 4:** Add README.md source row.

- [ ] **Step 5:** Write YAML from PR branch verbatim.

- [ ] **Step 6:** Write `.py` using the Task 2 template: pack `addint(_ENUMERATION_MAP.get(...))` with the map `{"path": 1, "process": 2, "extension": 3}`. No custom entry_point (YAML carries `entry_point: 'go'`).

- [ ] **Step 7: Build and verify.**

Run: `make defender_exclusions-bof` (use the Makefile target name)
Expected: both `.o` files produced.

- [ ] **Step 8: Commit.**

```bash
git add Makefile UPSTREAM.yaml README.md src/defender_exclusions-bof \
    pack/modules/bof/situational_awareness/defender_exclusions-bof.yaml \
    pack/modules/bof/situational_awareness/defender_exclusions-bof.py
git commit -m "port(situational_awareness): defender_exclusions-bof — vendored src, v8 port"
```

## Task 4: `defender_exclusions_creator_bof` (management)

**Files:**
- Create: `src/defender_exclusions_creator_bof/` with `NOTICE`, `beacon.h`, upstream source.
- Modify: `Makefile`, `UPSTREAM.yaml`, `README.md`.
- Create: `pack/modules/bof/management/defender_exclusions_creator_bof.yaml`
- Create: `pack/modules/bof/management/defender_exclusions_creator_bof.py`
- Built: `pack/module_source/bof/management/defender_exclusions_creator_bof/cGenerateDefenderExclusion.x64.o`, `.x86.o`.

**Interfaces:**
- Consumes: Task 1 + Task 2 patterns.
- Produces: pattern for `iiZ` packing (two ints + one wide string) — used below.

Upstream: `https://github.com/EspressoCake/Defender-Exclusions-Creator-BOF`. x86+x64, no LICENSE → NOTICE. Options: `Architecture`, `Method`, `ExclusionType`, `ExclusionValue`. format_string `iiZ`. Named enums: `Method` (`add`→1, `remove`→2); `ExclusionType` (`path`→1, `extension`→2, `process`→3). entry_point `go`.

- [ ] **Step 1:** Clone, pin, vendor, NOTICE.

- [ ] **Step 2:** Add Makefile target (dual-arch); output filename `cGenerateDefenderExclusion.x64.o`, `.x86.o`.

- [ ] **Step 3:** UPSTREAM.yaml entry.

- [ ] **Step 4:** README.md source row.

- [ ] **Step 5:** YAML from PR branch verbatim.

- [ ] **Step 6:** `.py` generator: `packer.addint(method_int); packer.addint(exclusion_type_int); packer.addWstr(exclusion_value)`. Maps as above.

- [ ] **Step 7:** `make defender_exclusions_creator_bof` → two `.o` files.

- [ ] **Step 8: Commit.**

```bash
git add Makefile UPSTREAM.yaml README.md src/defender_exclusions_creator_bof \
    pack/modules/bof/management/defender_exclusions_creator_bof.yaml \
    pack/modules/bof/management/defender_exclusions_creator_bof.py
git commit -m "port(management): defender_exclusions_creator_bof — vendored src, v8 port"
```

## Task 5: `readremoteprocesscommandline_bof` (situational_awareness)

**Files:**
- Create: `src/readremoteprocesscommandline_bof/` with `NOTICE`, `beacon.h`, upstream source.
- Modify: `Makefile`, `UPSTREAM.yaml`, `README.md`.
- Create: `pack/modules/bof/situational_awareness/readremoteprocesscommandline_bof.yaml` **only** — no `.py` (no `custom_generate`, Empire's default BOF generator handles `Architecture` + single `i` Pid).
- Built: `pack/module_source/bof/situational_awareness/readremoteprocesscommandline_bof/remote_process_commandline.x64.o`.

**Interfaces:**
- Consumes: Task 1 Makefile pattern (single-arch target).
- Produces: pattern for a module without `custom_generate` — the YAML alone.

Upstream: `https://github.com/EspressoCake/ReadRemoteProcessCommandline_BOF`. x64 only, no LICENSE → NOTICE. Options: `Architecture` (x64 only, suggested_values `[x64]`), `Pid`. format_string `i`. entry_point `go`. No custom_generate.

- [ ] **Step 1:** Clone, pin, vendor, NOTICE.

- [ ] **Step 2:** Add Makefile x64-only target; output `remote_process_commandline.x64.o`.

- [ ] **Step 3:** UPSTREAM.yaml entry.

- [ ] **Step 4:** README.md source row.

- [ ] **Step 5:** YAML from PR branch verbatim. **Verify no `.py` is created** — the PR branch intentionally does not ship one for this module, and Empire's `generate_script_bof` packs the single `Pid` option as `i` after skipping `Architecture`.

- [ ] **Step 6:** `make readremoteprocesscommandline_bof` → one x64 `.o`.

- [ ] **Step 7: Commit.**

```bash
git add Makefile UPSTREAM.yaml README.md src/readremoteprocesscommandline_bof \
    pack/modules/bof/situational_awareness/readremoteprocesscommandline_bof.yaml
git commit -m "port(situational_awareness): readremoteprocesscommandline_bof — vendored src"
```

## Task 6: `cidentifyservicedependencies_bof` (situational_awareness)

**Files:**
- Create: `src/cidentifyservicedependencies_bof/` with `NOTICE`, `beacon.h`, upstream source.
- Modify: `Makefile`, `UPSTREAM.yaml`, `README.md`.
- Create: `pack/modules/bof/situational_awareness/cidentifyservicedependencies_bof.yaml` **only** — no `.py` (no `custom_generate`).
- Built: `pack/module_source/bof/situational_awareness/cidentifyservicedependencies_bof/cIdentifyServiceDependencies.x64.o`, `.x86.o`.

**Interfaces:**
- Consumes: Task 2 dual-arch Makefile pattern; Task 5's "no `.py`" default-generator pattern.
- Produces: nothing new.

Upstream: `https://github.com/EspressoCake/cIdentifyServiceDependencies_BOF`. x86+x64, no LICENSE → NOTICE. Options: `Architecture`, `ServiceName`. format_string `Z`. entry_point `go`. No custom_generate.

- [ ] **Step 1:** Clone, pin, vendor, NOTICE.

- [ ] **Step 2:** Add Makefile dual-arch target; outputs `cIdentifyServiceDependencies.x64.o`, `.x86.o`.

- [ ] **Step 3:** UPSTREAM.yaml entry.

- [ ] **Step 4:** README.md source row.

- [ ] **Step 5:** YAML from PR branch verbatim. **Verify no `.py`.**

- [ ] **Step 6:** `make cidentifyservicedependencies_bof` → two `.o` files.

- [ ] **Step 7: Commit.**

```bash
git add Makefile UPSTREAM.yaml README.md src/cidentifyservicedependencies_bof \
    pack/modules/bof/situational_awareness/cidentifyservicedependencies_bof.yaml
git commit -m "port(situational_awareness): cidentifyservicedependencies_bof — vendored src"
```

## Task 7: Release metadata (plugin.yaml, CHANGELOG, shared-sources.lock, pack README)

**Files:**
- Modify: `pack/plugin.yaml` — bump `version: 0.0.0` → `1.0.0`; add `dependencies:` block with `csharp-core >=1.1.0`.
- Modify: `pack/README.md` — list the six module ids (one per line, bullet).
- Modify: `CHANGELOG.md` — add `## [1.0.0]` section listing the ported modules.
- Modify: `shared-sources.lock` — set `roots:` to the pack's module roots.

**Interfaces:**
- Consumes: Tasks 1–6 (every module and src dir must be in place before this task runs, because pack/README.md lists them and `roots:` must match actual YAML locations).
- Produces: a releasable pack for Task 8 verification.

- [ ] **Step 1: Bump plugin.yaml version and add dep.**

Modify `pack/plugin.yaml` from:

```yaml
version: 0.0.0
```

to:

```yaml
dependencies:
- name: csharp-core
  version: '>=1.1.0'
version: 1.0.0
```

Place `dependencies:` right where `simaptic-pack-bof-management/pack/plugin.yaml` has it (alphabetical by top-level key).

- [ ] **Step 2: Fill pack/README.md module list.**

Replace the placeholder block with:

```markdown
# bof-espressocake

EspressoCake BOF modules

## Modules

- `bof_collection_screenshotbof`
- `bof_management_defender_exclusions_creator_bof`
- `bof_privesc_toggle_token_privileges_bof`
- `bof_situational_awareness_cidentifyservicedependencies_bof`
- `bof_situational_awareness_defender_exclusions_bof`
- `bof_situational_awareness_readremoteprocesscommandline_bof`
```

(Match `simaptic-pack-bof-management/pack/README.md` tone; alphabetical ids.)

- [ ] **Step 3: Add CHANGELOG [1.0.0] section.**

Insert above `## [Unreleased]`:

```markdown
## [1.0.0]

### Added

- Initial release: six EspressoCake BOFs ported from simaptic-ce PR #1511.
  - `bof_collection_screenshotbof`
  - `bof_management_defender_exclusions_creator_bof`
  - `bof_privesc_toggle_token_privileges_bof`
  - `bof_situational_awareness_cidentifyservicedependencies_bof`
  - `bof_situational_awareness_defender_exclusions_bof`
  - `bof_situational_awareness_readremoteprocesscommandline_bof`
- Depends on the `csharp-core` pack (`>=1.1.0`) for RunCOFF (BOF execution on .NET agents).
```

- [ ] **Step 4: Set shared-sources.lock roots.**

Modify `shared-sources.lock`:

```yaml
empire_pack_ci: e5d088e947ce4c37712e5463015991bbce67b5dc
files: {}
roots:
- bof/collection
- bof/management
- bof/privesc
- bof/situational_awareness
```

- [ ] **Step 5: Commit.**

```bash
git add pack/plugin.yaml pack/README.md CHANGELOG.md shared-sources.lock
git commit -m "release: cut 1.0.0 — pin csharp-core dep, fill module list, set roots"
```

## Task 8: Full build, local CI run, gate report

**Files:**
- Create: `/home/dredg/orca/gate-reports/simaptic-pack-bof-espressocake.md`

**Interfaces:**
- Consumes: Tasks 1–7 (all modules and metadata must be in place).
- Produces: the owner's handoff report.

- [ ] **Step 1: Full clean build.**

Run:
```bash
cd /home/dredg/orca/workspaces/simaptic-pack-bof-espressocake/port-initial-modules
make clean && make
```

Expected: exit 0; `find pack/module_source/bof -name '*.o' | wc -l` reports 10 (x64-only: toggle, readremote = 2; dual-arch: screenshot, defender_enum, defender_creator, cidentify = 8). Save the full output to paste into the report.

- [ ] **Step 2: Run local CI.**

Run:
```bash
poetry -C /home/dredg/simaptic-ce run python \
  /home/dredg/orca/workspaces/simaptic-pack-ci/ci/run_all.py . \
  --empire /home/dredg/simaptic-ce \
  --registry /home/dredg/orca/workspaces/empire-packs/registry-8x/registry.yaml \
  --ci-repo /home/dredg/orca/workspaces/simaptic-pack-ci
```

Expected: `simaptic-pack-bof-espressocake: ok` as the last line. Save complete stdout+stderr for the report. If `validate`, `drift`, `generate`, or `metadata` fails, debug and re-run — do not stop at the first failure (`run_all.py` continues through all jobs).

- [ ] **Step 3: Write `/home/dredg/orca/gate-reports/simaptic-pack-bof-espressocake.md`.** Sections, in order:

  - **Modules ported:** the six module ids, each with its upstream URL + pinned SHA + license disposition (LICENSE copied vs NOTICE written).
  - **Modules dropped:** any of the six that failed to build or whose source didn't match the PR arg format — empty if all six landed.
  - **Licenses:** which upstreams had a LICENSE file (copied verbatim) vs which got NOTICE. Specifically call out whether ScreenshotBOF shipped MIT.
  - **Helpers inlined:** list any `empire.server.utils.*` helper the PR relied on that doesn't exist on v8 and had to be inlined into a module's `.py`. Expected: none — the PR used `main_menu.modulesv2.module_source_path` (removed on v8); rewriting to `context.read_source_bytes(context.module.bof.x64)` inlines nothing.
  - **Build output:** full `make clean && make` stdout+stderr.
  - **Local CI output:** full `run_all.py` stdout+stderr, including each job's section.
  - **Open questions for the owner:** e.g. whether EspressoCake wants the MIT line kept on ScreenshotBOF's row or a NOTICE added as well; any upstream commit whose HEAD moved between pin resolution and commit.

- [ ] **Step 4: Commit the plan and report back.**

```bash
# Nothing new to commit here if the gate-report lives outside the repo.
# If the plan itself is staged under docs/superpowers/plans/, commit it with the task 1 commit.
git status
```

Verify `git status` is clean. Do not push. Do not tag. Do not touch issues #1451–#1456 or PR #1511.

---

## Self-Review Notes (plan author, pre-handoff)

1. **Spec coverage:** every row in the user's table maps to exactly one of Tasks 1–6; rule 1 (build from source) → Tasks 1–6 Makefile targets; rule 2 (licenses) → each task's LICENSE/NOTICE step; rule 3 (v8 API) → each `.py` task; rule 4 (release metadata) → Task 7; rule 5 (verify) → Task 8; rule 6 (git) → Global Constraints; rule 7 (report) → Task 8 step 3.
2. **Review Focus:** beacon.h ABI, hyphen-name id, default-generator ordering, path confinement, and x86 parity all map to CI checks that Task 8's `run_all.py` exercises; this plan documents them in Review Focus rather than adding bespoke tests because the local-CI run is the test.
3. **Step scan:** each step is one action with a single checkable result; code blocks only appear where the Makefile target shape or the Python call list is the specific decision locked in.
4. **Proportion:** the plan is longer than any one module file but shorter than the six source trees it brings in; most of the length is the Review Focus and Task 7's exact text blocks, both of which lock down specific values.
