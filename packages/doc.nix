{
  runCommand,
  fetchurl,
  python3,
  rustfmt,
}:
let
  picoSdkDoc = fetchurl {
    url = "https://pip-assets.raspberrypi.com/categories/609-microcontroller-boards/documents/RP-009085-KB-2-raspberry-pi-pico-c-sdk.pdf";
    hash = "sha256-k9O++6yMB7+ghwRDfykGDtQQDK1b0lbUGp1fvj+C+jE=";
  };
in
runCommand "generate-doc"
  {
    nativeBuildInputs = [
      (python3.withPackages (p: with p; [ pdfplumber ]))
      rustfmt
    ];
  }
  ''
    mkdir -p $out

    # scrape documentation from the pdf
    python3 ${../scrape_doc.py} ${picoSdkDoc} $out/doc.rs 2>/dev/null
  ''
