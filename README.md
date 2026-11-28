# Genevieve's Backyard 3D

A Godot 4 prototype with one backyard, a third-person orbit camera, a replayable bubble activity, and a steerable Hippity Hop ride. The cottage and playset are scenery in this build.

Open `project.godot` in Godot and press **F6** to play the open backyard scene or **F5** to run the project. To launch from a terminal in this directory, run `godot --editor --path .`.

| Action | Keyboard and mouse | Xbox controller |
|---|---|---|
| Walk or steer the Hippity Hop | WASD or arrow keys | Left stick or D-pad |
| Look | Mouse | Right stick |
| Interact near the bottle or Hippity Hop | E | A |
| Get off the Hippity Hop | Esc | B |
| Release or recapture mouse | Esc or click the game window | |

Edit the yard layout in `scenes/backyard_geometry.tscn`, the character art in `scenes/genevieve_model.tscn`, and the player and camera in `scenes/genevieve.tscn`. The scene and scripts use the Compatibility renderer.

The bubble and Hippity Hop narration clips come from the original Genevieve's Backyard Roku project. They were generated offline with Piper using the Lessac voice.
