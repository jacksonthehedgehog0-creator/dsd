

## Build an unsigned IPA with GitHub Actions (from iPad)

1. Create a GitHub repository and upload the contents of this folder (the `YouTubeGlass` folder, including `project.yml` and `.github`).
2. On GitHub, open the repository's **Actions** tab.
3. Select **Build YouTubeGlass IPA** and tap **Run workflow**.
4. Wait for the workflow to finish successfully. Open that run, scroll to **Artifacts**, and download **YouTubeGlass-unsigned-IPA**.
5. The downloaded artifact is a ZIP containing `YouTubeGlass-unsigned.ipa`.

This workflow compiles the app using a GitHub-hosted macOS 26 runner and Xcode 26, then packages an **unsigned** IPA. An unsigned IPA will not install directly on a normal iPad; it must be signed with an Apple provisioning profile using a sideloading/signing tool. No Apple ID, certificate, or private signing key is stored in this workflow.
