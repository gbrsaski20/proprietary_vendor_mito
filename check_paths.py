import os
import re

mk = open('mito-vendor-blobs.mk').read()

refs = []
for line in mk.splitlines():
    if line.strip().startswith('#'):
        continue
    for m in re.finditer(r'\$\((PLIB|LOCAL_PATH)\)/[A-Za-z0-9_./-]+', line):
        refs.append(m.group(0))

missing = []
for r in refs:
    p = r.replace('$(PLIB)', 'proprietary/lib').replace('$(LOCAL_PATH)', '.')
    if not os.path.exists(p):
        missing.append(p)

print('paths referenced :', len(refs))
print('missing on disk  :', len(missing))
for p in missing:
    print('   MISSING', p)

# also verify every .so on disk is actually referenced by the bulk rule
bulk = 'find-copy-subdir-files' in mk
ondisk = sorted(
    f for f in os.listdir('proprietary/lib')
    if f.endswith('.so')
)
named = set()
for r in refs:
    base = os.path.basename(r.replace('$(PLIB)', 'proprietary/lib'))
    named.add(base)

print()
print('lib/*.so on disk :', len(ondisk))
print('covered by bulk  :', bulk)
uncov = [f for f in ondisk if f not in named]
print('top-level .so needing the bulk rule:', len(uncov))
