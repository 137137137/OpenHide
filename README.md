<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/wordmark-dark.svg">
  <img src="docs/wordmark.svg" alt="OpenHide" width="360">
</picture>

<p>Hide My Email from your menu bar. Free and open source.</p>

[![license](https://img.shields.io/github/license/137137137/OpenHide.svg)](LICENSE)
[![platform](https://img.shields.io/badge/macOS-14%2B-blue.svg?style=flat)](#build-from-source)

<br/>

<img src="docs/new-address.png" alt="A new Hide My Email address, copied, with an optional field to name it" width="420"/>

</div>

Signing up somewhere? Open the menu, choose New Address, and a new Hide My Email address is on your clipboard. No System Settings.

## What you can do with it

- Create an address in one click. It's copied straight away, and you can name it after the site if you like.
- Your latest addresses are in the menu. Choose one to copy it.
- Search every address by site or address.
- Rename, deactivate, reactivate, and delete from the right-click menu in search.
- Open at login.

## Build from source

There's no download yet. You need Xcode 16 or later and macOS 14 or later.

```sh
git clone https://github.com/137137137/OpenHide.git
cd OpenHide
xcodebuild -project OpenHide.xcodeproj -scheme OpenHide -configuration Release CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= build
```

Or open `OpenHide.xcodeproj` in Xcode, pick your team under Signing, and press Run.

## Good to know

**Do I need iCloud+?** Yes. Hide My Email is part of iCloud+ and Apple One.

**Does OpenHide see my password?** No. You sign in on Apple's own iCloud page. OpenHide keeps only the session, in your Keychain.

**Can I sign in with a passkey?** Not yet. macOS only allows passkeys in browsers, so use your password and code.

**Does it send data anywhere?** Only to `icloud.com`. No analytics, no accounts. The app is sandboxed.

**Is this official?** No. Apple has no public interface for Hide My Email, so OpenHide uses the one the iCloud website uses. Apple can change it at any time. OpenHide is not affiliated with Apple.

## Keyboard

With the menu open:

| Key | What it does |
| :-- | :-- |
| `⌘N` | New address |
| `⌘F` | Search addresses |
| `⌘,` | Settings |
| `⌘Q` | Quit |

## Contributing

Bug reports and pull requests are welcome. For bigger changes, open an issue first.

To report a security problem, follow the [security policy](SECURITY.md).

## License

[MIT](LICENSE). Hide My Email, iCloud, and Apple One are trademarks of Apple Inc.
