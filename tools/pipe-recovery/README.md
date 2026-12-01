# Experimental pipe recovery build

This patch targets MI 1.8.6 on Fabric 1.20.1. It attempts to reattach an unloaded network entry when a pipe is placed at a position whose pipe block entity no longer contains a corresponding node. It does not establish the root cause of the observed rendering issue, and has not been verified in a running game.

The main Gradle build has updated dependency sources and can be built with `MI_VERSION=1.8.6 ./gradlew clean assemble`. The full build uses a newer KubeJS only as a development dependency; KubeJS is not bundled. By default Magna is extracted from the checksum-verified upstream 1.8.6 release; see `tools/magna-source/README.md` for a build from its GitHub source. PlayerAbilityLib is fetched from its official Maven repository. The following alternative compiles the modified classes with Java 17 and Fabric Loom, then replaces them in the exact original 1.8.6 JAR used on the server. It preserves the original mod ID, version, resources, and bundled dependencies. Python 3.11 or later, network access and the original JAR (SHA-256 `a82a4e2bd76f9625cf398e555f4c6b6aea696e7d40d2422ba1a7d3909476370b`) are required:

```sh
bash tools/pipe-recovery/build-patch.sh /path/to/original.jar /path/to/MI-pipe-recovery.jar
```

Back up the world before trying the experimental JAR. Replace the original JAR rather than loading both. This is not a deployment instruction: installation and a server restart must be planned separately.
