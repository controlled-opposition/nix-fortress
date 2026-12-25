{ lib, ... }:
let
  mkVolumeOption =
    event:
    lib.options.mkOption {
      type = lib.types.nullOr (lib.types.numbers.between 0 1);
      default = null;
      example = 0.8;
      description = "Volume of the ${event} sound. Null keeps the volume set in the game.";
    };

  mkPitchOption =
    event: damage:
    lib.options.mkOption {
      type = lib.types.nullOr (lib.types.numbers.between 1 255);
      default = null;
      example = 100;
      description = ''
        Pitch of the ${event} sound for ${damage}, where 100 is normal. Damage in
        between gets a pitch in between. Null keeps the pitch set in the game.
      '';
    };

  mkSoundOptions = event: {
    enable = lib.options.mkOption {
      type = lib.types.nullOr lib.types.bool;
      default = null;
      example = true;
      description = "Whether to play a ${event} sound. Null keeps the choice made in the game.";
    };

    sound = lib.options.mkOption {
      type = lib.types.nullOr (lib.types.either (lib.types.enum (import ./names.nix)) lib.types.path);
      default = null;
      example = lib.options.literalExpression "./sound.wav";
      description = ''
        One of the game's own sounds, or a 16-bit WAV file with a sample rate of
        44100, 22050 or 11025 Hz. Null keeps the sound chosen in the game.
      '';
    };

    volume = mkVolumeOption event;

    pitch = {
      lowDamage = mkPitchOption event "10 damage or less";
      highDamage = mkPitchOption event "150 damage or more";
    };
  };
in
{
  options.programs.tf2 = {
    hitSound = mkSoundOptions "hit";
    killSound = mkSoundOptions "kill";
  };
}
