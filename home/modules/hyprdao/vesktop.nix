{ lib, ... }:

let
  palette = import ./palette.nix;

  /*
    Discord's 2025+ Visual Refresh does not get all of its UI colors from
    the older --background-* variables. A large amount of the gray UI is
    produced from the --neutral-N-hsl scale.

    Vencord's own ClientTheme plugin detects those --neutral-N-hsl variables
    and recolors the Visual Refresh by changing their hue/saturation while
    preserving their lightness offsets.

    We do the same thing here, but with a deliberately Hyprdao-specific
    dark scale instead of Discord's gray scale.
  */

  /*
    1..58: light/mid neutral levels, mostly used by text, overlays and
    secondary UI.

    59..69: the actual dark UI surface scale.

    70..100: deepest surfaces, separators and black-adjacent values.
  */
  neutralLightness =
    i:
    if i <= 58 then
      98.0 - ((i - 1) * 1.20)
    else if i <= 69 then
      11.0 - ((i - 59) * 0.59)
    else
      lib.max 1.2 (5.1 - ((i - 69) * 0.09));

  neutralSaturation =
    i:
    if i <= 58 then
      18
    else if i <= 69 then
      14
    else
      12;

  neutralVars = lib.concatStringsSep "\n" (
    map (i: ''
      --neutral-${toString i}-hsl: 212 ${toString (neutralSaturation i)}% ${toString (neutralLightness i)}% !important;
      --neutral-${toString i}: hsl(var(--neutral-${toString i}-hsl) / 1) !important;
    '') (lib.range 1 100)
  );
in
{
  programs.vesktop = {
    enable = true;

    vencord = {
      themes."hyprdao.theme" = ''
               /**
                * Hyprdao Vesktop Theme
                *
                * This theme is intentionally written around Discord's current
                * Visual Refresh design-token system rather than relying only on
                * old Discord class names.
                *
                * Hyprdao palette:
                *   void      ${palette.void}
                *   panel     ${palette.panel}
                *   border      ${palette.border}
                *   seal  ${palette.seal}
                *   accent      ${palette.accent}
                *   bright   ${palette.bright}
                *   ink     ${palette.ink}
                *   mist     ${palette.mist}
                *   muted     ${palette.muted}
                *   deep     ${palette.deep}
                */

               /* ================================================================
                * HYPRDAO PALETTE
                * ================================================================ */

               :root,
               .theme-dark,
               .theme-light {
                 --hyprdao-void: color-mix(in srgb, ${palette.void} 88%, transparent);
        d        --hyprdao-panel: color-mix(in srgb, ${palette.panel} 88%, transparent);
                 --hyprdao-border: ${palette.border};
                 --hyprdao-seal: ${palette.seal};
                 --hyprdao-accent: ${palette.accent};
                 --hyprdao-bright: ${palette.bright};
                 --hyprdao-ink: ${palette.ink};
                 --hyprdao-mist: ${palette.mist};
                 --hyprdao-muted: ${palette.muted};
                 --hyprdao-deep: ${palette.deep};

                 /* Force Discord's Visual Refresh neutral scale away from gray. */
                 ${neutralVars}

                 /* ==============================================================
                  * DISCORD SURFACE TOKENS
                  * ============================================================== */

                 --background-primary: var(--hyprdao-void) !important;
                 --background-secondary: var(--hyprdao-panel) !important;
                 --background-secondary-alt: var(--hyprdao-panel) !important;
                 --background-tertiary: var(--hyprdao-void) !important;
                 --background-floating: var(--hyprdao-panel) !important;

                 --background-base-lowest: var(--hyprdao-void) !important;
                 --background-base-lower: var(--hyprdao-void) !important;
                 --background-base-low: var(--hyprdao-panel) !important;
                 --background-base-tertiary: var(--hyprdao-void) !important;
                 --background-base-secondary: var(--hyprdao-panel) !important;
                 --background-base-primary: var(--hyprdao-void) !important;

                 --bg-base-primary: var(--hyprdao-void) !important;
                 --bg-base-secondary: var(--hyprdao-panel) !important;
                 --bg-base-tertiary: var(--hyprdao-void) !important;

                 --bg-surface-underlay: var(--hyprdao-void) !important;
                 --bg-surface-base: var(--hyprdao-void) !important;
                 --bg-surface-low: var(--hyprdao-void) !important;
                 --bg-surface-lowest: var(--hyprdao-void) !important;
                 --bg-surface-raised: var(--hyprdao-panel) !important;
                 --bg-surface-overlay: var(--hyprdao-panel) !important;
                 --bg-surface-high: var(--hyprdao-panel) !important;
                 --bg-surface-highest: var(--hyprdao-panel) !important;

                 --background-surface-high: var(--hyprdao-panel) !important;
                 --background-surface-highest: var(--hyprdao-panel) !important;

                 --channeltextarea-background: var(--hyprdao-panel) !important;
                 --chat-background: var(--hyprdao-void) !important;
                 --home-background: var(--hyprdao-void) !important;

                 --card-primary-bg: var(--hyprdao-panel) !important;
                 --card-secondary-bg: var(--hyprdao-panel) !important;
                 --card-primary-pressed-bg: var(--hyprdao-seal) !important;
                 --card-secondary-pressed-bg: var(--hyprdao-seal) !important;

                 --deprecated-card-bg: var(--hyprdao-panel) !important;
                 --deprecated-text-input-bg: var(--hyprdao-void) !important;

                 /* ==============================================================
                  * BORDERS
                  * ============================================================== */

                 --border-subtle: var(--hyprdao-border) !important;
                 --border-normal: var(--hyprdao-border) !important;
                 --border-strong: var(--hyprdao-accent) !important;
                 --border-muted: var(--hyprdao-seal) !important;
                 --border-focus: var(--hyprdao-bright) !important;

                 --input-border-default: var(--hyprdao-border) !important;
                 --input-border-hover: var(--hyprdao-accent) !important;
                 --input-border-focus: var(--hyprdao-bright) !important;

                 --chat-border: var(--hyprdao-border) !important;
                 --background-modifier-accent: var(--hyprdao-border) !important;

                 /* ==============================================================
                  * INTERACTIONS
                  * ============================================================== */

                 --background-modifier-hover: color-mix(
                   in srgb,
                   var(--hyprdao-accent) 10%,
                   transparent
                 ) !important;

                 --background-modifier-active: color-mix(
                   in srgb,
                   var(--hyprdao-accent) 17%,
                   transparent
                 ) !important;

                 --background-modifier-selected: color-mix(
                   in srgb,
                   var(--hyprdao-accent) 22%,
                   transparent
                 ) !important;

                 --background-mentioned: color-mix(
                   in srgb,
                   var(--hyprdao-accent) 13%,
                   transparent
                 ) !important;

                 --background-mentioned-hover: color-mix(
                   in srgb,
                   var(--hyprdao-accent) 18%,
                   transparent
                 ) !important;

                 --background-message-hover: color-mix(
                   in srgb,
                   var(--hyprdao-panel) 88%,
                   var(--hyprdao-accent)
                 ) !important;

                 --bg-mod-faint: var(--hyprdao-seal) !important;
                 --bg-mod-subtle: var(--hyprdao-seal) !important;
                 --bg-mod-normal: var(--hyprdao-border) !important;
                 --bg-mod-strong: var(--hyprdao-border) !important;

                 /* ==============================================================
                  * BUTTON / CONTROL TOKENS
                  * ============================================================== */

                 --button-secondary-background: var(--hyprdao-panel) !important;
                 --button-secondary-background-hover: var(--hyprdao-seal) !important;
                 --button-secondary-background-active: var(--hyprdao-border) !important;
                 --button-secondary-text: var(--hyprdao-ink) !important;

                 --control-secondary-background-default: var(--hyprdao-panel) !important;
                 --control-secondary-background-hover: var(--hyprdao-seal) !important;
                 --control-secondary-background-active: var(--hyprdao-border) !important;
                 --control-secondary-background-disabled: var(--hyprdao-void) !important;

                 --control-secondary-border-default: var(--hyprdao-border) !important;
                 --control-secondary-border-hover: var(--hyprdao-accent) !important;
                 --control-secondary-border-active: var(--hyprdao-bright) !important;

                 --control-secondary-text-default: var(--hyprdao-ink) !important;
                 --control-secondary-text-hover: var(--hyprdao-bright) !important;
                 --control-secondary-text-active: var(--hyprdao-ink) !important;

                 --control-primary-background-default: var(--hyprdao-accent) !important;
                 --control-primary-background-hover: var(--hyprdao-bright) !important;
                 --control-primary-background-active: var(--hyprdao-border) !important;

                 --control-primary-border-default: var(--hyprdao-accent) !important;
                 --control-primary-border-hover: var(--hyprdao-bright) !important;
                 --control-primary-border-active: var(--hyprdao-accent) !important;

                 --control-primary-text-default: var(--hyprdao-void) !important;
                 --control-primary-text-hover: var(--hyprdao-void) !important;
                 --control-primary-text-active: var(--hyprdao-ink) !important;

                 --control-critical-primary-background-default: var(--hyprdao-bright) !important;
                 --control-critical-primary-background-hover: var(--hyprdao-accent) !important;
                 --control-critical-primary-text-default: var(--hyprdao-void) !important;

                 --control-connected-background-default: var(--hyprdao-deep) !important;
                 --control-connected-background-hover: var(--hyprdao-seal) !important;

                 --control-icon-only-background-hover: var(--hyprdao-seal) !important;
                 --control-icon-only-background-active: var(--hyprdao-border) !important;
                 --control-icon-only-border-hover: var(--hyprdao-accent) !important;
                 --control-icon-only-border-active: var(--hyprdao-bright) !important;
                 --control-icon-only-icon-default: var(--hyprdao-muted) !important;
                 --control-icon-only-icon-hover: var(--hyprdao-ink) !important;

                 --button-filled-brand-background: var(--hyprdao-accent) !important;
                 --button-filled-brand-background-hover: var(--hyprdao-bright) !important;
                 --button-filled-brand-text: var(--hyprdao-void) !important;

                 /* ==============================================================
                  * BRAND
                  * ============================================================== */

                 --brand-500: var(--hyprdao-accent) !important;
                 --brand-560: var(--hyprdao-bright) !important;
                 --brand-experiment: var(--hyprdao-accent) !important;
                 --control-brand-foreground: var(--hyprdao-accent) !important;
                 --control-brand-foreground-new: var(--hyprdao-accent) !important;
                 --focus-primary: var(--hyprdao-bright) !important;

                 /* ==============================================================
                  * TEXT / ICONS
                  * ============================================================== */

                 --text-default: var(--hyprdao-ink) !important;
                 --text-normal: var(--hyprdao-ink) !important;
                 --text-strong: var(--hyprdao-ink) !important;
                 --text-subtle: var(--hyprdao-muted) !important;
                 --text-muted: var(--hyprdao-muted) !important;
                 --text-link: var(--hyprdao-mist) !important;
                 --text-brand: var(--hyprdao-accent) !important;

                 --header-primary: var(--hyprdao-ink) !important;
                 --header-secondary: var(--hyprdao-muted) !important;

                 --interactive-normal: var(--hyprdao-ink) !important;
                 --interactive-hover: var(--hyprdao-bright) !important;
                 --interactive-active: var(--hyprdao-accent) !important;
                 --interactive-muted: var(--hyprdao-muted) !important;

                 --icon-primary: var(--hyprdao-ink) !important;
                 --icon-secondary: var(--hyprdao-muted) !important;
                 --icon-tertiary: var(--hyprdao-muted) !important;
                 --icon-muted: var(--hyprdao-muted) !important;
                 --icon-brand: var(--hyprdao-accent) !important;

                 --channels-default: var(--hyprdao-muted) !important;
                 --channel-icon: var(--hyprdao-muted) !important;

                 /* ==============================================================
                  * RADIUS
                  *
                  * Discord's newest UI has hard-coded radii in some components,
                  * so variables alone are not enough. Explicit selectors below
                  * finish the square/clean Hyprdao look.
                  * ============================================================== */

                 --radius-xxs: 0px !important;
                 --radius-xs: 0px !important;
                 --radius-sm: 0px !important;
                 --radius-md: 0px !important;
                 --radius-lg: 0px !important;
                 --radius-xl: 0px !important;
                 --radius-primary: 0px !important;
                 --radius-secondary: 0px !important;
               }

               /* ================================================================
                * HARD RESET OF DISCORD VISUAL-REFRESH GRAY SURFACES
                * ================================================================ */

               body,
               #app-mount,
               [class*="appMount"],
               [class*="app_"],
               [class*="base_"],
               [class*="bg_"] {
                 background: var(--hyprdao-void) !important;
                 color: var(--hyprdao-ink) !important;
               }

               [class*="guilds"] {
                 background: var(--hyprdao-void) !important;
                 border-right: 1px solid var(--hyprdao-border) !important;
               }

               [class*="sidebar"] {
                 background: var(--hyprdao-panel) !important;
                 border-right: 1px solid var(--hyprdao-border) !important;
               }

               [class*="contentRegion"],
               [class*="contentRegionScroller"],
               [class*="chatContent"],
               [class*="chat"] {
                 background: var(--hyprdao-void) !important;
               }

               [class*="membersWrap"],
               [class*="members"] {
                 background: var(--hyprdao-panel) !important;
               }

               [class*="panels"] {
                 background: var(--hyprdao-panel) !important;
                 border-top: 1px solid var(--hyprdao-border) !important;
                 border-radius: 0 !important;
               }

               /* ================================================================
                * FRIENDS / HOME
                * ================================================================ */

               [class*="tabBody"],
               [class*="peopleColumn"],
               [class*="peopleList"],
               [class*="nowPlayingColumn"],
               [class*="friendsTable"] {
                 background: var(--hyprdao-void) !important;
               }

               [class*="tabBar"] {
                 background: var(--hyprdao-panel) !important;
                 border-bottom: 1px solid var(--hyprdao-border) !important;
                 border-radius: 0 !important;
               }

               [class*="tabBar"] [class*="item"] {
                 background: transparent !important;
                 color: var(--hyprdao-muted) !important;
                 border-radius: 0 !important;
                 box-shadow: none !important;
               }

               [class*="tabBar"] [class*="item"]:hover {
                 background: var(--hyprdao-seal) !important;
                 color: var(--hyprdao-ink) !important;
                 border-radius: 0 !important;
               }

               [class*="tabBar"] [class*="item"][class*="selected"],
               [class*="tabBar"] [class*="item"][class*="active"],
               [role="tab"][aria-selected="true"] {
                 background: var(--hyprdao-seal) !important;
                 color: var(--hyprdao-ink) !important;
                 border-radius: 0 !important;
                 border-bottom: 2px solid var(--hyprdao-accent) !important;
                 box-shadow: none !important;
               }

               /* The "Online" / "Add Friend" style controls visible in Home. */
               [class*="friend"] button,
               [class*="friends"] button,
               [class*="people"] button {
                 border-radius: 0 !important;
               }

               [class*="friends"] [class*="selected"],
               [class*="friends"] [class*="active"] {
                 border-radius: 0 !important;
                 background: var(--hyprdao-seal) !important;
               }

               /* ================================================================
                * ACTIVE NOW CARDS
                * ================================================================ */

               [class*="nowPlayingColumn"] [class*="item"],
               [class*="nowPlayingColumn"] [class*="card"],
               [class*="nowPlayingColumn"] [class*="container"],
               [class*="activeNow"],
               [class*="activity"] {
                 background: var(--hyprdao-panel) !important;
                 border-color: var(--hyprdao-border) !important;
                 border-radius: 0 !important;
                 box-shadow: none !important;
               }

               /* ================================================================
                * SEARCH
                * ================================================================ */

               [class*="searchBar"],
               [class*="searchBox"],
               [class*="searchPage"],
               [class*="searchResult"] {
                 background: var(--hyprdao-void) !important;
                 border: 1px solid var(--hyprdao-border) !important;
                 border-radius: 0 !important;
                 box-shadow: none !important;
               }

               [class*="searchBar"]:focus-within,
               [class*="searchBox"]:focus-within {
                 border-color: var(--hyprdao-accent) !important;
                 box-shadow: 0 0 0 1px var(--hyprdao-accent) !important;
               }

               /* ================================================================
                * INPUTS / COMPOSER
                * ================================================================ */

               input,
               textarea,
               [role="textbox"] {
                 background: var(--hyprdao-void) !important;
                 color: var(--hyprdao-ink) !important;
                 border-color: var(--hyprdao-border) !important;
                 border-radius: 0 !important;
                 box-shadow: none !important;
               }

               input:focus,
               textarea:focus,
               [role="textbox"]:focus {
                 border-color: var(--hyprdao-accent) !important;
                 outline: none !important;
               }

               input::placeholder,
               textarea::placeholder {
                 color: var(--hyprdao-muted) !important;
               }

               [class*="channelTextArea"],
               [class*="scrollableContainer"] {
                 background: var(--hyprdao-panel) !important;
                 border-color: var(--hyprdao-border) !important;
                 border-radius: 0 !important;
                 box-shadow: none !important;
               }

               [class*="channelTextArea"]:focus-within {
                 border-color: var(--hyprdao-accent) !important;
               }

               /* ================================================================
                * BUTTONS
                * ================================================================ */

               button,
               [role="button"] {
                 border-radius: 0 !important;
                 box-shadow: none !important;
               }

               button[class*="lookFilled"][class*="colorBrand"],
               button[class*="lookFilled"][class*="colorPrimary"],
               [class*="button"][class*="brand"] {
                 background: var(--hyprdao-accent) !important;
                 border: 1px solid var(--hyprdao-accent) !important;
                 color: var(--hyprdao-void) !important;
                 border-radius: 0 !important;
                 box-shadow: none !important;
               }

               button[class*="lookFilled"][class*="colorBrand"]:hover,
               button[class*="lookFilled"][class*="colorPrimary"]:hover,
               [class*="button"][class*="brand"]:hover {
                 background: var(--hyprdao-bright) !important;
                 border-color: var(--hyprdao-bright) !important;
               }

               /* Any generic secondary button which still receives Discord gray. */
               button[class*="colorSecondary"],
               button[class*="colorGrey"],
               button[class*="colorGray"] {
                 background: var(--hyprdao-panel) !important;
                 color: var(--hyprdao-ink) !important;
                 border: 1px solid var(--hyprdao-border) !important;
                 border-radius: 0 !important;
               }

               button[class*="colorSecondary"]:hover,
               button[class*="colorGrey"]:hover,
               button[class*="colorGray"]:hover {
                 background: var(--hyprdao-seal) !important;
                 border-color: var(--hyprdao-accent) !important;
               }

               /* ================================================================
                * CHANNELS / SERVER RAIL
                * ================================================================ */

               [class*="containerDefault"],
               [class*="wrapperDefault"],
               [class*="wrapperHovered"],
               [class*="wrapperSelected"],
               [class*="modeSelected"] {
                 border-radius: 0 !important;
               }

               [class*="modeSelected"] {
                 background: var(--hyprdao-seal) !important;
                 border-left: 2px solid var(--hyprdao-accent) !important;
               }

               [class*="modeSelected"] [class*="name"],
               [class*="modeSelected"] [class*="icon"] {
                 color: var(--hyprdao-ink) !important;
               }

               [class*="modeUnread"] [class*="name"] {
                 color: var(--hyprdao-mist) !important;
               }

               [class*="listItem"] [class*="wrapper"]:hover {
                 background: var(--hyprdao-seal) !important;
                 border-radius: 0 !important;
               }

               /* ================================================================
                * MESSAGES
                * ================================================================ */

               [class*="messageList"] {
                 background: var(--hyprdao-void) !important;
               }

               [class*="message"]:hover {
                 background: color-mix(
                   in srgb,
                   var(--hyprdao-panel) 88%,
                   var(--hyprdao-accent)
                 ) !important;
               }

               [class*="message"] [class*="username"] {
                 color: var(--hyprdao-mist) !important;
               }

               [class*="timestamp"] {
                 color: var(--hyprdao-muted) !important;
               }

               /* ================================================================
                * EMBEDS / YOUTUBE / LINK PREVIEWS
                * ================================================================ */

               [class*="embed"],
               [class*="embedWrapper"],
               [class*="embedInner"],
               [class*="attachment"],
               [class*="wrapper"][class*="embed"],
               [class*="cardPrimary"],
               [class*="cardSecondary"],
               [class*="card"] {
                 background: var(--hyprdao-panel) !important;
                 border-color: var(--hyprdao-border) !important;
                 border-radius: 0 !important;
                 box-shadow: none !important;
               }

               [class*="embed"] [class*="title"] {
                 background: transparent !important;
                 border: 0 !important;
               }

               [class*="embed"] a {
                 color: var(--hyprdao-mist) !important;
               }

               /* ================================================================
                * POPOUTS / MENUS / MODALS
                * ================================================================ */

               [role="menu"],
               [role="dialog"],
               [role="tooltip"],
               [class*="popout"],
               [class*="contextMenu"],
               [class*="menu"] {
                 background: var(--hyprdao-panel) !important;
                 color: var(--hyprdao-ink) !important;
                 border: 1px solid var(--hyprdao-border) !important;
                 border-radius: 0 !important;
                 box-shadow: 0 10px 24px rgb(0 0 0 / 45%) !important;
               }

               [role="menuitem"],
               [class*="menuItem"] {
                 border-radius: 0 !important;
                 color: var(--hyprdao-ink) !important;
               }

               [role="menuitem"]:hover,
               [class*="menuItem"]:hover {
                 background: var(--hyprdao-seal) !important;
                 color: var(--hyprdao-ink) !important;
               }

               /* ================================================================
                * USER / PROFILE CARDS
                * ================================================================ */

               [class*="userPopout"],
               [class*="profilePopout"],
               [class*="profilePanel"],
               [class*="userProfileModal"] {
                 background: var(--hyprdao-panel) !important;
                 border: 1px solid var(--hyprdao-border) !important;
                 border-radius: 0 !important;
                 box-shadow: none !important;
               }

               /* Avatars remain circular by design. */
               [class*="avatar"],
               img[class*="avatar"],
               [class*="avatarDecoration"] {
                 border-radius: 50% !important;
               }

               /* ================================================================
                * VENCORD
                * ================================================================ */

               [class*="vc-"],
               [class*="vc_"] {
                 --brand-experiment: var(--hyprdao-accent) !important;
                 --text-brand: var(--hyprdao-accent) !important;
                 --text-link: var(--hyprdao-mist) !important;
               }

               .vc-btn-base,
               .vc-btn-primary,
               .vc-btn-secondary,
               .vc-text-btn-base {
                 border-radius: 0 !important;
                 box-shadow: none !important;
               }

               /* ================================================================
                * TEXT / LINKS / MISC
                * ================================================================ */

               a {
                 color: var(--hyprdao-mist) !important;
               }

               a:hover {
                 color: var(--hyprdao-bright) !important;
               }

               ::selection {
                 background: var(--hyprdao-accent) !important;
                 color: var(--hyprdao-void) !important;
               }

               /* Discord frequently uses these as generic gray separators. */
               hr,
               [class*="divider"],
               [class*="separator"] {
                 border-color: var(--hyprdao-border) !important;
               }

               /* Flat Hyprdao scrollbar */
               ::-webkit-scrollbar {
                 width: 8px !important;
                 height: 8px !important;
               }

               ::-webkit-scrollbar-track {
                 background: var(--hyprdao-void) !important;
               }

               ::-webkit-scrollbar-thumb {
                 background: var(--hyprdao-border) !important;
                 border: 2px solid var(--hyprdao-void) !important;
                 border-radius: 0 !important;
               }

               ::-webkit-scrollbar-thumb:hover {
                 background: var(--hyprdao-accent) !important;
               }
      '';

      settings = {
        useQuickCss = true;
        transparent = true;
        enabledThemes = [ "hyprdao.theme.css" ];
      };
    };
  };
}
