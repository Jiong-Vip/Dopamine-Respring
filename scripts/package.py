#!/usr/bin/env python3
"""生成 rootless Debian 2.0 软件包，只依赖 Python 标准库。"""
import argparse
import gzip
import io
from pathlib import Path
import plistlib
import tarfile

ROOT = Path(__file__).resolve().parents[1]
LIB = "var/jb/Library/MobileSubstrate/DynamicLibraries"
CCB = "var/jb/Library/ControlCenter/Bundles/RespringCC.bundle"

def archive(entries):
    raw = io.BytesIO()
    with tarfile.open(fileobj=raw, mode="w", format=tarfile.USTAR_FORMAT) as tar:
        for name, mode, data in entries:
            member = tarfile.TarInfo("./" + name)
            member.mode = mode
            member.uname = member.gname = "root"
            if data is None:
                member.type = tarfile.DIRTYPE
                tar.addfile(member)
            else:
                member.size = len(data)
                tar.addfile(member, io.BytesIO(data))
    return gzip.compress(raw.getvalue(), compresslevel=9, mtime=0)

def ar_member(name, data):
    header = (f"{name + '/':<16}{0:<12}{0:<6}{0:<6}{'100644':<8}{len(data):<10}`\n").encode("ascii")
    if len(header) != 60:
        raise ValueError(f"invalid ar header for {name}")
    return header + data + (b"\n" if len(data) % 2 else b"")

def package(tweak, cc, output):
    info = (ROOT / "CC/Resources/Info.plist").read_bytes()
    version = plistlib.loads(info)["CFBundleShortVersionString"]
    control = (ROOT / "control").read_bytes()
    if f"Version: {version}" not in control.decode().splitlines():
        raise ValueError("CC 模块与 deb 版本不一致")
    scripts = [("control", 0o644, control)]
    for name in ("postinst", "postrm"):
        scripts.append((name, 0o755, (ROOT / "layout/DEBIAN" / name).read_bytes()))
    directories = ["var", "var/jb", "var/jb/Library", "var/jb/Library/MobileSubstrate", LIB,
                   "var/jb/Library/ControlCenter", "var/jb/Library/ControlCenter/Bundles", CCB]
    payload = [(path, 0o755, None) for path in directories]
    for binary in (tweak, cc):
        if not binary.is_file() or binary.is_symlink() or not binary.stat().st_size:
            raise ValueError(f"缺少有效载荷 {binary}")
    payload.extend([
        (f"{LIB}/Respring.dylib", 0o755, tweak.read_bytes()),
        (f"{LIB}/Respring.plist", 0o644, (ROOT / "Tweak/Respring.plist").read_bytes()),
        (f"{CCB}/RespringCC", 0o755, cc.read_bytes()),
        (f"{CCB}/Info.plist", 0o644, info),
        (f"{CCB}/SettingsIcon@2x.png", 0o644, (ROOT / "CC/Resources/SettingsIcon@2x.png").read_bytes()),
        (f"{CCB}/SettingsIcon@3x.png", 0o644, (ROOT / "CC/Resources/SettingsIcon@3x.png").read_bytes()),
        (f"{CCB}/glyph@2x.png", 0o644, (ROOT / "CC/Resources/glyph@2x.png").read_bytes()),
        (f"{CCB}/glyph@3x.png", 0o644, (ROOT / "CC/Resources/glyph@3x.png").read_bytes()),
        (f"{CCB}/icon@2x.png", 0o644, (ROOT / "CC/Resources/icon@2x.png").read_bytes()),
        (f"{CCB}/icon@3x.png", 0o644, (ROOT / "CC/Resources/icon@3x.png").read_bytes()),
        (f"{CCB}/Icon@2x.png", 0o644, (ROOT / "CC/Resources/Icon@2x.png").read_bytes()),
        (f"{CCB}/Icon@3x.png", 0o644, (ROOT / "CC/Resources/Icon@3x.png").read_bytes()),
        (f"{CCB}/AppIcon@2x.png", 0o644, (ROOT / "CC/Resources/AppIcon@2x.png").read_bytes()),
        (f"{CCB}/AppIcon@3x.png", 0o644, (ROOT / "CC/Resources/AppIcon@3x.png").read_bytes()),
        (f"{CCB}/icon.png", 0o644, (ROOT / "CC/Resources/icon.png").read_bytes()),
        (f"{CCB}/Icon.png", 0o644, (ROOT / "CC/Resources/Icon.png").read_bytes()),
    ])
    deb = b"!<arch>\n" + ar_member("debian-binary", b"2.0\n")
    deb += ar_member("control.tar.gz", archive(scripts))
    deb += ar_member("data.tar.gz", archive(payload))
    output.mkdir(parents=True, exist_ok=True)
    path = output / f"com.jiong.respring.tweak_{version}_iphoneos-arm64.deb"
    path.write_bytes(deb)
    return path

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tweak", type=Path, required=True)
    parser.add_argument("--cc", type=Path, required=True)
    parser.add_argument("--output", type=Path, default=ROOT / "dist")
    args = parser.parse_args()
    print(package(args.tweak, args.cc, args.output))
