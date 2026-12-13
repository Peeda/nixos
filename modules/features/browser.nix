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

      # uBlock Origin, pinned and fetched into the store, so it installs offline and the
      # allowlist doesn't need addons.mozilla.org. To update: bump the version and replace the
      # hash with the one nix reports. It ships with its default filter lists bundled.
      ublockVersion = "1.77.4";
      ublock = pkgs.fetchurl {
        url = "https://github.com/gorhill/uBlock/releases/download/${ublockVersion}/uBlock0_${ublockVersion}.firefox.signed.xpi";
        hash = "sha256-X/1SuGPVoCpjlCPpAlL3p/iGbFWZ42CXD00fad/Et0o=";
      };
    in
    {
      packages = lib.optionalAttrs (lib.hasSuffix "-linux" system) {
        lockedFirefox = pkgs.wrapFirefox pkgs.firefox-unwrapped {
          extraPolicies = {
            WebsiteFilter = {
              Block = [ "<all_urls>" ];
              # HTTPS-only mode loads a typed "arxiv.org" as http:// and upgrades it, but the
              # filter sees the http:// URL first, so every https entry gets an http twin.
              # file:// keeps PDFs and other local files openable in pdf.js.
              Exceptions =
                allowlist
                ++ map (lib.replaceStrings [ "https://" ] [ "http://" ]) (
                  lib.filter (lib.hasPrefix "https://") allowlist
                )
                ++ [ "file:///*" ];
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
            ExtensionSettings = {
              "*".installation_mode = "blocked";
              "uBlock0@raymondhill.net" = {
                installation_mode = "force_installed";
                install_url = "file://${ublock}";
                private_browsing = true;
              };
            };

            # Hardening. The profile is wiped every boot anyway; these cover the live session.
            HttpsOnlyMode = "force_enabled"; # localhost / 127.0.0.1 are exempt
            EnableTrackingProtection = {
              Value = true;
              Locked = true;
              Cryptomining = true;
              Fingerprinting = true;
              EmailTracking = true;
            };
            Cookies = {
              Behavior = "reject-tracker-and-partition-foreign";
              Locked = true;
            };
            PasswordManagerEnabled = false;
            OfferToSaveLogins = false;
            AutofillAddressEnabled = false;
            AutofillCreditCardEnabled = false;
            DisableFormHistory = true;
            NetworkPrediction = false;
            SearchSuggestEnabled = false;
            FirefoxSuggest = {
              WebSuggestions = false;
              SponsoredSuggestions = false;
              ImproveSuggest = false;
              Locked = true;
            };
            FirefoxHome = {
              SponsoredTopSites = false;
              SponsoredPocket = false;
              Locked = true;
            };
            UserMessaging = {
              ExtensionRecommendations = false;
              FeatureRecommendations = false;
              SkipOnboarding = true;
              MoreFromMozilla = false;
              Locked = true;
            };
            DisableFeedbackCommands = true;
            NewTabPage = false; # blank new tabs instead of Firefox Home

            # Dark mode. The default theme follows the system, so tell Firefox the system is dark
            # even where nothing else does (e.g. `nix run` on another machine). The tab bar is
            # drawn with GTK, which features/desktop/desktop.nix sets to dark. Pages get
            # prefers-color-scheme: dark (0 = dark), and pdf.js follows that.
            Preferences = {
              "ui.systemUsesDarkTheme" = {
                Value = 1;
                Status = "locked";
              };
              "layout.css.prefers-color-scheme.content-override" = {
                Value = 0;
                Status = "locked";
              };
            };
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
