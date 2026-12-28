# Host-only preview (macOS ARM64)

Enable with: `./build.py --flutter --host-only --hwcodec --unix-file-copy-paste --screencapturekit`. This build profile uses RustDesk's existing incoming-only connection policy (including the existing authenticated switch-back exception) and consent, authentication, screen/audio capture, service and privacy functionality. It does not replace the remote desktop protocol.

## Isolated preview identity

| Component | Host preview |
| --- | --- |
| Application / executable | `RustDeskHost.app/Contents/MacOS/RustDeskHost` |
| Bundle ID | `com.suijiafeng.rustdeskhost` |
| URL scheme | `rustdeskhost` (does not claim `rustdesk`) |
| Runtime app name | `RustDeskHost` |
| User and root preferences, logs, IPC | Namespaced by the runtime app name; no import from the stock client |
| LaunchAgent / LaunchDaemon | `com.carriez.RustDeskHost_server` / `com.carriez.RustDeskHost_service` |
| Optional direct access | Initially off; independent default TCP port 22118. Avoid configuring both clients on the same port. |
| LAN broadcast discovery | Disabled for this preview, because the stock client uses a fixed UDP port. Connect by Host ID or explicitly configured direct address. |
| Updates | Download and verify a new Host preview artifact manually; do not use the official RustDesk update package for this fork. |

The Host preview is an independent macOS app, not an official custom-client configuration. A new Host should have its own ID and keypair and must receive its own normal macOS privacy permissions and administrative approval for service installation. Do not copy an existing RustDesk identity or credential files. A normal build without the Host flag retains its original app identity and update behavior.

The Actions workflow produces an ad-hoc-signed DMG and SHA-256 checksum without publishing a Release or update metadata. It does not require developer certificates. It verifies the actual built application name, executable, bundle ID, URL registration, signatures, ARM64 architecture and checksum. The new UI must also pass Dart tests. The preview is not notarized, not an official release, and not a production distribution.

**Acceptance gate:** static/build verification does not prove side-by-side runtime operation. Until an isolated test Mac or VM verifies a fresh ID, Host/stock configuration separation, actual background service status and permissions, and successful authorized remote connections, do not assume concurrent use on your primary Mac is safe. Do not install the old pre-isolation 73a4898 preview over stock RustDesk; that older artifact uses the original app and service identity. Do not bypass macOS privacy prompts.

Source: this fork, under the upstream AGPL-3.0 license.
