# Security Policy

## Supported Versions

Security fixes are applied to the latest release on the default branch.

| Version | Supported |
| :--- | :--- |
| Latest release | Yes |
| Older releases | No |

## Reporting a Vulnerability

Please **do not** open a public GitHub issue for security vulnerabilities.

Instead, report vulnerabilities privately through either of the following channels:

1. **GitHub Private Vulnerability Reporting (Preferred)**: Use the **Security > Advisories > Report a vulnerability** form in this repository (`https://github.com/Morning-Light-Development-LLC/ember_audio/security/advisories/new`).
2. **Email**: Send a detailed report to **contact@morninglight.llc** with the subject line `[Security] Ember Audio: <brief summary>`.

Please include:
- A clear description of the vulnerability and its potential impact.
- Step-by-step reproduction instructions or a minimal proof of concept.
- Affected platform(s) (iOS, Android, Watch, CarPlay, Android Auto) and app version.

## High-Sensitivity Areas

We especially welcome responsible reports concerning:
- Remote server credential handling (SFTP/SSH keys, Subsonic/Navidrome tokens, Plex tokens, Last.fm/ListenBrainz credentials, and `flutter_secure_storage` usage).
- Diagnostic report scrubbing (`DiagnosticReportService`) or inadvertent logging of credentials, hostnames, or personal paths.
- Local network discovery and Mixtape peer-to-peer / relay session protocol security.
- File import, archive/tag parsing, RSS HTML rendering, or deep link handling.

## Response & Disclosure Process

- We aim to acknowledge receipt of vulnerability reports within **3 business days**.
- We will investigate, provide status updates as we work on a fix, and coordinate responsible public disclosure once a patched release is available.
