# Building with Magna from GitHub source

The normal MI build uses the original Magna JAR from the checksum-verified MI 1.8.6 release. This alternative builds Magna and its Omega Config dependency from upstream source. It requires Git, Java 17, and access to GitHub and the Gradle/Fabric dependency repositories:

```sh
bash tools/magna-source/build-from-source.sh
```

The script checks out these fixed revisions into `.gradle/source-dependencies`:

- Magna `be66d62ccf516701adb5981bfc0372776d675f11` (1.10.1 + 1.20.1)
- Omega Config `48f5962f57093c59c9c92a119eda9c84dd4a6952` (tag 1.0.8-1.17)

Omega Config is compiled with a minimal Loom build because the old JitPack binary is unavailable. The local Omega JAR is used to build Magna, and the local Magna JAR is used by MI via `-PmagnaSourceRepo`. The final MI JAR is written to `build/libs/Modern-Industrialization-1.8.6.jar`.

Magna's class files matched the original release in our build. The rebuilt Omega Config JAR is not byte-for-byte identical to the release. Neither the rebuilt dependency nor the resulting MI JAR has been tested in a running game.
