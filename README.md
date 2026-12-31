# IPA Hub

SwiftUI IPA catalog browser for iPhone and iPad. It reads AltStore-format source JSON, supports adding HTTPS sources, searches catalog apps, and hands an IPA download link to SideInstaller.

## Build
Run **Actions → Build IPA Hub unsigned → Run workflow** in this repository. Download the **IPAHub-unsigned-IPA** artifact when the run finishes. The workflow builds with code signing disabled; sign/install the IPA using SideInstaller.

## SideInstaller
The Install action opens SideInstaller's documented link handoff:
https://sideinstaller.net/open.html?url=<percent-encoded-https-ipa-url>

SideInstaller displays the download origin and asks before downloading.

## Sources
The starter source is Kevin's Sideload Sources:
https://kb01111.github.io/Sideload-Sources/source.json

Add other trusted AltStore-compatible source.json URLs in Sources. Catalogs and IPA files are third-party content; check publishers and download origins before installing.
