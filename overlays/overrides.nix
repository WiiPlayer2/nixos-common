{ lib, inputs, ... }:
with lib;
let
  patchPinned =
    {
      pkg,
      version,
      overrideFn,

      extraInfo ? null,
      nixpkgsPR ? null,
    }:
    let
      nixpkgsPRInfo =
        if nixpkgsPR == null then
          null
        else
          ''
            Track the current state of the pull request at https://nixpk.gs/pr-tracker.html?pr=${toString nixpkgsPR}
          '';

      infoLines =
        let
          nonNullInfo = filter (x: x != null) [
            nixpkgsPRInfo
            extraInfo
          ];
          infoText = concatStrings (map (x: "\n\n${x}") nonNullInfo);
        in
        infoText;

      versionComparison = compareVersions pkg.version version;
      isOlderThanPinned = versionComparison == -1;
      isPinned = versionComparison == 0;
      isNewerThanPinned = versionComparison == 1;
    in
    if isOlderThanPinned then
      warn ''
        ${pkg.name} will be patched on version ${version} but nixpkgs currently ships ${pkgs.version}.
      '' pkg
    else if isPinned then
      warn ''
        ${pkg.name} is patched on version ${version}.${infoLines}
      '' (overrideFn pkg)
    else
      throw ''
        ${pkg.pname} was patched on version ${version} but nixpkgs now ships ${pkg.version}.${infoLines}
      '';

  pythonOverlay = pfinal: pprev: {
    cloup = pprev.cloup.overrideAttrs (
      finalAttrs: prevAttrs: {
        postPatch = prevAttrs.postPatch + ''
          exit 1
          substituteInPlace setup.py \
            --replace-fail "setuptools_scm<10" setuptools_scm
        '';
      }
    );
  };
in
{
  flake.overlays.overrides =
    final: prev:
    optionalAttrs (!prev ? __common_is_applied) {
      # TODO: this is just a "temporary" workaround while the overlay is imported via the legacy hosts flake module and the newer core nixos module
      __common_is_applied = true;

      # TODO: check whether it's supported on aarch64 now
      # poptracker = prev.unstable.poptracker.overrideAttrs (
      #   finalAttrs: prevAttrs: {
      #     installPhase =
      #       let
      #         elaboratedSystem = prev.lib.systems.elaborate prev.stdenv.hostPlatform.system;
      #         arch = elaboratedSystem.qemuArch;
      #         fixedInstallPhase = prev.lib.replaceStrings [ "x86_64" ] [ arch ] prevAttrs.installPhase;
      #       in
      #       fixedInstallPhase;

      #     meta = prevAttrs.meta // {
      #       platforms = prevAttrs.meta.platforms ++ [
      #         "aarch64-linux"
      #       ];
      #     };
      #   }
      # );

      cyanrip = patchPinned {
        pkg = prev.cyanrip;
        version = "0.9.3.1";
        overrideFn =
          x:
          x.overrideAttrs (attrs: {
            patches = (attrs.patches or [ ]) ++ [
              (final.fetchpatch {
                url = "https://github.com/cyanreg/cyanrip/commit/7dbbe1122248e91510351900af84a6f7c0464271.patch";
                hash = "sha256-qiDXNQFINI4QvAQ4+De7OXHnScQT3gSiPtheq+1rTkg=";
              })
            ];
          });
        extraInfo = ''
          See https://github.com/cyanreg/cyanrip/issues/142
        '';
      };

      # pince = patchPinned {
      #   pkg = prev.pince;
      #   version = "0.4.5";
      #   overrideFn = _: final.pince_0_10;
      #   extraInfo = ''
      #     The version in nixpkgs is very old and doesn't work correctly.
      #   '';
      # };

      henro = prev.henro.overrideAttrs (
        finalAttrs: prevAttrs: {
          # Bake a custom endpoint URL and naming model into the built static
          # site. Empty (the default) keeps the OpenRouter defaults. Per-browser
          # overrides still work via the Settings UI at runtime.
          endpointUrl = prevAttrs.endpointUrl or "http://localhost:5000/v1/chat/completions";
          namingModel = prevAttrs.namingModel or "auto/assistant";
        }
      );

      rider = patchPinned {
        pkg = prev.rider;
        version = "2026.2.4";
        overrideFn =
          pkg:
          pkg.overrideAttrs (
            finalAttrs: prevAttrs: {
              version = "2026.3.0.2";
              buildNumber = "263.7307.355";
              src = final.fetchurl {
                url = "https://download.jetbrains.com/rider/JetBrains.Rider-2026.3.0.2.tar.gz";
                hash = "sha256-0+hDE1lw1IxYAzaQIpv1llSXq1seEbrBuecHQyMiA7c=";
              };
              buildInputs = prevAttrs.buildInputs ++ [
                final.libsecret
                final.curl
                final.bionic
              ];
              autoPatchelfIgnoreMissingDeps = [ "liblog.so" ];
              preInstall = prevAttrs.preInstall or "" + ''
                local backend="lib/ReSharperHost" dir
                rm -f "$backend"/linux-*/libmsalruntime.so \
                  "$backend"/runtimes/linux-*/native/libmsalruntime.so
              '';
              meta = prevAttrs.meta // {
                knownVulnerabilities = filter (
                  x: !(hasPrefix "CVE-2026-111497" x) && !(hasPrefix "CVE-2026-114938" x)
                ) prevAttrs.meta.knownVulnerabilities;
              };
            }
          );
      };
    };
}
