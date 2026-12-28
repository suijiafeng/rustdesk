"""Offline regression tests for the build-time-only Host identity."""
import plistlib
import sys
import tempfile
import unittest
import shutil
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO))
from build import (HOST_MACOS_APP_NAME, HOST_MACOS_BUNDLE_ID,
                   HOST_MACOS_URL_SCHEME, host_macos_xcode_identity,
                   verify_macos_host_bundle)


class MacOSHostIdentityTests(unittest.TestCase):
    def test_xcode_scope_restores_on_failure(self):
        with tempfile.TemporaryDirectory() as folder:
            source = REPO / 'flutter/macos'
            # Only the source inputs, never build products or local Pods.
            path = Path(folder)
            relatives = (
                'Runner/Configs/AppInfo.xcconfig',
                'Runner/Info.plist',
                'Runner.xcodeproj/project.pbxproj',
                'Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme',
                'Runner/Base.lproj/MainMenu.xib',
            )
            for relative in relatives:
                dest = path / relative
                dest.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(source / relative, dest)
            originals = [(path / relative).read_bytes() for relative in relatives]
            with self.assertRaisesRegex(RuntimeError, 'build failed'):
                with host_macos_xcode_identity(path):
                    info = plistlib.loads((path / relatives[1]).read_bytes())
                    self.assertEqual(info['CFBundleURLTypes'][0]['CFBundleURLSchemes'],
                                     [HOST_MACOS_URL_SCHEME])
                    self.assertEqual(info['CFBundleDisplayName'], 'RustDesk Host')
                    self.assertIn('PRODUCT_NAME = ' + HOST_MACOS_APP_NAME,
                                  (path / relatives[0]).read_text())
                    self.assertEqual((path / relatives[2]).read_text().count(
                        'PRODUCT_BUNDLE_IDENTIFIER = ' + HOST_MACOS_BUNDLE_ID + ';'), 3)
                    self.assertIn('RustDeskHost.app', (path / relatives[3]).read_text())
                    self.assertIn('customModule="RustDeskHost"',
                                  (path / relatives[4]).read_text())
                    raise RuntimeError('build failed')
            self.assertEqual([(path / r).read_bytes() for r in relatives], originals)

            # Upstream drift must fail before touching any of the valid files.
            drift = path / relatives[4]
            drift.write_text('changed')
            with self.assertRaises(ValueError):
                with host_macos_xcode_identity(path):
                    self.fail('unexpectedly accepted a partial identity')
            self.assertEqual([(path / r).read_bytes() for r in relatives[:-1]],
                             originals[:-1])

    def test_verify_bundle_rejects_original_identity(self):
        with tempfile.TemporaryDirectory() as folder:
            app = Path(folder) / (HOST_MACOS_APP_NAME + '.app')
            info_path = app / 'Contents/Info.plist'
            executable = app / 'Contents/MacOS' / HOST_MACOS_APP_NAME
            executable.parent.mkdir(parents=True)
            executable.write_bytes(b'test fixture; never executed')
            executable.chmod(0o755)
            info = {
                'CFBundleIdentifier': HOST_MACOS_BUNDLE_ID,
                'CFBundleExecutable': HOST_MACOS_APP_NAME,
                'CFBundleName': HOST_MACOS_APP_NAME,
                'CFBundleURLTypes': [{
                    'CFBundleURLName': HOST_MACOS_BUNDLE_ID,
                    'CFBundleURLSchemes': [HOST_MACOS_URL_SCHEME],
                }],
            }
            info_path.write_bytes(plistlib.dumps(info))
            verify_macos_host_bundle(app)
            for change in (
                {'CFBundleIdentifier': 'com.carriez.rustdesk'},
                {'CFBundleExecutable': 'RustDesk'},
                {'CFBundleName': 'RustDesk'},
                {'CFBundleURLTypes': [{
                    'CFBundleURLName': HOST_MACOS_BUNDLE_ID,
                    'CFBundleURLSchemes': [HOST_MACOS_URL_SCHEME, 'rustdesk'],
                }]},
            ):
                info_path.write_bytes(plistlib.dumps(dict(info, **change)))
                with self.assertRaises(ValueError):
                    verify_macos_host_bundle(app)


if __name__ == '__main__':
    unittest.main()
