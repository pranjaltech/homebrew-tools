cask "scribe@beta" do
  version "0.44.0-rc.1"
  sha256 "f7589399b4d53c387cf39285e635385b2c9d5610dcd84cea42e82f7350a9d475"

  url "https://github.com/pranjaltech/homebrew-tools/releases/download/scribe-v#{version}/Scribe-#{version}-aarch64.dmg"
  name "Scribe Beta"
  desc "Turn videos, web pages and X posts into readable articles"
  homepage "https://github.com/pranjaltech/scribe"

  # Scribe updates itself with Sparkle (docs/updates.md), so `brew upgrade`
  # leaves an installed copy alone; `brew upgrade --greedy` still updates it.
  auto_updates true

  # yt-dlp merges video and audio with ffmpeg, and the backend extracts audio
  # and frames with it (docs/footprint.md says why it stays). PDF export
  # prints with the system's WebKit, so no PDF libraries are needed.
  depends_on formula: "ffmpeg"
  depends_on macos: :sonoma
  depends_on arch: :arm64

  app "Scribe.app"

  # The `scribe` command (docs/cli.md). The link points into the app, so it
  # follows Sparkle's updates.
  binary "#{appdir}/Scribe.app/Contents/MacOS/scribe"

  # Quit the app before uninstalling.
  #
  # The script removes the link that Scribe ▸ Install Command Line Tool… makes
  # in /usr/local/bin, and only when it points at this app's command: a file,
  # or a link to anything else, is another program's. The menu item's usual
  # place, /opt/homebrew/bin, is the binary stanza's link above.
  uninstall quit:   "com.scribe.app",
            script: {
              executable: "/bin/sh",
              args:       ["-c", 'link=/usr/local/bin/scribe; [ "$(/usr/bin/readlink "$link")" = "$1" ] && /bin/rm -f "$link"; exit 0', "sh", "#{appdir}/Scribe.app/Contents/MacOS/scribe"],
            }

  # Clean uninstall. Application Support holds settings, state files, X tokens
  # and the provisioned Python runtime; Caches holds the working folder
  # (downloaded videos while a job runs), uv's and yt-dlp's caches and WebKit's
  # HTTP cache. docs/storage.md lists every path the app writes.
  zap trash: [
    "~/Library/Application Support/com.scribe.app",
    # Also holds Sparkle's update downloads (org.sparkle-project.Sparkle).
    "~/Library/Caches/com.scribe.app",
    "~/Library/Logs/Scribe",
    "~/Library/WebKit/com.scribe.app",
    "~/Library/HTTPStorages/com.scribe.app",
    "~/Library/Preferences/com.scribe.app.plist",
    "~/Library/Saved Application State/com.scribe.app.savedState",
    # Left by "Remove All Scribe Data…" when its after-exit delete is stopped (a logout).
    "~/Library/Caches/com.scribe.app.removing-*",
    "~/Library/WebKit/com.scribe.app.removing-*",
    "~/Library/HTTPStorages/com.scribe.app.removing-*",
    "~/Library/Preferences/com.scribe.app.plist.removing-*",
    "~/Library/Saved Application State/com.scribe.app.savedState.removing-*",
    "~/Library/Logs/Scribe.removing-*",
    # Sandbox container for the bundled "Send to Scribe" Safari app-extension.
    "~/Library/Containers/com.scribe.app.Extension",
    "~/Library/Application Scripts/com.scribe.app.Extension",
    # Where versions before 0.26.0 kept everything: the runtime and settings
    # in ~/.scribe, the working folder in $TMPDIR/Scribe. The app migrates
    # them on first launch; these catch an install that never got that far.
    # A working folder the user picked in Settings is theirs and is not removed.
    "~/.scribe",
    "/private/var/folders/*/*/T/Scribe",
    # Copies of browser cookies for yt-dlp; normally deleted after each
    # download, left behind only if the backend was killed mid-download.
    "/private/var/folders/*/*/T/scribe-cookies-*.txt",
    # WebKit and Metal scratch for the app's webview and its helper processes.
    "/private/var/folders/*/*/C/com.scribe.app",
    "/private/var/folders/*/*/T/com.scribe.app",
    "/private/var/folders/*/*/*/com.apple.WebKit.*+com.scribe.app",
  ]

  caveats <<~EOS
    This also installs the `scribe` command. Run `scribe login` to use it.

    The first launch, and the first launch after each update, sets Scribe
    up: about a minute or two, online.

    If Scribe ever won’t start, choose Help ▸ Troubleshooting ▸ Reinstall
    Scribe’s Helper… (also in the menu-bar icon’s Troubleshooting menu). To
    remove everything Scribe keeps on this Mac, choose Remove All Scribe
    Data… there, or run `brew uninstall --zap scribe`.
  EOS
end
