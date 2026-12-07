# Emberwick

A small browser platformer. Guide a flame spirit through two worlds, the Night Forest and Rainbow Reach, with ten paths each. Gather embers, squash beetles, and light the lantern at the end of each path.

## Play

Open `index.html` in any modern browser. There is no build step and nothing to install.

## Controls

| Action | Keys |
|---|---|
| Move | Arrow keys or A / D |
| Jump | Space, Up, W or Z (press again in mid-air to double jump, from path 3) |
| Dash | Shift or X (from path 5) |
| Pause | Esc or P |
| Restart path | R |
| Sound effects / music | M / N |

## How it's built

Everything lives in `index.html`: an HTML5 canvas game with a fixed 60 fps physics step, levels built from small builder commands in the `LEVELS` array, and music generated with the Web Audio API. Progress is saved in `localStorage`.
