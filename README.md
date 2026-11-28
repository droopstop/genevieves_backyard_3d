# Genevieve's Backyard 3D

A Godot 4 game with a playable backyard and cottage, a third-person orbit camera, replayable activities, and a steerable Hippity Hop ride. The playset has a working slide, swing, and clubhouse.

Open `project.godot` in Godot and press **F6** to play the open backyard scene or **F5** to run the project. To launch from a terminal in this directory, run `godot --editor --path .`.
For the Linux build and sideload steps, see [Xbox Developer Mode](platforms/xbox/README.md).


| Action | Keyboard and mouse | Xbox controller |
|---|---|---|
| Walk or steer the Hippity Hop | WASD or arrow keys | Left stick or D-pad |
| Look | Mouse | Right stick |
| Interact with a nearby activity | E | A |
| Get off the Hippity Hop | Esc | B |
| Twirl | T | X |
| Release or recapture mouse | Esc or click the game window | |

The **Food Garden** has flowers to water, carrots to harvest, and a ladybug to find. In **Birdsong Garden**, fill the bird bath, dig with the shovel, pull weeds, explore the bushes, and hang from the big tree. Activities with several steps show how many are left. Press the interact button again when Genevieve is ready for the next step.

On **the deck**, water the potted flowers, set three places at the patio table, and ring the wind chimes. At **the firepit**, gather sticks, make a layered s’more, or try the rocking bench, chair swing, and lounger.

Stitch wanders the lawn, and cows visit from the barn. Walk up to one and interact to pet it.

Talk to **Mommy, Daddy, Pappy, or Gigi** for 54 original outdoor missions, or visit **Pops** in his recliner for his six missions. The mission card shows the current giver and step. Talking to a different relative switches to their mission, and each relative keeps your progress until you return. Mommy visits from the cottage, and Pappy comes to the firepit when Genevieve is nearby.

The **Space Crate** is beside the firepit. It flies to the planet needed by the current mission, or cycles through Mars, Saturn, and Neptune during free play. Walk over all ten treasures to complete a hunt, then approach the return crate and interact. **Esc** or **Xbox B** also returns you to the yard.

Approach the teal **Cottage** door and press **E** or **Xbox A**. Downstairs, visit Pops, sit on the sofa, or steer the cream-and-pink pony. The staircase on the left leads to four rooms from the original Roku house.

- **Genevieve’s bedroom** has a bed to make, a narrated picture book, and eleven outfits to choose from.
- **Genevieve’s playroom** has the dollhouse, pretend kitchen, and rainbow whiteboard.
- **The bonus room** has the narrated couch story, wooden rainbow puzzle, and twinkling Christmas tree.
- **Mommy and Daddy’s room** has a bed to make, narrated family pictures, flowers to arrange, and an exercise bike to sit on.

Walk up to the furnishings to start. Move away to stop reading or stand up. **Xbox B** or **Esc** goes back a room or floor, and the downstairs door leads to the yard. The rooms reset when you leave them. Your chosen outfit and family missions carry across visits while the game is open.

Edit the yard layout in `scenes/backyard_geometry.tscn`, the character art in `scenes/genevieve_model.tscn`, and the player and camera in `scenes/genevieve.tscn`. The scene and scripts use the Compatibility renderer.

The activity narration clips come from the original Genevieve's Backyard Roku project. They were generated offline with Piper using the Lessac voice.

**Cow sound credit.** “Mudchute cow 1.ogg” by Secretlondon, recorded at Mudchute City Farm. The bundled WAV is a mono, normalized adaptation from the Roku game. Both are licensed [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). [Source recording](https://commons.wikimedia.org/wiki/File:Mudchute_cow_1.ogg).

**Music credit.** Tchaikovsky, “Swan Lake Op. 20, No. 10: Scène,” 1933 CHARM–HMV recording, public domain. [Source recording](https://commons.wikimedia.org/wiki/File:Tchaikovsky_Swan_Lake_Op.20_No.10._Sc%C3%A8ne.ogg).
