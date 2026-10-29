{
  lib,
  stdenvNoCC,
  fetchurl,
}:

# Prebuilt upstream release: building from source needs a newer Rust toolchain,
# git crate patches and a pnpm UI build. The binary is statically linked, so it
# runs on NixOS without patching.
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "agentgateway";
  version = "1.7.0";

  src = fetchurl {
    url = "https://github.com/agentgateway/agentgateway/releases/download/v${finalAttrs.version}/agentgateway-linux-arm64";
    hash = "sha256-hXJKFdyfUXn7bi/YWwui1P6lbdKJq7i/j++tw76ouJ4=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/agentgateway
    runHook postInstall
  '';

  meta = {
    description = "Proxy for agentic AI traffic (LLM, MCP and A2A)";
    homepage = "https://github.com/agentgateway/agentgateway";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-linux" ];
    mainProgram = "agentgateway";
  };
})
