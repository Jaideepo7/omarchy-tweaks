-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding by unbinding it first, then binding the key again.
-- This example changes SUPER+SPACE from the launcher to the Omarchy root menu.
-- hl.unbind("SUPER + SPACE")
-- o.bind("SUPER + SPACE", "Omarchy menu", "omarchy-menu toggle root")

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

-- Proportional floating-window resize; unshifted Omarchy bindings stay default.
hl.unbind("SUPER + SHIFT + code:21")
o.bind("SUPER + SHIFT + code:21", "Grow floating window proportionally", os.getenv("HOME") .. "/.local/bin/omarchy-proportional-grow")
hl.unbind("SUPER + SHIFT + code:20")
o.bind("SUPER + SHIFT + code:20", "Shrink floating window proportionally", os.getenv("HOME") .. "/.local/bin/omarchy-proportional-grow --shrink")

-- Screenshot shortcut (overrides Google Maps).
hl.unbind("SUPER + SHIFT + S")
o.bind("SUPER + SHIFT + S", "Screenshot", "omarchy-capture-screenshot")

-- App launchers (overrides Omawrite on W and ChatGPT on A).
hl.unbind("SUPER + SHIFT + W")
o.bind("SUPER + SHIFT + W", "WhatsApp", { webapp = "https://web.whatsapp.com/", focus = true })
o.bind("SUPER + H", "Hermes", "uwsm-app -- hermes-desktop")
hl.unbind("SUPER + SHIFT + A")
o.bind("SUPER + SHIFT + A", "Claude", { webapp = "https://claude.ai", focus = true })
o.rebind("SUPER + SHIFT + Q", "Spotifast", "uwsm-app -- spotifast")
o.bind("SUPER + SHIFT + Z", "Discord", { webapp = "https://discord.com/channels/@me", focus = true })
o.rebind("SUPER + M", "Google Messages", { webapp = "https://messages.google.com/web/conversations", focus = true })

-- File manager: Strata instead of Nautilus.
hl.unbind("SUPER + SHIFT + F")
o.bind("SUPER + SHIFT + F", "File manager", "uwsm-app -- " .. os.getenv("HOME") .. "/.local/bin/strata")
hl.unbind("SUPER + ALT + SHIFT + F")
o.bind("SUPER + ALT + SHIFT + F", "File manager (cwd)", [[bash -c 'uwsm-app -- "$HOME/.local/bin/strata" "$(omarchy-cmd-terminal-cwd)"']])

-- Omawrite on SUPER+N
o.bind("SUPER + N", "Omawrite", { launch = "omawrite" })

-- Universal copy/paste that also works in Zed's integrated terminal.
-- Zed isn't tagged as a terminal, so Omarchy sends CTRL+C/V, which the Zed
-- terminal treats as SIGINT / literal ^V. For Zed, send CTRL+Insert /
-- SHIFT+Insert instead (bound to copy/paste in ~/.config/zed/keymap.json).
local function zed_send_once(mods, key)
  hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
  hl.timer(function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
  end, { timeout = 50, type = "oneshot" })
end

local function zed_aware_clipboard(zed_mods, zed_key, default_mods, default_key, term_mods, term_key)
  return function()
    local w = hl.get_active_window()
    if w and w.class == "dev.zed.Zed" then
      return zed_send_once(zed_mods, zed_key)
    end
    for _, tag in ipairs((w and w.tags) or {}) do
      if tag:gsub("%*$", "") == "terminal" then
        return zed_send_once(term_mods, term_key)
      end
    end
    zed_send_once(default_mods, default_key)
  end
end

hl.unbind("SUPER + C")
o.bind("SUPER + C", "Universal copy", zed_aware_clipboard("CTRL", "Insert", "CTRL", "C", "CTRL SHIFT", "C"))
hl.unbind("SUPER + V")
o.bind("SUPER + V", "Universal paste", zed_aware_clipboard("SHIFT", "Insert", "CTRL", "V", "CTRL SHIFT", "V"))
