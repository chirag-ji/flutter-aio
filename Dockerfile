FROM ubuntu:26.04

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git libglu1-mesa unzip wget xz-utils zip \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Keep the Android toolchain cached across Flutter releases.
ARG ZULU_JDK=zulu21.54.201-ca-jdk21.0.13.1-linux_x64
ENV JAVA_HOME=/opt/java
ENV PATH="$JAVA_HOME/bin:$PATH"
RUN wget -q "https://cdn.azul.com/zulu/bin/${ZULU_JDK}.zip" -O /tmp/jdk.zip \
    && unzip -q /tmp/jdk.zip -d /opt \
    && mv "/opt/$ZULU_JDK" "$JAVA_HOME" \
    && rm /tmp/jdk.zip \
    && java -version && javac -version

ARG ANDROID_CMDLINE_TOOLS=17093898
ENV ANDROID_HOME=/opt/android-sdk
ENV ANDROID_SDK_ROOT="$ANDROID_HOME"
ENV PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools"
RUN wget -q "https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_CMDLINE_TOOLS}_latest.zip" -O /tmp/tools.zip \
    && mkdir -p "$ANDROID_HOME/cmdline-tools" \
    && unzip -q /tmp/tools.zip -d "$ANDROID_HOME/cmdline-tools" \
    && mv "$ANDROID_HOME/cmdline-tools/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest" \
    && rm /tmp/tools.zip

ARG ANDROID_API=36
ARG ANDROID_BUILD_TOOLS=36.0.0
RUN yes | sdkmanager --licenses \
    && sdkmanager "platform-tools" "platforms;android-$ANDROID_API" "build-tools;$ANDROID_BUILD_TOOLS" \
    && test -f "$ANDROID_HOME/platforms/android-$ANDROID_API/android.jar" \
    && test -x "$ANDROID_HOME/build-tools/$ANDROID_BUILD_TOOLS/aapt2"

# CI passes an exact stable release so a new version invalidates this layer.
ARG FLUTTER_VERSION=stable
ENV PATH="$PATH:/opt/flutter/bin:/opt/flutter/bin/cache/dart-sdk/bin:/app/.pub-cache/bin"
RUN git clone --single-branch --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git /opt/flutter \
    && flutter config --no-analytics \
    && flutter precache --android --web \
    && flutter doctor
