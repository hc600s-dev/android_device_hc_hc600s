# NlscanLibs (not included)

The build copies three 64-bit OEM scanner libraries from `prebuilt/NlscanLibs/`
into `/product/lib64/` (see `device.mk`):

- `libNlscanHostDecodeJni.so`
- `libNlscanCamera.so`
- `libNlscanCameraJava.so`

These libraries are proprietary and **not** part of this repository. They are
git-ignored. Extract them from your own stock device (`/system/lib64/`) or an
extracted stock tree:

```bash
./extract-files.sh --adb
./extract-files.sh --from-stock-tree DIR
```

`hc600s-tools/seed-hckeyboard-prefs.sh` and the scanner docs explain how
they are used by `com.hc.hckeyboardhelper`.
