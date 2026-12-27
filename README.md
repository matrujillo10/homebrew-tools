# SIV for Apple Silicon

Review Formula/siv.rb before installing. The fully qualified command selects just this formula. Use one installation of SIV at a time.

```sh
brew install matrujillo10/tools/siv && siv --version
```

The formula installs four prebuilt Apple Silicon executables. Keep Gatekeeper enabled. Stop on a macOS security warning or checksum mismatch. Verify the package contents with the following command.

```sh
(prefix="$(brew --prefix matrujillo10/tools/siv)" && test -n "$prefix" && cd "$prefix/libexec" && shasum -a 256 -c FILES.sha256)
```

Use Python 3.10+ for the Python examples and an external Z3 for SMT verification. To remove this formula, run `brew uninstall matrujillo10/tools/siv`.
