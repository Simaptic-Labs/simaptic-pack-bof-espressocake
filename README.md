# simaptic-pack-bof-espressocake

EspressoCake BOF modules

This Empire module pack is maintained by hand: its modules were never part of
Empire core. See [CONTRIBUTING.md](CONTRIBUTING.md).

- The module list is in [`pack/README.md`](pack/README.md).
- The pack is installed through Empire's module marketplace and the plugin
  registry, not by cloning this repository. See [docs/INSTALLING.md](docs/INSTALLING.md).
- The modules are for authorized security testing, red-team engagements and
  research only. See [docs/SECURITY.md](docs/SECURITY.md).

Documentation: [docs/INSTALLING.md](docs/INSTALLING.md),
[docs/SECURITY.md](docs/SECURITY.md), [CONTRIBUTING.md](CONTRIBUTING.md).

## Sources and licenses

Every vendored source under `src/<tool>/` is pinned to an upstream commit in
[`UPSTREAM.yaml`](UPSTREAM.yaml). CI rebuilds each module from that pinned source.

<!-- sources:start -->
| Source | Upstream | Commit | License |
|---|---|---|---|
| `src/cidentifyservicedependencies_bof` | [EspressoCake/cIdentifyServiceDependencies_BOF](https://github.com/EspressoCake/cIdentifyServiceDependencies_BOF) | [`16508e0`](https://github.com/EspressoCake/cIdentifyServiceDependencies_BOF/tree/16508e091e93f0eddf20b426ab895112a7cd188c) | none |
| `src/defender_exclusions-bof` | [EspressoCake/Defender_Exclusions-BOF](https://github.com/EspressoCake/Defender_Exclusions-BOF) | [`61a7132`](https://github.com/EspressoCake/Defender_Exclusions-BOF/tree/61a7132fa7dfc108f6a96fd73214a990c0c3b368) | none |
| `src/defender_exclusions_creator_bof` | [EspressoCake/Defender-Exclusions-Creator-BOF](https://github.com/EspressoCake/Defender-Exclusions-Creator-BOF) | [`aa32267`](https://github.com/EspressoCake/Defender-Exclusions-Creator-BOF/tree/aa3226765965d7b58516e9130fb22bf8dd89dee5) | none |
| `src/readremoteprocesscommandline_bof` | [EspressoCake/ReadRemoteProcessCommandline_BOF](https://github.com/EspressoCake/ReadRemoteProcessCommandline_BOF) | [`2247465`](https://github.com/EspressoCake/ReadRemoteProcessCommandline_BOF/tree/2247465b8a074e68034ecad8a56665e3547babda) | none |
| `src/screenshotbof` | [EspressoCake/ScreenshotBOF](https://github.com/EspressoCake/ScreenshotBOF) | [`4042b77`](https://github.com/EspressoCake/ScreenshotBOF/tree/4042b77df8cf7ae58502f0d4daeb413a6062a16d) | MIT |
| `src/toggle_token_privileges_bof` | [EspressoCake/Toggle_Token_Privileges_BOF](https://github.com/EspressoCake/Toggle_Token_Privileges_BOF) | [`6b1a365`](https://github.com/EspressoCake/Toggle_Token_Privileges_BOF/tree/6b1a3654e87e92a01e4eae297e530b60cedf4c32) | none |
<!-- sources:end -->
