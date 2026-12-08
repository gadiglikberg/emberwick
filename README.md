# Emberwick

A small browser platformer. Guide a flame spirit through two worlds, the Night Forest and Rainbow Reach, with ten paths each. Gather embers, squash beetles, and light the lantern at the end of each path.

## Play

Open `index.html` in any modern browser. There is no build step and nothing to install.

## Ember Shop

Every path you finish adds the embers you gathered to your purse. Open the shop from the path map to trade them for new flame skins, from Blue Wisp (25 embers) to the colour-cycling Prism Flame (300). The Infinite Flame (400) also gives you one extra jump in mid-air: a triple jump once double jump unlocks.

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
