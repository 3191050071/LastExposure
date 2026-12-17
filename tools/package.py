"""Build the two offline downloads. Does not require the art toolchain."""
import argparse
import hashlib
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT.parent / 'LastExposure-build'
PLAYER = DEST / '留影'
WIN_NAME = '留影-Windows-x64.zip'
SOURCE_NAME = '留影-Godot源码.zip'
GUIDE = '全流程与收集（剧透）.txt'
BONUS = ['留影-预告片.mp4', '留影-原声带-FLAC.zip']


def fail(message):
    raise RuntimeError(message)


def digest(stream):
    return hashlib.file_digest(stream, 'sha256').hexdigest()


def file_digest(f):
    with f.open('rb') as source:
        return digest(source)


def source_files():
    # Explicit roots prevent an editor's local settings, negative scans, test
    # saves and dependency caches from becoming part of the source package.
    yield from (ROOT / name for name in ['.gitattributes', '.gitignore', 'project.godot', 'README.md', 'export_presets.cfg', 'captures/.gdignore'])
    for folder in ('art', 'assets', 'docs', 'levels', 'scripts', 'shaders', 'tests', 'tools'):
        path = ROOT / folder
        for parent, dirs, files in path.walk():
            dirs[:] = sorted(d for d in dirs if d not in {'__pycache__', 'packages', 'raw', '.godot', '.git', '.venv'})
            for name in sorted(files):
                f = parent / name
                if f.is_symlink() or f.suffix.lower() in {'.log', '.tmp', '.exe', '.pyc', '.pck'} or name == 'Thumbs.db':
                    continue
                yield f


def player_files(install=True):
    def prepare(target, data):
        if install:
            target.parent.mkdir(exist_ok=True, parents=True)
            target.write_bytes(data)
        elif not target.is_file() or target.read_bytes()!=data:
            fail('Out of date or missing: ' + str(target))
        return target

    binary = PLAYER / 'LastExposure.exe'
    if not binary.exists() or binary.stat().st_size < 130000000:
        fail('Build LastExposure.exe before creating the Windows archive.')
    yield binary
    for name in ['先读我.txt', GUIDE]:
        target = PLAYER / name
        data = (ROOT / 'docs' / name).read_text(encoding='utf-8').replace('\n', '\r\n')
        yield prepare(target, data.encode('utf-8-sig'))
    safe = PLAYER / '兼容模式.cmd'
    yield prepare(safe, b'@echo off\r\nstart "" "%~dp0LastExposure.exe" --rendering-method gl_compatibility --windowed -- --safe\r\n')
    notices = PLAYER / '授权说明'
    for original, name in [('docs/GODOT-LICENSES.txt','Godot.txt'), ('assets/fonts/OFL.txt','字体.txt')]:
        yield prepare(notices / name, (ROOT / original).read_bytes())


def pack(name, files, base):
    archive = DEST / name
    records = {}
    items = list(files)
    print('Packaging', name, len(items), 'files', flush=True)
    with tempfile.TemporaryDirectory(prefix='packing_', dir=DEST) as folder:
        temporary = Path(folder) / name
        with zipfile.ZipFile(temporary, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=5) as z:
            for path in items:
                key = path.relative_to(base).as_posix()
                if key in records or '..' in key.split('/') or not path.is_file():
                    fail(key)
                records[key] = file_digest(path)
                z.write(path, key)
        check(temporary, records)
        temporary.replace(archive)
    print('ARCHIVE_OK', len(records), archive.stat().st_size, 'bytes', name, flush=True)


def check(archive, records):
    with zipfile.ZipFile(archive) as z:
        if set(z.namelist()) != set(records) or len(z.namelist()) != len(records):
            fail('Unexpected archive members')
        for key, wanted in records.items():
            with z.open(key) as member:
                if digest(member) != wanted:
                    fail('Archive member mismatch ' + key)


def verify_files(name, files, base):
    records = {p.relative_to(base).as_posix(): file_digest(p) for p in files}
    check(DEST / name, records)
    print('VERIFIED', name, len(records), 'files', flush=True)


def manifest(check_only=False):
    names = [WIN_NAME, SOURCE_NAME, *BONUS]
    lines = [file_digest(DEST / item) + '  ' + item for item in names if (DEST / item).is_file()]
    if not lines:
        fail('No downloads found')
    target = DEST / 'SHA256SUMS.txt'
    text = '\n'.join(lines)+'\n'
    if check_only:
        if not target.is_file() or target.read_text(encoding='utf-8') != text:
            fail('SHA256SUMS.txt missing or stale.')
    else:
        target.write_text(text, encoding='utf-8', newline='\n')
    print(*lines, sep='\n')


def extract():
    # Only unpack the two local archives produced by this project.
    parent = Path(tempfile.mkdtemp(prefix='clean_check_', dir=DEST))
    for item, expected in [(WIN_NAME, PLAYER.name), (SOURCE_NAME, ROOT.name)]:
        with zipfile.ZipFile(DEST / item) as z:
            for name in z.namelist():
                if not name.startswith(expected+'/') or not (parent / name).resolve().is_relative_to(parent / expected):
                    fail(name)
            z.extractall(parent)
    print(parent)


def main():
    arg = argparse.ArgumentParser(description=__doc__)
    arg.add_argument('mode', choices=['all', 'windows', 'source', 'verify', 'extract', 'hash'], nargs='?', default='all')
    mode = arg.parse_args().mode
    DEST.mkdir(exist_ok=True)
    if mode == 'extract':
        extract()
        return
    if mode in ('all', 'windows'):
        pack(WIN_NAME, player_files(), DEST)
    if mode in ('all', 'source'):
        pack(SOURCE_NAME, source_files(), ROOT.parent)
    if mode == 'verify':
        verify_files(WIN_NAME, player_files(install=False), DEST)
        verify_files(SOURCE_NAME, source_files(), ROOT.parent)
    manifest(check_only=(mode == 'verify'))


if __name__ == '__main__':
    main()
