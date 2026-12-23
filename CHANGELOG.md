# Changelog

All notable changes to `simaptic-pack-bof-espressocake` are documented here, in the
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) format. Versions follow
[semver](https://semver.org): patch for a module fix, minor for a new module or
option, major for a removed or renamed module or a removed option.

## [Unreleased]

## [1.0.1]

### Fixed

- Rename `empire` imports to `simaptic` in all four module `.py` files so the
  pack loads under Simaptic CE.
- Rename `agent_language` to `beacon_language` to match the Simaptic CE API.

## [1.0.0]

### Added

- Initial release: six EspressoCake BOFs, ported from simaptic-ce PR #1511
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
