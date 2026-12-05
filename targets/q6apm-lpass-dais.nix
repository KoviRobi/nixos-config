{
  lib,
  stdenv,
  kernel,
  kernelModuleMakeFlags,
}:

stdenv.mkDerivation {
  pname = "q6apm-lpass-dais";
  version = kernel.version;

  __structuredAttrs = true;
  strictDeps = true;
  enableParallelBuilding = true;

  src = kernel.src;
  sourceRoot = "source";
  patches = [ ./patches/q6apm-reset-codec-dma-channel-map.patch ];

  nativeBuildInputs = kernel.moduleBuildDependencies;
  hardeningDisable = [
    "format"
    "pic"
  ];
  makeFlags = kernelModuleMakeFlags;

  unpackPhase = ''
    runHook preUnpack
    mkdir source
    tar -xf "$src" -C source --strip-components=1 --wildcards \
      '*/sound/soc/qcom/qdsp6/*.h' \
      '*/sound/soc/qcom/qdsp6/q6apm-lpass-dais.c' \
      '*/sound/soc/qcom/common.h'
    runHook postUnpack
  '';

  buildPhase = ''
    runHook preBuild
    moduleDir="$PWD/sound/soc/qcom/qdsp6"
    printf 'obj-m += q6apm-lpass-dais.o\n' > "$moduleDir/Makefile"
    make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build \
      M="$moduleDir" "''${makeFlags[@]}" -j"$NIX_BUILD_CORES" modules
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build \
      M="$PWD/sound/soc/qcom/qdsp6" "''${makeFlags[@]}" \
      INSTALL_MOD_PATH="$out" INSTALL_MOD_DIR=updates modules_install
    runHook postInstall
  '';

  meta = {
    description = "Qualcomm AudioReach codec DMA driver with the microphone channel-map fix";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
  };
}
