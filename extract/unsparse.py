#!/usr/bin/env python3
"""Minimal Android sparse image -> raw ext4 converter.

Pure Python, no external tools. Handles the standard sparse format
(magic 0xed26ff3a) with chunk types RAW / FILL / DONT_CARE / CRC32.
"""
import struct
import sys

SPARSE_MAGIC = 0xED26FF3A
CHUNK_RAW = 0xCAC1
CHUNK_FILL = 0xCAC2
CHUNK_DONT_CARE = 0xCAC3
CHUNK_CRC32 = 0xCAC4


def unsparse(src_path, dst_path):
    with open(src_path, 'rb') as f:
        header = f.read(28)
        if len(header) < 28:
            raise SystemExit('file too short')
        (magic, major, minor, file_hdr_sz, chunk_hdr_sz,
         blk_sz, total_blks, total_chunks, _csum) = struct.unpack('<IHHHHIIII', header)

        if magic != SPARSE_MAGIC:
            raise SystemExit(
                'not a sparse image: magic %#x (offset 0x438 magic is %s)'
                % (magic, 'ext4' if False else 'n/a'))

        print('sparse: blk_sz=%d total_blks=%d total_chunks=%d' %
              (blk_sz, total_blks, total_chunks))
        print('expected output: %.1f MB' % (total_blks * blk_sz / 1024 / 1024))

        # skip any extra bytes in the file header
        if file_hdr_sz > 28:
            f.read(file_hdr_sz - 28)

        out = open(dst_path, 'wb')
        written = 0
        zero_block = b'\x00' * blk_sz

        for i in range(total_chunks):
            ch = f.read(12)
            if len(ch) < 12:
                raise SystemExit('truncated chunk header at chunk %d' % i)
            ctype, _res, chunk_sz, total_sz = struct.unpack('<HHII', ch)

            # skip extra chunk header bytes
            if chunk_hdr_sz > 12:
                f.read(chunk_hdr_sz - 12)

            payload = total_sz - chunk_hdr_sz

            if ctype == CHUNK_RAW:
                remaining = chunk_sz * blk_sz
                while remaining > 0:
                    buf = f.read(min(1024 * 1024, remaining))
                    if not buf:
                        raise SystemExit('unexpected EOF in RAW chunk %d' % i)
                    out.write(buf)
                    written += len(buf)
                    remaining -= len(buf)

            elif ctype == CHUNK_FILL:
                fill = f.read(4)
                if len(fill) < 4:
                    raise SystemExit('truncated FILL at chunk %d' % i)
                buf = fill * (blk_sz // 4)
                for _ in range(chunk_sz):
                    out.write(buf)
                written += chunk_sz * blk_sz

            elif ctype == CHUNK_DONT_CARE:
                for _ in range(chunk_sz):
                    out.write(zero_block)
                written += chunk_sz * blk_sz

            elif ctype == CHUNK_CRC32:
                f.read(payload)

            else:
                raise SystemExit('unknown chunk type %#x at chunk %d' % (ctype, i))

            if (i + 1) % 200 == 0:
                print('  chunk %d/%d  %.0f MB written' %
                      (i + 1, total_chunks, written / 1024 / 1024))

        out.close()
        print('done: %d bytes (%.1f MB)' % (written, written / 1024 / 1024))
        return written


if __name__ == '__main__':
    if len(sys.argv) != 3:
        raise SystemExit('usage: unsparse.py <sparse.img> <raw.img>')
    unsparse(sys.argv[1], sys.argv[2])
