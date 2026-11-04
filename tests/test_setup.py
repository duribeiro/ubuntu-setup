"""Execute dry-run platform branches with fake OS commands; never install packages."""
import importlib.util
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('managed', ROOT / 'scripts/managed-block.py')
managed = importlib.util.module_from_spec(spec)
spec.loader.exec_module(managed)


class Profiles(unittest.TestCase):
    def test_preserves_updates_and_is_idempotent(self):
        with tempfile.TemporaryDirectory() as tmp:
            profile = Path(tmp) / '.zshrc'
            profile.write_text('# personal\nfunction oracle() { ssh oracle; }\n')
            managed.update(profile, 'echo first')
            self.assertIn('function oracle()', profile.read_text())
            self.assertEqual(len(list(Path(tmp).glob('*.backup-*'))), 1)
            first = profile.read_bytes()
            managed.update(profile, 'echo first')
            self.assertEqual(first, profile.read_bytes())
            self.assertEqual(len(list(Path(tmp).glob('*.backup-*'))), 1)
            managed.update(profile, 'echo second')
            self.assertNotIn('echo first', profile.read_text())
            self.assertIn('echo second', profile.read_text())

    def test_malformed_block_refused(self):
        with tempfile.TemporaryDirectory() as tmp:
            profile = Path(tmp) / '.zshrc'
            profile.write_text(managed.START)
            with self.assertRaises(ValueError):
                managed.update(profile, 'new')
            self.assertEqual(profile.read_text(), managed.START)


@unittest.skipIf(os.name == 'nt', 'Bash platform tests run on Linux/macOS')
class Platforms(unittest.TestCase):
    def test_real_entrypoint_with_mocked_installers(self):
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            mock = directory / 'bin'
            mock.mkdir()
            scripts = {
                'uname': 'case "$1" in -s) echo Linux;; -m) echo aarch64;; esac',
                'id': 'echo 1000', 'sudo': 'exec "$@"', 'apt': 'exit 0',
                'apt-get': 'exit 0',
                'git': 'for dest; do :; done; mkdir -p "$dest"',
            }
            for name, body in scripts.items():
                executable = mock / name
                executable.write_text('#!/bin/sh\n' + body + '\n')
                executable.chmod(0o755)
            release = directory / 'os-release'
            release.write_text('ID=ubuntu\n')
            profile = directory / '.zshrc'
            profile.write_text('# personal settings\n')
            env = dict(os.environ, PATH=str(mock) + os.pathsep + os.environ['PATH'],
                       HOME=tmp, SETUP_OS_RELEASE=str(release))
            command = ['bash', str(ROOT / 'setup.sh')]
            for _ in range(2):
                result = subprocess.run(command, env=env, text=True, capture_output=True)
                self.assertEqual(result.returncode, 0, result.stderr)
            self.assertTrue(profile.read_text().startswith('# personal settings\n'))
            self.assertEqual(profile.read_text().count(managed.START), 1)
            self.assertEqual(len(list(directory.glob('*.backup-*'))), 1)
            (mock / 'apt-get').write_text('#!/bin/sh\nexit 42\n')
            before = profile.read_bytes()
            result = subprocess.run(command, env=env, capture_output=True)
            self.assertEqual(result.returncode, 42)
            self.assertEqual(before, profile.read_bytes())

    def run_platform(self, distro, arch='aarch64', kernel='Linux', extra=None, installed=False):
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            mock = directory / 'bin'
            mock.mkdir()
            def executable(name, text):
                path = mock / name
                path.write_text('#!/bin/sh\n' + text + '\n')
                path.chmod(0o755)
            executable('uname', f'case "$1" in -s) echo {kernel};; -m) echo {arch};; esac')
            executable('id', 'echo 1000')
            if installed:
                for tool in ('rustc', 'cargo', 'go'):
                    executable(tool, 'echo installed; exit 0')
            for manager in ('apt', 'dnf', 'pacman', 'zypper', 'apk', 'brew', 'winget'):
                executable(manager, 'exit 1')
            release = directory / 'os-release'
            release.write_text(f'ID="{distro}"\n')
            env = dict(os.environ, PATH=str(mock) + os.pathsep + os.environ['PATH'],
                       HOME=tmp, SETUP_OS_RELEASE=str(release))
            command = ['bash', str(ROOT / 'setup.sh'), '--dry-run']
            if extra:
                command = ['bash', str(ROOT / 'scripts' / extra), '--dry-run', 'python', 'go', 'rust']
            result = subprocess.run(command, env=env, text=True, capture_output=True)
            self.assertFalse((directory / '.zshrc').exists(), result.stdout)
            self.assertFalse(list(directory.glob('*.backup-*')))
            return result

    def test_managers_and_architectures(self):
        for distro, manager in [('ubuntu', 'apt'), ('debian', 'apt'), ('fedora', 'dnf'),
                                ('arch', 'pacman'), ('opensuse-tumbleweed', 'zypper'),
                                ('alpine', 'apk'), ('macos', 'brew')]:
            for arch in ('aarch64', 'x86_64'):
                with self.subTest(distro=distro, arch=arch):
                    result = self.run_platform(distro, arch, 'Darwin' if distro == 'macos' else 'Linux')
                    self.assertEqual(result.returncode, 0, result.stderr)
                    self.assertIn('/ ' + manager, result.stdout)
                    self.assertIn('[dry-run]', result.stdout)

    def test_optional_languages(self):
        for distro in ('ubuntu', 'fedora', 'arch', 'alpine', 'opensuse-tumbleweed'):
            result = self.run_platform(distro, extra='install-languages.sh')
            self.assertEqual(result.returncode, 0, result.stderr)

    def test_existing_toolchains_preserved(self):
        result = self.run_platform('ubuntu', extra='install-languages.sh', installed=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('preserving existing toolchain', result.stdout)
        self.assertNotIn('install -y rustc cargo', result.stdout)
        self.assertNotIn('install -y golang-go', result.stdout)

    def test_unknown_platform_and_arch_stop(self):
        for distro, arch, kernel in [('unknown', 'aarch64', 'Linux'),
                                     ('ubuntu', 'mystery', 'Linux'),
                                     ('ubuntu', 'aarch64', 'FreeBSD')]:
            result = self.run_platform(distro, arch, kernel)
            self.assertNotEqual(result.returncode, 0)
            self.assertNotIn('[dry-run]', result.stdout)


if __name__ == '__main__':
    unittest.main()
