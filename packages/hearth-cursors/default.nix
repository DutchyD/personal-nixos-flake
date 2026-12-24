{
  lib,
  stdenvNoCC,
  librsvg,
  xcursorgen,
}:

let
  themeName = "Hearth";

  # Artwork has a margin for its shadow: 32 units of it make up a cursor of size 24.
  artworkSize = 32;
  nominalSizes = [
    24
    30
    36
    48
    72
  ];

  frameCount = 30;
  frameMilliseconds = 40;

  center = [
    16
    16
  ];
  arrowTip = [
    3
    2
  ];

  arrowWith = glyph: {
    parts = [
      "arrow"
      "badge"
      glyph
    ];
    hotspot = arrowTip;
  };
  turnedPart = part: angle: hotspot: {
    parts = [ part ];
    inherit angle hotspot;
  };

  cursors = {
    default = {
      parts = [
        "tail-cog"
        "arrow"
      ];
      hotspot = arrowTip;
    };
    progress = {
      parts = [
        "tail-cog"
        "arrow"
      ];
      hotspot = arrowTip;
      isAnimated = true;
    };
    wait = {
      parts = [
        "large-cog"
        "small-cog"
      ];
      hotspot = center;
      isAnimated = true;
    };

    alias = arrowWith "glyph-link";
    context-menu = arrowWith "glyph-menu";
    copy = arrowWith "glyph-plus";
    help = arrowWith "glyph-question";
    no-drop = arrowWith "glyph-forbidden";

    pointer = {
      parts = [ "pointing-hand" ];
      hotspot = [
        12
        3
      ];
    };
    openhand = {
      parts = [ "open-hand" ];
      hotspot = center;
    };
    closedhand = {
      parts = [ "closed-hand" ];
      hotspot = center;
    };

    text = turnedPart "text-beam" 0 center;
    vertical-text = turnedPart "text-beam" 90 center;
    crosshair = turnedPart "crosshair" 0 center;
    cell = turnedPart "plus" 0 center;
    x-cursor = turnedPart "plus" 45 center;
    not-allowed = turnedPart "forbidden" 0 center;

    size_hor = turnedPart "double-arrow" 0 center;
    size_fdiag = turnedPart "double-arrow" 45 center;
    size_ver = turnedPart "double-arrow" 90 center;
    size_bdiag = turnedPart "double-arrow" 135 center;
    fleur = turnedPart "four-arrows" 0 center;
    col-resize = turnedPart "split-arrow" 0 center;
    row-resize = turnedPart "split-arrow" 90 center;

    right_side = turnedPart "edge-arrow" 0 [
      28
      16
    ];
    bottom_side = turnedPart "edge-arrow" 90 [
      16
      28
    ];
    left_side = turnedPart "edge-arrow" 180 [
      4
      16
    ];
    top_side = turnedPart "edge-arrow" 270 [
      16
      4
    ];
    bottom_right_corner = turnedPart "corner-arrow" 0 [
      27
      27
    ];
    bottom_left_corner = turnedPart "corner-arrow" 90 [
      5
      27
    ];
    top_left_corner = turnedPart "corner-arrow" 180 [
      5
      5
    ];
    top_right_corner = turnedPart "corner-arrow" 270 [
      27
      5
    ];

    right-arrow = turnedPart "single-arrow" 0 [
      29
      16
    ];
    down-arrow = turnedPart "single-arrow" 90 [
      16
      29
    ];
    left-arrow = turnedPart "single-arrow" 180 [
      3
      16
    ];
    up-arrow = turnedPart "single-arrow" 270 [
      16
      3
    ];

    zoom-in = {
      parts = [
        "magnifier"
        "lens-plus"
      ];
      hotspot = [
        13
        13
      ];
    };
    zoom-out = {
      parts = [
        "magnifier"
        "lens-minus"
      ];
      hotspot = [
        13
        13
      ];
    };
    pencil = turnedPart "pen" 0 [
      4
      28
    ];
    color-picker = turnedPart "pipette" 0 [
      4
      28
    ];
  };

  # The names that programs use for the same cursor. The hashes are how old X11 programs ask for theirs.
  aliases = {
    alias = [
      "link"
      "3085a0e285430894940527032f8b26df"
      "640fb0e74195791501fd1ed57b41487f"
      "a2a266d0498c3104214a47bd64ab0fc8"
    ];
    cell = [ "plus" ];
    closedhand = [
      "dnd-move"
      "dnd-none"
      "grabbing"
      "move"
      "4498f0e0c1937ffe01fd06f973665830"
      "9081237383d90e509aa00f00170e968f"
      "fcf21c00b30f7e3f83fe0dfd12e71cff"
    ];
    col-resize = [ "split_h" ];
    context-menu = [ "dnd-ask" ];
    copy = [
      "dnd-copy"
      "1081e37283d90000800003c07f3ef6bf"
      "6407b0e94181790501fd1e167b474872"
      "b66166c04f8c3109214a4fbd64a50fc8"
    ];
    crosshair = [ "cross" ];
    default = [
      "arrow"
      "left_ptr"
      "right_ptr"
      "size-bdiag"
      "size-fdiag"
      "size-hor"
      "size-ver"
      "top_left_arrow"
      "wayland-cursor"
    ];
    fleur = [
      "all-resize"
      "all-scroll"
      "size_all"
    ];
    help = [
      "left_ptr_help"
      "question_arrow"
      "whats_this"
      "5c6cd98b3f3ebcb1f9c7f1c204630408"
      "d9ce0ab605698f320427677b458ad60b"
    ];
    no-drop = [
      "dnd-no-drop"
      "forbidden"
    ];
    not-allowed = [
      "circle"
      "crossed_circle"
      "03b6e0fcb3499374a867c041f52298f0"
    ];
    openhand = [ "grab" ];
    pencil = [ "draft" ];
    pointer = [
      "hand1"
      "hand2"
      "pointing_hand"
      "9d800788f1b08800ae810202380a0822"
      "e29285e634086352946a0e7090d73106"
    ];
    progress = [
      "half-busy"
      "left_ptr_watch"
      "00000000000000020006000e7e9ffc3f"
      "08e8e1c95fe2fc01f976f1e063a24ccd"
      "3ecb610c1bf2410f44200f48c40d3599"
    ];
    row-resize = [ "split_v" ];
    size_bdiag = [
      "ne-resize"
      "nesw-resize"
      "sw-resize"
    ];
    size_fdiag = [
      "nw-resize"
      "nwse-resize"
      "se-resize"
    ];
    size_hor = [
      "e-resize"
      "ew-resize"
      "h_double_arrow"
      "sb_h_double_arrow"
      "w-resize"
    ];
    size_ver = [
      "n-resize"
      "ns-resize"
      "s-resize"
      "sb_v_double_arrow"
      "v_double_arrow"
      "00008160000006810000408080010102"
    ];
    text = [
      "ibeam"
      "xterm"
    ];
    up-arrow = [ "center_ptr" ];
    wait = [ "watch" ];
    x-cursor = [ "pirate" ];
  };

  drawCursor =
    name:
    {
      parts,
      hotspot,
      angle ? 0,
      isAnimated ? false,
    }:
    lib.escapeShellArgs (
      [
        "draw_cursor"
        name
        angle
        (if isAnimated then frameCount else 1)
      ]
      ++ hotspot
      ++ map (part: "parts/${part}.svg") parts
    );

  linkAliases =
    name:
    lib.concatMapStringsSep "\n" (
      alias: "ln -s ${name} $out/share/icons/${themeName}/cursors/${alias}"
    );
in
stdenvNoCC.mkDerivation {
  pname = "hearth-cursors";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./frame.svg
      ./parts
    ];
  };

  nativeBuildInputs = [
    librsvg
    xcursorgen
  ];

  buildPhase = ''
    runHook preBuild

    mkdir cursors images

    # Arguments: name, angle, number of frames, hotspot x and y, and the parts from back to front.
    draw_cursor() {
      local name=$1 angle=$2 frames=$3 hotspot_x=$4 hotspot_y=$5 frame size pixels image
      shift 5
      for ((frame = 0; frame < frames; frame++)); do
        sed -e '/@parts@/{' -e 'r /dev/stdin' -e 'd' -e '}' frame.svg < <(cat "$@") |
          sed \
            -e "s/@angle@/$angle/" \
            -e "s/@turn@/$((90000 * frame / frames))e-3/" \
            -e "s/@counterturn@/-$((135000 * frame / frames))e-3/" \
            > "images/$name-$frame.svg"
        for size in ${toString nominalSizes}; do
          pixels=$((size * 4 / 3))
          image=images/$name-$frame-$size.png
          rsvg-convert --width $pixels --height $pixels "images/$name-$frame.svg" --output "$image"
          echo "$size $((hotspot_x * pixels / ${toString artworkSize})) $((hotspot_y * pixels / ${toString artworkSize})) $image ${toString frameMilliseconds}"
        done
      done > "images/$name.conf"
      xcursorgen "images/$name.conf" "cursors/$name"
    }

    ${lib.concatStringsSep "\n" (lib.mapAttrsToList drawCursor cursors)}

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    theme=$out/share/icons/${themeName}
    mkdir -p "$theme"
    cp -r cursors "$theme"
    printf '%s\n' '[Icon Theme]' 'Name=${themeName}' 'Comment=Brass and ember cursors' > "$theme/index.theme"
    ${lib.concatStringsSep "\n" (lib.mapAttrsToList linkAliases aliases)}

    runHook postInstall
  '';

  meta = {
    description = "Steampunk cursor theme that matches Hearth";
    platforms = lib.platforms.linux;
  };
}
