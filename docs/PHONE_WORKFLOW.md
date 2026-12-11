# Phone-only development and cloud build

The project is stored in GitHub, so source edits, commits, workflow runs, artifacts, and releases can be managed from the GitHub Android app or a mobile browser. Unity Editor does not need to be installed on the phone.

## Run the repository check

1. Open the repository's **Actions** tab.
2. Choose **PERANG SARUNG — Android Debug Build**.
3. Tap **Run workflow** on the `main` branch.
4. The repository validation job runs without a Unity license. The Android build job deliberately skips itself when license secrets are absent.

## Enable Android APK builds

GameCI requires an activated Unity license. For a Unity Personal license, GameCI documents the following secrets:

- `UNITY_LICENSE`: full contents of the activated Unity `.ulf` license file
- `UNITY_EMAIL`: Unity account email
- `UNITY_PASSWORD`: Unity account password

Add them in **Repository → Settings → Secrets and variables → Actions → New repository secret**. Keep all three private. Never commit these values to the repository or send them in a chat.

Important: Unity's documented Personal-license setup uses Unity Hub to activate the license and create the `.ulf` file. A phone-only device cannot run Unity Hub, so a one-time activation on a computer is still needed before the cloud runner can build the APK. Use only an account and computer you are authorized to use, and do not share passwords with anyone. See the GameCI activation documentation: https://game.ci/docs/github/activation/

After the secrets exist, run the workflow again. Download the APK from the workflow's **Artifacts** area. A manually triggered build also publishes a GitHub Release.

## What is automatic

- Unity editor version is pinned in `ProjectSettings/ProjectVersion.txt`.
- The editor script generates the developer test scene and build settings.
- The Android build method is invoked by GitHub Actions.
- The repository check validates core files and the package manifest.

## Verification status

The GitHub repository-structure check has passed. The Unity Editor compile and Android player build have **not** run yet because the required Unity license secrets are not configured. Therefore, no APK has been produced by this repository so far.

A Unity license cannot be conjured by a workflow, and Android signing credentials are not included. Once the license secrets are configured, the workflow is designed to produce a development/debug APK, not a store-ready signed release.
