<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/logo-dark.svg">
  <img src="docs/logo.svg" alt="OpenHide" width="340">
</picture>

<p>Hide My Email from your menu bar. Free and open source.</p>

[![license](https://img.shields.io/github/license/137137137/OpenHide.svg)](LICENSE)
[![platform](https://img.shields.io/badge/macOS-14%2B-blue.svg?style=flat)](#build-from-source)
[![swift](https://img.shields.io/badge/Swift-6-orange.svg?style=flat)](#build-from-source)

<br/>

<img src="docs/list.png" alt="The OpenHide panel listing Hide My Email addresses with a search field" width="340"/>
&nbsp;&nbsp;
<img src="docs/create.png" alt="Creating a new Hide My Email address with a label in OpenHide" width="340"/>

</div>

OpenHide puts your iCloud Hide My Email addresses one click away. Make a new address, give it a name, and it's on your clipboard, without opening System Settings and clicking through four screens.

## What you can do with it

- Create a new address with ⌘N, name it, and press Return. It's copied the moment it's made.
- Search every address by label or by the address itself, as you type.
- Click any address to copy it.
- Rename, deactivate, reactivate, and delete addresses.
- Open at login, so it's always there.

## Build from source

There's no download yet. You need Xcode 16 or later and macOS 14 or later.

```sh
git clone https://github.com/137137137/OpenHide.git
cd OpenHide
xcodebuild -project OpenHide.xcodeproj -scheme OpenHide -configuration Release CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= build
```

Or open `OpenHide.xcodeproj` in Xcode, pick your own team under Signing, and press Run.

## Good to know

**Do I need iCloud+?** Yes. Hide My Email comes with iCloud+ and Apple One. If your account doesn't have it, OpenHide tells you so.

**Does OpenHide see my password?** No. You sign in on Apple's own iCloud page, shown inside the app. OpenHide never reads what you type there. It keeps only the session that iCloud hands back, and stores it in your macOS Keychain.

**How often do I sign in?** Once. OpenHide renews the session in the background while it runs. iCloud still ends sessions eventually, and when that happens OpenHide asks you to sign in again.

**Does it send any data anywhere?** Only to Apple. OpenHide talks to `icloud.com` and nothing else. There are no analytics and no accounts. The app is sandboxed and can only make outgoing network connections.

**Why doesn't it use the Mac's own iCloud sign-in?** Apple keeps that for its own apps. The system service behind Hide My Email in Safari and Mail only answers software signed by Apple, so a third-party app has to use the iCloud website's interface instead.

**Is this official?** No. Apple has no public interface for Hide My Email, so OpenHide uses the same private one the iCloud website does. Apple can change it at any time, and if they do, OpenHide may stop working until it's updated. OpenHide is not affiliated with Apple.

**It says web access is off.** If Advanced Data Protection is on, iCloud blocks web access by default. On your iPhone, go to Settings, tap your name, then iCloud, and turn on Access iCloud Data on the Web.

## Keyboard

| Key | What it does |
| :-- | :-- |
| `⌘N` | New address |
| `↑` `↓` | Move through the list |
| `Return` | Copy the selected address, or create one from your search |
| `⌘R` | Refresh |
| `⌘,` | Settings |
| `Esc` | Clear the search or cancel |

## Contributing

Bug reports and pull requests are welcome. For bigger changes, open an issue first so we can agree on the approach.

To report a security problem, please follow the [security policy](SECURITY.md) instead of opening a public issue.

## License

[MIT](LICENSE). Hide My Email, iCloud, and Apple One are trademarks of Apple Inc.
