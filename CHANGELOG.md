# Changelog

All notable changes to `empire-pack-bof-espressocake` are documented here, in the
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) format. Versions follow
[semver](https://semver.org): patch for a module fix, minor for a new module or
option, major for a removed or renamed module or a removed option.

## [Unreleased]

## [1.0.1]

### Fixed

- `bof_collection_screenshotbof`: `SaveMethod` disk now rejects a `Filename` that is not an absolute Windows path. The BOF passes it to `CreateFileA` unchanged, so a relative name resolves against the agent's working directory, which may not be writable, and any failure is reported only as a bare "Failed to save JPEG". The `Filename` and `SaveMethod` descriptions say so, and note that download/screenshot need a csharp-core release with RunCOFF file-callback support (1.2.0) plus an Empire server that saves BOF file frames.

## [1.0.0]

### Added

- Initial release: six EspressoCake BOFs, ported from Empire-Sponsors PR #1511
  (which never merged into Empire core on v8 because core no longer ships
  modules).
  - `bof_collection_screenshotbof`
  - `bof_management_defender_exclusions_creator_bof`
  - `bof_privesc_toggle_token_privileges_bof`
  - `bof_situational_awareness_cidentifyservicedependencies_bof`
  - `bof_situational_awareness_defender_exclusions_bof`
  - `bof_situational_awareness_readremoteprocesscommandline_bof`
- Depends on the `csharp-core` pack (`>=1.1.0`), which ships the RunCOFF loader
  the .NET agent runs BOF tasks through.
