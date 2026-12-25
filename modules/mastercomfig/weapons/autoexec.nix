{ lib, chosen }:
lib.strings.optionalString (chosen != [ ]) ''
  cl_crosshair_file ""
  crosshair 1
''
