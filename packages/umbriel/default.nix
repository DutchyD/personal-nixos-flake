{ umbriel }:

umbriel.overrideAttrs (old: {
  # Adds the commands and pointer events with which Hearth tiles windows.
  patches = (old.patches or [ ]) ++ [ ./window-geometry.patch ];
})
