# gmezo-ux Homebrew tap

```sh
brew tap gmezo-ux/tap
brew trust gmezo-ux/tap          # Homebrew asks you to trust third-party taps once
brew install --cask netbirdwatcher
```

| Cask | Description |
|------|-------------|
| [netbirdwatcher](https://github.com/gmezo-ux/netbirdwatcher) | Unofficial tray app that reminds you before your NetBird VPN session expires |

NetbirdWatcher is not yet signed with an Apple Developer ID. 

**First launch (unsigned build):** macOS shows a "could not verify" warning, even when you just run
`netbirdwatcher` in Terminal. Click **Done** (**not** *Move to Trash*), then go to
**System Settings → Privacy & Security** and click **Open Anyway**. You only need to do this once.
