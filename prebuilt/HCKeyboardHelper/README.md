# HCKeyboardHelper (not included)

`Android.bp` defines the `HCKeyboardHelper` module, which imports
`HCKeyboardHelper.apk` as a prebuilt product app. The APK is a proprietary
OEM application (`com.hc.hckeyboardhelper` v2.3.5, versionCode 53) and is
**not** part of this repository. `HCKeyboardHelper.apk` is git-ignored.

Extract it from your own stock device or stock firmware tree:

```bash
./extract-files.sh --adb                 # stock HC600S connected via adb
./extract-files.sh --from-stock-tree DIR # or an extracted stock tree
```

On stock firmware the helper is at `/system/preload/app/keyboard.apk`.
The stock APK works for the scanner path; on a fresh `/data` you may need to
seed preferences from `hc600s-tools/seed-hckeyboard-prefs.sh`.

Notes:

- Do not commit or redistribute the APK.
- The build used during bring-up had a modified `HelperConfig` default dex
  and a different signing key; that modified APK is not distributed. If you
  need baked-in defaults, re-sign your own copy locally.
