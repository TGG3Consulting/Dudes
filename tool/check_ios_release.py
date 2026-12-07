"""Validate the iPhone SDK and absence of unused location APIs in a Dudes build."""

import argparse
import plistlib
import re
from pathlib import Path, PurePosixPath
from zipfile import ZipFile


APP_BUNDLE = PurePosixPath('Payload/Runner.app')
MINIMUM_SDK_MAJOR = 27
MACH_O_MAGICS = {
    bytes.fromhex(value)
    for value in ('feedface', 'cefaedfe', 'feedfacf', 'cffaedfe',
                  'cafebabe', 'bebafeca', 'cafebabf', 'bfbafeca')
}
LOCATION_APIS = (
    b'requestWhenInUseAuthorization',
    b'requestAlwaysAuthorization',
    b'_OBJC_CLASS_$_CLLocationManager',
)


def inspect(files):
    sdk = None
    problems = []
    for name, contents in files:
        path = PurePosixPath(name)
        if path == PurePosixPath('Info.plist'):
            sdk = plistlib.loads(contents).get('DTSDKName')
        if 'OneSignalLocation.framework' in path.parts:
            problems.append('OneSignalLocation.framework is embedded')
        if contents[:4] in MACH_O_MAGICS:
            for api in LOCATION_APIS:
                if api in contents:
                    problems.append(f'{name} references {api.decode("ascii")}')

    version = re.fullmatch(r'iphoneos(\d+)(?:\.\d+)*', sdk or '')
    if version is None or int(version.group(1)) < MINIMUM_SDK_MAJOR:
        problems.insert(0, f'Expected iPhoneOS SDK {MINIMUM_SDK_MAJOR} or newer, found {sdk!r}')
    if problems:
        raise SystemExit('\n'.join(dict.fromkeys(problems)))
    print(f'Validated {sdk}: OneSignalLocation and iOS location APIs are absent')


def app_files(artifact):
    if artifact.is_dir():
        for path in artifact.rglob('*'):
            if path.is_file():
                yield path.relative_to(artifact).as_posix(), path.read_bytes()
        return

    with ZipFile(artifact) as ipa:
        for entry in ipa.infolist():
            path = PurePosixPath(entry.filename)
            if not entry.is_dir() and path.is_relative_to(APP_BUNDLE):
                yield path.relative_to(APP_BUNDLE).as_posix(), ipa.read(entry)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('artifact', type=Path, help='Runner.app directory or signed IPA')
    artifact = parser.parse_args().artifact
    inspect(app_files(artifact))


if __name__ == '__main__':
    main()
