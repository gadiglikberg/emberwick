# Emberwick

A small browser platformer. Guide a flame spirit through ten worlds with ten paths each. Gather embers, squash beetles, and light the lantern at the end of each path.

The worlds are Night Forest, Rainbow Reach, Ember Caverns, Frostpeak, 1900, Clockwork Tower, Sunscorch Dunes, Stormspire, Mushroom Marsh and Starfall Void. Each one has its own twist: low cave roofs, slippery ice, an old city reached by time machine, blinking clock blocks, wide desert gaps, wind, giant mushrooms and almost no gravity. The Night Forest is open from the start, and every other world opens when you light the last lantern of the world before it.

## Play

Open `index.html` in any modern browser. There is no build step and nothing to install.

## Ember Shop

Every path you finish adds the embers you gathered to your purse. Open the shop from the path map to trade them for new flame skins, from Blue Wisp (25 embers) to the colour-cycling Prism Flame (300). Special flames cost 300 to 1000 embers and come with a power: run faster, jump higher, glide, pull in embers, double your embers, dash twice, carry a shield, come back where you fell, pass through enemies, ignore spikes, or triple jump with the Infinite Flame.

## Controls

| Action | Keys |
|---|---|
| Move | Arrow keys or A / D |
| Jump | Space, Up, W or Z (press again in mid-air to double jump, from path 3) |
| Dash | Shift or X (from path 5) |
| Pause | Esc or P |
| Restart path | R |
| Sound effects / music | M / N |

On a phone, the game fills the screen while you play, with buttons over the corners: slide your thumb across the arrows on the left to move, and tap Dash or Jump on the right. It plays best with the phone turned sideways.

## How it's built

Everything lives in `index.html`: an HTML5 canvas game with a fixed 60 fps physics step, levels built from small builder commands in the `LEVELS` array, and music generated with the Web Audio API. Progress is saved in `localStorage`.

## iPhone

iPhones can't install APK files, so Emberwick installs as a home screen app instead:

1. Open https://gadiglikberg.github.io/emberwick/?app=1 in **Safari**.
2. Tap **Share**, then **Add to Home Screen**.

It opens full screen with its own icon and keeps working without internet after the first launch.
For the admin copy, use https://gadiglikberg.github.io/emberwick/?app=1&admin=1 instead.
