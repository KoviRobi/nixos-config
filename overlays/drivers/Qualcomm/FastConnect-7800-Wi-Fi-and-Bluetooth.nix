{
  stdenv,
  requireFile,
  binwalk,
  dtc,
  xz,
}:
stdenv.mkDerivation {
  pname = "Qualcomm FastConnect 7800 Wi-Fi and Bluetooth Driver";
  version = "1.0.4610.7600_A13";
  src = requireFile {
    url = "https://www.dell.com/support/product-details/en-uk/product/inspiron-14-7441-laptop/drivers";
    name = "Qualcomm-FastConnect-7800-Wi-Fi-and-Bluetooth-Driver_4T9JF_WINARM64_1.0.4652.7700_A14.EXE";
    sha256 = "6dc952147e1f6f3eee1264ec28c8d29488de4328091b7e66dd3ddbb9fc0b9307";
  };
  nativeBuildInputs = [
    binwalk
    dtc
    xz
  ];
  unpackPhase = ''
    mkdir -p extracted/
    binwalk --extract --matryoshka $src --directory extracted/
  '';
  installPhase = ''
    mkdir -p $out/lib/firmware/qcom/x1e80100/dell/inspiron-14-plus-7441/
    find extracted/ -type f -exec \
      mv {} $out/lib/firmware/qcom/x1e80100/dell/inspiron-14-plus-7441/ \;
  '';
}
