#!/bin/sh
# Build SabellaCatalog for a physical iPhone, iPad or Apple TV, sign it with the
# local Apple Development identity and install it. It does not launch the app
# unless LAUNCH=1, so an install never interrupts what the device is playing.
#
#   DEVICE="Pieza (2)" scripts/install-catalog-device.sh tvos
#   DEVICE=termini scripts/install-catalog-device.sh ios
#
# DEVICE is a name or UDID from `xcrun devicectl list devices`.
# DEVELOPMENT_TEAM defaults to the team of the first Apple Development identity.
# PROFILE overrides the provisioning profile; otherwise the first installed,
# unexpired profile of that team for the platform whose app identifier matches
# (exact or wildcard) and that lists the device is used.
set -eu

platform="${1:-}"
case "$platform" in
  ios) sdk=iphoneos; destination="generic/platform=iOS"; family="1,2"; profile_platform=iOS; bundle_platform=iPhoneOS ;;
  tvos) sdk=appletvos; destination="generic/platform=tvOS"; family="3"; profile_platform=tvOS; bundle_platform=AppleTVOS ;;
  *) echo "usage: DEVICE=<name|udid> $0 ios|tvos" >&2; exit 64 ;;
esac
device="${DEVICE:?set DEVICE to a name or UDID from xcrun devicectl list devices}"

repository_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
derived_data="${DERIVED_DATA_PATH:-$repository_root/.build/catalog-device-$platform}"
bundle_identifier="com.gaulatti.sabella.catalog.$platform"
work="$derived_data/sign"
mkdir -p "$work"

identity_line=$(security find-identity -v -p codesigning | grep "Apple Development" | head -1 || true)
if [ -z "$identity_line" ]; then
  echo "No Apple Development signing identity in the keychain." >&2
  exit 69
fi
identity=$(printf '%s\n' "$identity_line" | awk '{print $2}')
if [ -z "${DEVELOPMENT_TEAM:-}" ]; then
  DEVELOPMENT_TEAM=$(security find-certificate -c "$(printf '%s\n' "$identity_line" | sed 's/.*"\(.*\)".*/\1/')" -p \
    | openssl x509 -noout -subject -nameopt multiline | awk -F' = ' '/organizationalUnitName/ {print $2; exit}')
fi

device_json="$work/devices.json"
xcrun devicectl list devices --json-output "$device_json" >/dev/null
udid=$(/usr/bin/python3 - "$device_json" "$device" <<'PY'
import json, sys
devices = json.load(open(sys.argv[1]))["result"]["devices"]
want = sys.argv[2]
for d in devices:
    hw = d.get("hardwareProperties", {})
    if hw.get("reality") != "physical":
        continue
    if want in (d.get("deviceProperties", {}).get("name"), hw.get("udid"), d.get("identifier")):
        print(hw.get("udid"))
        break
PY
)
if [ -z "$udid" ]; then
  echo "No physical device named or identified as '$device'." >&2
  exit 69
fi

if [ -z "${PROFILE:-}" ]; then
  PROFILE=$(/usr/bin/python3 - "$DEVELOPMENT_TEAM" "$profile_platform" "$bundle_identifier" "$udid" <<'PY'
import datetime, glob, os, plistlib, subprocess, sys
team, platform, bundle, udid = sys.argv[1:]
home = os.path.expanduser("~")
paths = glob.glob(f"{home}/Library/Developer/Xcode/UserData/Provisioning Profiles/*.mobileprovision") \
      + glob.glob(f"{home}/Library/MobileDevice/Provisioning Profiles/*.mobileprovision")
now = datetime.datetime.now(datetime.timezone.utc)
for path in paths:
    raw = subprocess.run(["security", "cms", "-D", "-i", path], capture_output=True).stdout
    if not raw:
        continue
    p = plistlib.loads(raw)
    app_id = p.get("Entitlements", {}).get("application-identifier", "")
    prefix = f"{team}."
    if team not in p.get("TeamIdentifier", []) or platform not in p.get("Platform", []):
        continue
    if not app_id.startswith(prefix) or app_id[len(prefix):] not in (bundle, "*"):
        continue
    expires = p["ExpirationDate"]
    if expires.tzinfo is None:
        expires = expires.replace(tzinfo=datetime.timezone.utc)
    if expires <= now or udid not in p.get("ProvisionedDevices", []):
        continue
    print(path)
    break
PY
)
fi
if [ -z "${PROFILE:-}" ]; then
  echo "No $profile_platform provisioning profile of team $DEVELOPMENT_TEAM covers $bundle_identifier on $udid." >&2
  echo "Open any $profile_platform project in Xcode with that team and the device attached once, or set PROFILE." >&2
  exit 69
fi

cd "$repository_root"
xcodebuild \
  -scheme SabellaCatalog \
  -destination "$destination" \
  -derivedDataPath "$derived_data" \
  CODE_SIGNING_ALLOWED=NO \
  build

products="$derived_data/Build/Products/Debug-$sdk"
app_bundle="$derived_data/SabellaCatalog.app"
rm -rf "$app_bundle"
mkdir -p "$app_bundle"
test -x "$products/SabellaCatalog"
cp "$products/SabellaCatalog" "$app_bundle/SabellaCatalog"
cp -R "$products/Sabella_Sabella.bundle" "$app_bundle/Sabella_Sabella.bundle"
if [ "$platform" = "tvos" ]; then
  cp -R "$products/KSPlayer_KSPlayer.bundle" "$app_bundle/KSPlayer_KSPlayer.bundle"
fi

minimum_os=$(otool -l "$app_bundle/SabellaCatalog" | awk '/LC_BUILD_VERSION/ {found=1} found && /minos/ {print $2; exit}')
plist="$app_bundle/Info.plist"
plutil -create xml1 "$plist"
plutil -insert CFBundleDisplayName -string "Sabella Catalog" "$plist"
plutil -insert CFBundleExecutable -string SabellaCatalog "$plist"
plutil -insert CFBundleIdentifier -string "$bundle_identifier" "$plist"
plutil -insert CFBundleName -string SabellaCatalog "$plist"
plutil -insert CFBundlePackageType -string APPL "$plist"
plutil -insert CFBundleShortVersionString -string 1.0 "$plist"
plutil -insert CFBundleVersion -string 1 "$plist"
plutil -insert CFBundleSupportedPlatforms -json "[\"$bundle_platform\"]" "$plist"
plutil -insert MinimumOSVersion -string "$minimum_os" "$plist"
plutil -insert LSRequiresIPhoneOS -bool true "$plist"
plutil -insert UIDeviceFamily -json "[$family]" "$plist"
if [ "$platform" = "tvos" ]; then
  plutil -insert UIBackgroundModes -json '["audio"]' "$plist"
fi

cp "$PROFILE" "$app_bundle/embedded.mobileprovision"
entitlements="$work/entitlements.plist"
rm -f "$entitlements"
/usr/libexec/PlistBuddy \
  -c "Add :application-identifier string $DEVELOPMENT_TEAM.$bundle_identifier" \
  -c "Add :com.apple.developer.team-identifier string $DEVELOPMENT_TEAM" \
  -c "Add :get-task-allow bool true" \
  "$entitlements" >/dev/null
codesign --force --sign "$identity" --entitlements "$entitlements" --timestamp=none "$app_bundle"
codesign --verify --strict "$app_bundle"

xcrun devicectl device install app --device "$udid" "$app_bundle"
if [ "${LAUNCH:-0}" = "1" ]; then
  if [ -n "${SABELLA_CATALOG_PAGE:-}" ]; then
    xcrun devicectl device process launch --device "$udid" --terminate-existing \
      --environment-variables "{\"SABELLA_CATALOG_PAGE\": \"$SABELLA_CATALOG_PAGE\"}" "$bundle_identifier"
  else
    xcrun devicectl device process launch --device "$udid" --terminate-existing "$bundle_identifier"
  fi
fi
