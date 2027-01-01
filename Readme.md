# A docker image for building the flutter releases in runners

[flutter-aio](https://github.com/chirag-ji/flutter-aio) repository image contains the images which can be used in
runners for building the releases in fewer efforts.

#### This repository includes:

- Flutter
- Android SDK (API 36, Build Tools 36.0.0)
- Azul Zulu JDK 21

##### This supports currently building the following:

- Android releases
- Web Builds

#### Usages:

- GitLab Runners
- GitHub Actions
- Gitea Actions

## Tags

------------------------------

Only **stable** branch is being built from [flutter](https://github.com/flutter/flutter) repository.

**Note: [flutter-aio](https://github.com/chirag-ji/flutter-aio)  tags works on the basis
of [flutter](https://github.com/flutter/flutter) stable version**

------------------------------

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
