{ umbriel }:

umbriel.overrideAttrs (old: {
  # Adds window-set-geometry and window-grab, with which Hearth tiles windows.
  patches = (old.patches or [ ]) ++ [ ./window-geometry.patch ];
})
