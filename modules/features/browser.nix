{ ... }:
{
  # The machine's one browser: Firefox with its policies baked into the package (wrapFirefox
  # extraPolicies), so they apply however it's launched. Every URL is blocked except the
  # allowlist below plus local files. It's a perSystem package, like the shell, so it runs
  # anywhere: `nix run .#lockedFirefox`.
  #
  # Its profile lives in ~/.mozilla (not whitelisted in persistence.nix), so history, cookies
  # and logins are wiped every boot by design.
  perSystem =
    {
      pkgs,
      lib,
      system,
      ...
    }:
    let
      # Add sites here. Match patterns: https://mzl.la/3Kpw0cX (scheme://host/path, * wildcards).
      allowlist = [
        "https://*.gatech.edu/*"
        "https://gatech.instructure.com/*"
        "https://www.gradescope.com/*"
        "https://search.nixos.org/*"
        "https://arxiv.org/*"
        "https://*.arxiv.org/*"
        "http://firefox-portal-detection.com/*"
        # Local servers (typst preview, the Syncthing GUI). Match patterns can't name a port,
        # and one without a port matches every port.
        "http://127.0.0.1/*"
        "http://localhost/*"
      ];
    in
    {
      packages = lib.optionalAttrs (lib.hasSuffix "-linux" system) {
        lockedFirefox = pkgs.wrapFirefox pkgs.firefox-unwrapped {
          extraPolicies = {
            WebsiteFilter = {
              Block = [ "<all_urls>" ];
              # file:// keeps PDFs and other local files openable in pdf.js.
              Exceptions = allowlist ++ [ "file:///*" ];
            };

            # Close the obvious escape hatches.
            BlockAboutConfig = true;
            BlockAboutProfiles = true;
            DisableDeveloperTools = true;
            DisablePrivateBrowsing = true;
            DisableFirefoxAccounts = true;
            DisableFirefoxStudies = true;
            DisablePocket = true;
            DisableTelemetry = true;
            DisableProfileImport = true;
            ExtensionSettings."*".installation_mode = "blocked";
            OverrideFirstRunPage = "";
            OverridePostUpdatePage = "";
            DontCheckDefaultBrowser = true;
            Homepage = {
              URL = "https://gatech.instructure.com";
              Locked = true;
              StartPage = "homepage";
            };
          };
        };
      };
    };
}
