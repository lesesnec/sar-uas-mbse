"""Extract the payload of a .conda package (zip of zstd-compressed tarballs)."""
import io
import sys
import tarfile
import zipfile

import zstandard

pkg, dest = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(pkg) as z:
    for name in z.namelist():
        if name.startswith("pkg-") and name.endswith(".tar.zst"):
            with z.open(name) as raw, zstandard.ZstdDecompressor().stream_reader(raw) as r:
                with tarfile.open(fileobj=r, mode="r|") as t:
                    t.extractall(dest, filter="data")
