#!/bin/bash
# Builds the lab app without an Xcode project, then prints screenshots to the log.
set -euo pipefail
cd "$(dirname "$0")"
id=$(xcrun simctl list devices available --json | jq -r '[.devices | to_entries[] | select(.key | contains(".iOS-")) | .value[] | select(.name == "iPhone 17")] | last | .udid // empty')
xcrun simctl bootstatus "$id" -b > /dev/null
app=build/HeaderLab.app; mkdir -p $app
xcrun --sdk iphonesimulator swiftc -parse-as-library -O -target arm64-apple-ios26.0-simulator Lab.swift Home.swift -o $app/HeaderLab
cp Info.plist res/* $app/
codesign -s - --force $app
xcrun simctl install "$id" $app
xcrun simctl status_bar "$id" override --time 9:41 --batteryState discharging --batteryLevel 100 --cellularBars 4 --wifiBars 3
b=app.frontrow.headerlab
emit() { echo "::group::$1"; base64 -i "$2" | fold -w 60000 | while read -r l; do echo "FILE $1 $l"; done; echo "::endgroup::"; }
xcrun simctl launch "$id" $b > /dev/null; sleep 12
for v in takeover; do
  for s in top menu upcoming; do
    xcrun simctl launch --terminate-running-process "$id" $b -variant $v -state $s > /dev/null; sleep 7
    xcrun simctl io "$id" screenshot --type=png shot.png 2> /dev/null
    sips -s format jpeg -s formatOptions 88 shot.png --out shot.jpg > /dev/null
    emit $v-$s.jpg shot.jpg
  done
done
xcrun simctl launch --terminate-running-process "$id" $b -variant plain -state upcoming > /dev/null; sleep 7
xcrun simctl io "$id" screenshot --type=png shot.png 2> /dev/null
sips -s format jpeg -s formatOptions 88 shot.png --out shot.jpg > /dev/null
emit plain-upcoming.jpg shot.jpg
sed "s/^/MENU /" "$(xcrun simctl get_app_container "$id" $b data)/Documents/menu.txt" || true
