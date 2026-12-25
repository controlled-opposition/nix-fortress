{ config, lib, ... }:
let
  inherit (config.programs.tf2) hitSound killSound;
  names = import ./names.nix;
  toCfg = import ../cvars.nix { inherit config lib; };

  # A file replaces the default sound, which is number 0.
  isSound = sound: name: name == sound;
  toNumber = sound: lib.lists.findFirstIndex (isSound sound) 0 names;

  files = {
    "nix-fortress/sound/ui/hitsound.wav" = hitSound.sound;
    "nix-fortress/sound/ui/killsound.wav" = killSound.sound;
  };
in
{
  imports = [ ./options.nix ];

  config.programs.tf2 = {
    custom = lib.attrsets.filterAttrs (_: sound: !builtins.elem sound ([ null ] ++ names)) files;

    cfg = toCfg {
      tf_dingalingaling = hitSound.enable;
      tf_dingalingaling_effect = lib.trivial.mapNullable toNumber hitSound.sound;
      tf_dingaling_volume = hitSound.volume;
      tf_dingaling_pitchmindmg = hitSound.pitch.lowDamage;
      tf_dingaling_pitchmaxdmg = hitSound.pitch.highDamage;

      tf_dingalingaling_lasthit = killSound.enable;
      tf_dingalingaling_last_effect = lib.trivial.mapNullable toNumber killSound.sound;
      tf_dingaling_lasthit_volume = killSound.volume;
      tf_dingaling_lasthit_pitchmindmg = killSound.pitch.lowDamage;
      tf_dingaling_lasthit_pitchmaxdmg = killSound.pitch.highDamage;
    };
  };
}
