import 'package:flutter/material.dart';

/// The two characters that ship with the app.
enum AvatarKind {
  male('Male', 'male', Icons.man_rounded),
  female('Female', 'female', Icons.woman_rounded);

  const AvatarKind(this.label, this.folder, this.icon);

  final String label;
  final String folder;
  final IconData icon;
}

/// Every animation that exists for both characters.
enum AvatarAction {
  standing('Idle', 'standing', Icons.accessibility_new_rounded),
  walking('Walk', 'walking', Icons.directions_walk_rounded),
  running('Run', 'running', Icons.directions_run_rounded),
  jumping('Jump', 'jumping', Icons.arrow_upward_rounded),
  dancing('Dance', 'dancing', Icons.music_note_rounded);

  const AvatarAction(this.label, this.file, this.icon);

  final String label;
  final String file;
  final IconData icon;

  /// Asset path of the .glb model for [kind] performing this action.
  String assetFor(AvatarKind kind) => 'assets/${kind.folder}/$file.glb';
}
