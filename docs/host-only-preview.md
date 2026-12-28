# Host-only preview (macOS ARM64)

Enable with: `./build.py --flutter --host-only --hwcodec --unix-file-copy-paste --screencapturekit`. This build profile uses the existing incoming-only UI and connection policy (including the existing switch-back exception), keeping the existing consent, authentication, screen/audio capture, service and privacy functionality. It does not remove libraries or change the protocol.

The preview Actions workflow produces an ad-hoc-signed DMG and SHA-256 checksum without publishing a Release or update metadata. It does not require developer certificates. This prototype **retains the upstream application identity and service wiring**: do not replace or run alongside an active existing RustDesk installation. Use an isolated test Mac/VM or plan a backed-up, explicitly approved switchover. It is not notarized, not an official release, and not a production distribution. System privacy permissions must still be granted normally.

Source: this fork, under the upstream AGPL-3.0 license.
