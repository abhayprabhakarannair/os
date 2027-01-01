{ osConfig, theme, ... }: {
  programs.librewolf = {
    enable = true;

    # 1Password
    policies.ExtensionSettings."{d634138d-c276-4fc8-924b-40a0ea21d284}" = {
      install_url = "https://addons.mozilla.org/firefox/downloads/latest/{d634138d-c276-4fc8-924b-40a0ea21d284}/latest.xpi";
      installation_mode = "normal_installed";
    };

    profiles.Personal = {
      userChrome = theme.render ./userChrome.css.in;

      settings = {
        "sidebar.verticalTabs" = true;
        "sidebar.visibility" = "expand-on-hover";
        "sidebar.main.tools" = "history,passwords,bookmarks,syncedtabs";
        "general.autoScroll" = true;

        "identity.fxaccounts.enabled" = true;
        "identity.fxaccounts.account.device.name" = osConfig.networking.hostName;
        "privacy.clearOnShutdown_v2.cookiesAndStorage" = false;
        "privacy.clearOnShutdown_v2.formdata" = true;

        # DRM
        "media.eme.enabled" = true;
        "media.gmp-widevinecdm.enabled" = true;
        "media.gmp-manager.updateEnabled" = true;

        # Keeps the 1Password QR code readable
        "privacy.resistFingerprinting.exemptedDomains" = "*.1password.com";
      };
    };
  };
}
