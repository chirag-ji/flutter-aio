# Flutter AIO

Build Flutter Android and web releases in Linux CI runners with
`chiragji/flutter-aio`. The image targets `linux/amd64`.

## Toolchain

| Component | Default | Docker build argument |
| --- | --- | --- |
| Ubuntu | 24.04 LTS | Set in FROM |
| Flutter | Current stable release in CI | FLUTTER_VERSION |
| Azul Zulu JDK | 21.0.13.1 | ZULU_JDK (Linux x64 archive name without .zip) |
| Android SDK | API 36 | ANDROID_API |
| Android Build Tools | 36.0.0 | ANDROID_BUILD_TOOLS |
| Android command-line tools | 17093898 | ANDROID_CMDLINE_TOOLS |

Use Gradle 8.5 or newer with JDK 21. The Docker build accepts Android SDK
licenses automatically.

## Build locally

```sh
docker build --platform linux/amd64 --pull -t flutter-aio:local .
docker run --rm --platform linux/amd64 flutter-aio:local flutter doctor -v
```

Local builds default to the stable branch. Pass `--build-arg FLUTTER_VERSION=X.Y.Z`
with a Flutter release tag to reproduce CI's Flutter selection. Use
`--no-cache` to refresh a cached checkout of the moving stable branch.

## Releases and validation

- Pull requests build the image and compile a sample APK, Android App Bundle
  and web release without logging into Docker Hub or publishing.
- The daily check at 00:00 UTC builds the current stable release if its exact
  version tag is missing from Docker Hub.
- Changes to the Dockerfile or build workflow on `main` rebuild the image even
  when the Flutter version already exists.
- To rebuild manually, open **Actions → Build Flutter Stable → Run workflow**.
  Select `main` to publish or another branch for validation only.

After validation, publishing updates both `chiragji/flutter-aio:latest` and
`chiragji/flutter-aio:X.Y.Z` using the Flutter version. Both tags can change
when dependencies are refreshed. Pin an image digest for immutable builds.
Publishing requires the `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` repository secrets.

## Dependency updates

Dependabot checks Actions daily and Docker base images weekly, grouping minor
and patch updates within each ecosystem. The Zulu and Android archive versions
are embedded in download URLs and require separate checks. Compare the
[Azul package list](https://www.azul.com/downloads/) and
[Android command-line tools](https://developer.android.com/studio#command-tools)
with the Dockerfile arguments, then update those defaults and this table in a PR.
A future scheduled job could query the providers' package metadata and open
reviewable PRs for these archives.

### Sample CI configuration scripts:

> .gitlab-ci.yml

    image: chiragji/flutter-aio:latest
    
    variables:
        GRADLE_USER_HOME: "$CI_PROJECT_DIR/.gradle"
    
    stages:
      - build-android

    build_android:
        stage: build-android
        script:
          - flutter --version
          - flutter pub get
          - echo "Generating the part dart classes"
          - dart run build_runner build --delete-conflicting-outputs # Build all the dependends
    
          # Build Android APK
          # - flutter build apk --release
          - flutter build appbundle
