{ ... }:
{
  # System-wide text keybindings for macOS. The Cocoa text system reads this file at app
  # launch and applies it to every NSTextView/NSTextField, so it covers Finder, Mail,
  # Notes, Safari, Xcode, System Settings and most native apps at once.
  #
  # Format is an old-style (NeXTSTEP) plist mapping a key sequence to an NSResponder
  # selector. Modifier prefixes: ^ Control, ~ Option, $ Shift, @ Command.
  # \U007F is the Backspace key (DEL); \UF728 is the forward-delete key (NSDeleteFunctionKey).
  #
  # Darwin-only: imported from home-darwin.nix, not from common.nix. On Linux the
  # equivalent already exists per-app (fish binds \cH, nixvim binds <C-BS>/<C-h>).
  flake.homeManagerModules.darwin-keybindings =
    { ... }:
    {
      home.file."Library/KeyBindings/DefaultKeyBinding.dict".text = ''
        {
            /* Ctrl+Backspace -> delete the word before the cursor.
               macOS binds Option+Backspace to this by default and leaves Control free. */
            "^\U007F" = "deleteWordBackward:";

            /* Ctrl+Delete (fn+Backspace on keyboards without a Delete key) -> delete the
               word after the cursor. */
            "^\UF728" = "deleteWordForward:";
        }
      '';
    };
}
