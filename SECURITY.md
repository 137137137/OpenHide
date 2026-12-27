# Security Policy

## Supported Versions

Only the latest version of OpenHide gets security fixes.

## Security Maintainer

([@137137137](https://github.com/137137137))

## Reporting a Vulnerability

Please don't open a public issue for security problems.

Report it privately through GitHub instead: go to the Security tab of this repository and click "Report a vulnerability". Include the OpenHide version, your macOS version, and steps to reproduce if you have them.

## What OpenHide stores

OpenHide never sees or stores your Apple Account password. You sign in on Apple's iCloud page inside a web view, and OpenHide keeps only the resulting session cookies, in your macOS Keychain. Signing out deletes them.
