# Genevieve's Backyard 3D

A Godot 4 prototype with one backyard, a third-person orbit camera, replayable activities, and a steerable Hippity Hop ride. The playset has a working slide, swing, and clubhouse. The cottage exterior is scenery in this build.

Open `project.godot` in Godot and press **F6** to play the open backyard scene or **F5** to run the project. To launch from a terminal in this directory, run `godot --editor --path .`.

| Action | Keyboard and mouse | Xbox controller |
|---|---|---|
| Walk or steer the Hippity Hop | WASD or arrow keys | Left stick or D-pad |
| Look | Mouse | Right stick |
| Interact with a nearby activity | E | A |
| Get off the Hippity Hop | Esc | B |
| Release or recapture mouse | Esc or click the game window | |

The **Food Garden** has flowers to water, carrots to harvest, and a ladybug to find. In **Birdsong Garden**, fill the bird bath, dig with the shovel, pull weeds, explore the bushes, and hang from the big tree. Activities with several steps show how many are left. Press the interact button again when Genevieve is ready for the next step.

Edit the yard layout in `scenes/backyard_geometry.tscn`, the character art in `scenes/genevieve_model.tscn`, and the player and camera in `scenes/genevieve.tscn`. The scene and scripts use the Compatibility renderer.

The activity narration clips come from the original Genevieve's Backyard Roku project. They were generated offline with Piper using the Lessac voice.
