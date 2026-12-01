#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then
  echo "Usage: $0 /path/to/original-1.8.6.jar /path/to/output.jar" >&2
  exit 2
fi
original=$(realpath "$1")
output=$(realpath -m "$2")
if [ "$original" = "$output" ]; then
  echo "Input and output must be different files" >&2
  exit 2
fi
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
python3 - "$original" "$here/libs" <<'PY'
import hashlib, os, sys, zipfile
source, libs = sys.argv[1:]
with open(source, 'rb') as f:
    digest = hashlib.file_digest(f, 'sha256').hexdigest()
if digest != 'a82a4e2bd76f9625cf398e555f4c6b6aea696e7d40d2422ba1a7d3909476370b':
    raise SystemExit('Unexpected original JAR: check that it matches the server 1.8.6 JAR')
os.makedirs(libs, exist_ok=True)
with zipfile.ZipFile(source) as z:
    for name in z.namelist():
        if name.startswith('META-INF/jars/') and name.endswith('.jar'):
            with open(os.path.join(libs, os.path.basename(name)), 'wb') as f:
                f.write(z.read(name))
PY
"$repo/gradlew" -p "$here" --no-daemon remapJar -PmiJar="$original"
python3 - "$original" "$here/build/libs/mi-pipe-recovery-patch-1.8.6.jar" "$output" <<'PY'
import sys, zipfile
original, patch, output = sys.argv[1:]
prefixes = ('aztech/modern_industrialization/pipes/api/PipeNetworkManager',
            'aztech/modern_industrialization/pipes/impl/PipeBlockEntity',
            'aztech/modern_industrialization/pipes/impl/PipeItem')
with zipfile.ZipFile(original) as source, zipfile.ZipFile(patch) as replacement:
    classes = {i.filename: replacement.read(i) for i in replacement.infolist() if i.filename.endswith('.class')}
    expected = {i.filename for i in source.infolist() if i.filename.startswith(prefixes) and i.filename.endswith('.class')}
    if set(classes) != expected or not classes:
        raise SystemExit('Unexpected patch class set; refusing to assemble JAR')
    if any(i.filename.upper().startswith('META-INF/') and i.filename.upper().endswith(('.SF', '.RSA', '.DSA')) for i in source.infolist()):
        raise SystemExit('Original JAR is signed; refusing to alter it')
    with zipfile.ZipFile(output, 'w') as dest:
        dest.comment = source.comment
        for i in source.infolist():
            dest.writestr(i, classes.get(i.filename, source.read(i)))
print('Created:', output)
PY
