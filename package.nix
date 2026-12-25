{
  lib,
  appimageTools,
  fetchurl,
  symlinkJoin,
  makeWrapper,
  makeDesktopItem,
  writeShellScript,
  stdenv,
  coreutils,
  jq,
  vlc,
  libGL,
  mesa,
  libdrm,
  alsa-lib,
  libpulseaudio,
  pipewire,
  nss,
  nspr,
  gtk3,
  dbus,
  libxkbcommon,
  libx11,
  libxext,
  libxrender,
  libxtst,
  libxi,
  libxrandr,
  libxcursor,
}:

let
  pname = "murglar";
  version = "6.12.167"; # UPDATE_VERSION

  sources = {
    x86_64-linux = {
      url = "https://github.com/badmannersteam/murglar-downloads/releases/download/Murglar-Desktop-6.12.167/Murglar-Desktop-6.12.167-linux-x64.appimage"; # UPDATE_URL_X86
      hash = "sha256-ZDlqVw51OumYbbTxy8n28Khe7bq04FFt8u/m2NDXzD4="; # UPDATE_HASH_X86
    };
  };

  system = stdenv.hostPlatform.system;
  selectedSource =
    sources.${system} or (throw "Архитектура ${system} не поддерживается этим пакетом");

  src = fetchurl {
    url = selectedSource.url;
    hash = selectedSource.hash;
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };

  desktopItem = makeDesktopItem {
    name = pname;
    exec = "${pname} %U";
    icon = pname;
    comment = "Music streaming and downloader";
    desktopName = "Murglar";
    categories = [
      "AudioVideo"
      "Audio"
    ];
    mimeTypes = [ "x-scheme-handler/murglar" ];
    startupWMClass = "Murglar";
  };

  updateVlcConfig = writeShellScript "murglar-update-vlc-config" ''
    export PATH="${
      lib.makeBinPath [
        coreutils
        jq
      ]
    }:$PATH"

    CONFIG_DIR="''${XDG_CONFIG_HOME:-$HOME/.config}/Murglar/data/config/preferences"
    CONFIG_FILE="$CONFIG_DIR/murglar.json"
    VLC_LIB="${vlc}/lib"

    mkdir -p "$CONFIG_DIR"

    if [ -s "$CONFIG_FILE" ]; then
      CURRENT_VLC="$(jq -r '.custom_vlc_path // empty' "$CONFIG_FILE" 2>/dev/null || true)"
      if [ "$CURRENT_VLC" != "$VLC_LIB" ]; then
        TMP_FILE="$(mktemp "$CONFIG_DIR/.murglar.json.XXXXXX")"
        if jq --arg vlc "$VLC_LIB" '.custom_vlc_path = $vlc' "$CONFIG_FILE" > "$TMP_FILE" 2>/dev/null; then
          mv "$TMP_FILE" "$CONFIG_FILE"
        else
          rm -f "$TMP_FILE"
        fi
      fi
    else
      printf '{\n  "custom_vlc_path": "%s"\n}\n' "$VLC_LIB" > "$CONFIG_FILE"
    fi
  '';

  appimage = appimageTools.wrapType2 {
    inherit pname version src;
    extraPkgs = _: [
      vlc
      libGL
      mesa
      libdrm
      alsa-lib
      libpulseaudio
      pipewire
      nss
      nspr
      gtk3
      dbus
      libxkbcommon
      libx11
      libxext
      libxrender
      libxtst
      libxi
      libxrandr
      libxcursor
    ];
  };
in
symlinkJoin {
  name = "${pname}-${version}";
  paths = [ appimage ];

  nativeBuildInputs = [ makeWrapper ];

  postBuild = ''
    wrapProgram $out/bin/${pname} \
      --run "${updateVlcConfig}" \
      --set VLC_PLUGIN_PATH "${vlc}/lib/vlc/plugins"

    mkdir -p $out/share/applications
    cp ${desktopItem}/share/applications/* $out/share/applications/

    mkdir -p $out/share/icons/hicolor/256x256/apps
    cp -L ${appimageContents}/icon.png $out/share/icons/hicolor/256x256/apps/${pname}.png
  '';

  meta = {
    description = "Murglar Desktop — music streaming and downloader";
    homepage = "https://github.com/badmannersteam/murglar-downloads";
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}
