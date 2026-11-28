#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
if [ ! -f android/app/src/main/AndroidManifest.xml ]; then
  flutter create --platforms=android --org com.mmacoach --project-name mma_coach --no-pub .
  rm -rf test
fi
for d in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  [ -d "android/app/src/main/res/mipmap-$d" ] && cp "android_icons/mipmap-$d.png" "android/app/src/main/res/mipmap-$d/ic_launcher.png"
done
sed -i 's/android:label="[^"]*"/android:label="MMA Coach"/' android/app/src/main/AndroidManifest.xml
flutter pub get --offline || flutter pub get
flutter build apk --release
cp build/app/outputs/flutter-apk/app-release.apk MMA_Coach.apk
echo "DONE: $(pwd)/MMA_Coach.apk"
