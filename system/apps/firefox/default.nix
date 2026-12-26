{
  config,
  lib,
  pkgs,
  ...
}:
let
  user = config.my.user.name;

  mkExt = slug: {
    installation_mode = "force_installed";
    install_url = "https://addons.mozilla.org/en-US/firefox/downloads/latest/${slug}/latest.xpi";
  };

  extensions = {
    "uBlock0@raymondhill.net" = "ublock-origin";
    "addon@darkreader.org" = "darkreader";
    "gdpr@cavi.au.dk" = "consent-o-matic";
    "sponsorBlocker@ajay.app" = "sponsorblock";
    "redirector@einaregilsson.com" = "redirector";
    "jid0-3GUEt1r69sQNSrca5p8kx9Ezc3U@jetpack" = "terms-of-service-didnt-read";
    "{6d85dea2-0fb4-4de3-9f8c-264bce9a2296}" = "link-cleaner";
    "{762f9885-5a13-4abd-9c77-433dcd38b8fd}" = "return-youtube-dislikes";
    "{a4c4eda4-fb84-4a84-b4a1-f7c1cbf2a1ad}" = "refined-github-";
    "{c2c003ee-bd69-42a2-b0e9-6f34222cb046}" = "auto-tab-discard";
    "{cb31ec5d-c49a-4e5a-b240-16c767444f62}" = "indie-wiki-buddy";
    "tridactyl.vim@cmcaine.co.uk" = "tridactyl.vim%40cmcaine.co.uk";
    "{eb8c4a94-e603-49ef-8e81-73d3c4cc04ff}" = "gruvbox-dark-theme";
  };

  profilesIni = pkgs.writeText "firefox-profiles.ini" ''
    [General]
    StartWithLastProfile=1
    Version=2

    [Profile0]
    Name=${user}
    IsRelative=1
    Path=${user}
    Default=1
  '';
in
{
  # Primary browser (originally adapted from https://github.com/llakala/nixos)
  programs.firefox = {
    enable = true;

    preferencesStatus = "default";
    preferences = {
      "services.sync.declinedEngines" = "";
      "sidebar.verticalTabs" = true;
      "sidebar.main.tools" = "";
      "privacy.globalprivacycontrol.enabled" = true;
      "media.eme.enabled" = true;
      "browser.aboutConfig.showWarning" = false;
      "browser.warnOnQuitShortcut" = false;
      "browser.link.open_newwindow.override.external" = 7;
      "media.webspeech.synth.dont_notify_on_error" = true;
      "browser.urlbar.suggest.calculator" = true;
      "browser.urlbar.unitConversion.enabled" = true;
      "browser.urlbar.trimHttps" = true;
      "browser.urlbar.suggest.searches" = true;
      "browser.toolbars.bookmarks.visibility" = "never";
      "services.sync.engine.tabs" = false;
      "media.ffmpeg.vaapi.enabled" = true;
      "layers.acceleration.force-enabled" = true;
      "gfx.webrender.all" = true;
      "browser.in-content.dark-mode" = true;
      "ui.systemUsesDarkTheme" = true;
      "widget.use-xdg-desktop-portal.file-picker" = 1;
      "extensions.autoDisableScopes" = 0;
      "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
    };

    policies = {
      DontCheckDefaultBrowser = true;
      DisableFirefoxScreenshots = true;
      DisableFirefoxStudies = true;
      DisableTelemetry = true;
      DisplayBookmarksToolbar = "never";
      DisplayMenuBar = "never";
      OverrideFirstRunPage = "";
      HardwareAcceleration = true;
      TranslateEnabled = true;
      PromptForDownloadLocation = false;
      PictureInPicture.Enabled = false;
      GenerativeAI.Enabled = false;

      UserMessaging = {
        SkipOnboarding = true;
        UrlbarInterventions = false;
      };

      FirefoxSuggest = {
        ImproveSuggest = false;
        SponsoredSuggestions = false;
        WebSuggestions = false;
      };

      EnableTrackingProtection = {
        Value = true;
        Cryptomining = true;
        Fingerprinting = true;
        EmailTracking = true;
      };

      FirefoxHome = {
        Search = true;
        TopSites = false;
        SponsoredTopSites = false;
        Highlights = false;
        Pocket = false;
        SponsoredPocket = false;
        Stories = false;
        SponsoredStories = false;
        Snippets = false;
      };

      ExtensionSettings = {
        "*".installation_mode = "blocked";
      }
      // lib.mapAttrs (_: mkExt) extensions;

      SearchEngines = {
        Default = "Google (udm14)";
        Remove = [
          "DuckDuckGo"
          "Bing"
          "eBay"
          "Amazon.com"
          "Wikipedia (en)"
          "Google"
          "Perplexity"
        ];
        Add = [
          {
            Name = "Google (udm14)";
            IconURL = "https://www.google.com/favicon.ico";
            URLTemplate = "https://www.google.com/search?q={searchTerms}&udm=14";
          }
          {
            Name = "Noogle";
            Alias = "@ng";
            IconURL = "https://noogle.dev/favicon.png";
            URLTemplate = "https://noogle.dev/q?term={searchTerms}";
          }
          {
            Name = "Nixpkgs";
            Alias = "@npkgs";
            URLTemplate = "https://github.com/search?type=code&q=repo:NixOS/nixpkgs+lang:nix+{searchTerms}";
          }
          {
            Name = "NixOS Options";
            Alias = "@on";
            URLTemplate = "https://search.nixos.org/options?channel=unstable&from=0&size=100&sort=alpha_asc&query={searchTerms}";
          }
          {
            Name = "GitHub Search";
            Alias = "@gh";
            IconURL = "https://github.com/favicon.ico";
            URLTemplate = "https://github.com/search?type=code&q=NOT+is:fork+{searchTerms}";
          }
          {
            Name = "GitHub Search Nix";
            Alias = "@gn";
            IconURL = "https://github.com/favicon.ico";
            URLTemplate = "https://github.com/search?type=code&q=lang:nix+NOT+is:fork+{searchTerms}";
          }
          {
            Name = "GitHub Search Fish";
            Alias = "@gf";
            IconURL = "https://fishshell.com/favicon.ico";
            URLTemplate = "https://github.com/search?type=code&q=lang:fish+NOT+is:fork+{searchTerms}";
          }
          {
            Name = "GitHub Search Lua";
            Alias = "@gl";
            IconURL = "https://github.com/favicon.ico";
            URLTemplate = "https://github.com/search?type=code&q=lang:lua+NOT+is:fork+{searchTerms}";
          }
          {
            Name = "GitHub Search Gleam";
            Alias = "@gg";
            IconURL = "https://github.com/favicon.ico";
            URLTemplate = "https://github.com/search?type=code&q=lang:gleam+NOT+is:fork+{searchTerms}";
          }
          {
            Name = "GitHub Search Typst";
            Alias = "@gt";
            IconURL = "https://github.com/favicon.ico";
            URLTemplate = "https://github.com/search?type=code&q=lang:typst+NOT+is:fork+{searchTerms}";
          }
        ];
      };
    };
  };

  hjem.users.${user}.files = {
    ".mozilla/firefox/${user}/chrome/userChrome.css".source = ./userChrome.css;
    ".mozilla/firefox/${user}/bookmarks.html".source = ./bookmarks.html;
  };

  # Seed profiles.ini ONLY when absent (tmpfiles 'C' skips existing files without
  # backing up or replacing them, unlike hjem's smfh clobber = false which still renames
  # existing files to .backup-* and replaces them — protecting existing profiles).
  systemd.user.tmpfiles.users.${user}.rules = [
    "d %h/.mozilla/firefox 0755 - - -"
    "C %h/.mozilla/firefox/profiles.ini 0644 - - - ${profilesIni}"
  ];
}
