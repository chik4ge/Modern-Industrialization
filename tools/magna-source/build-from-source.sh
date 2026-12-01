#!/usr/bin/env bash
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
tools="$repo/tools/magna-source"
work="$repo/.gradle/source-dependencies"
mkdir -p "$work"

checkout() {
    local dir="$1" url="$2" revision="$3"
    if [ ! -d "$dir/.git" ]; then
        git clone --quiet --no-checkout "$url" "$dir"
        git -C "$dir" checkout --quiet --detach "$revision"
    elif [ -n "$(git -C "$dir" status --porcelain)" ]; then
        echo "Refusing to overwrite modified source checkout: $dir" >&2
        exit 1
    fi
    git -C "$dir" checkout --quiet --detach "$revision"
    test "$(git -C "$dir" rev-parse HEAD)" = "$revision"
}
checkout "$work/omega-src" https://github.com/Draylar/omega-config.git 48f5962f57093c59c9c92a119eda9c84dd4a6952
checkout "$work/magna-src" https://github.com/Draylar/magna.git be66d62ccf516701adb5981bfc0372776d675f11

mkdir -p "$work/omega-build"
cp "$tools/settings.gradle" "$work/omega-build/settings.gradle"
cp "$tools/omega.gradle" "$work/omega-build/build.gradle"
bash "$repo/gradlew" -p "$work/omega-build" --no-daemon remapJar -PomegaSource="$work/omega-src"

omega="$work/omega-repository/com/github/Draylar/omega-config/omega-config-base/1.0.8-1.17"
mkdir -p "$omega"
cp "$work/omega-build/build/libs/omega-config-base-1.0.8.jar" "$omega/omega-config-base-1.0.8-1.17.jar"
cat > "$omega/omega-config-base-1.0.8-1.17.pom" <<'EOF'
<project xmlns="http://maven.apache.org/POM/4.0.0"><modelVersion>4.0.0</modelVersion><groupId>com.github.Draylar.omega-config</groupId><artifactId>omega-config-base</artifactId><version>1.0.8-1.17</version></project>
EOF
OMEGA_LOCAL_MAVEN="$work/omega-repository" bash "$work/magna-src/gradlew" -p "$work/magna-src" --no-daemon clean assemble --init-script "$tools/magna-init.gradle"

magna="$work/repository/local/mi/bundled/magna/1.10.1+1.20.1"
mkdir -p "$magna"
cp "$work/magna-src/build/libs/magna-src-1.10.1+1.20.1.jar" "$magna/magna-1.10.1+1.20.1.jar"
cat > "$magna/magna-1.10.1+1.20.1.pom" <<'EOF'
<project xmlns="http://maven.apache.org/POM/4.0.0"><modelVersion>4.0.0</modelVersion><groupId>local.mi.bundled</groupId><artifactId>magna</artifactId><version>1.10.1+1.20.1</version></project>
EOF
MI_VERSION=1.8.6 bash "$repo/gradlew" -p "$repo" --no-daemon clean assemble -PmagnaSourceRepo="$work/repository"
