# Gothic Now Playing (LSL)

A neon-purple, Fraktur-styled "Now Playing" hovertext for Second Life / OpenSim.
It simulates a playlist with a progress bar and timer. It does **not** stream audio.

## Install

1. Rez a prim (a small, invisible one works well).
2. Create a new script in it and paste in `gothic_now_playing.lsl`.
3. Edit the `PLAYLIST` list: `"Song title", duration_in_seconds`.

## Commands

Say these on channel 9 as the owner (e.g. `/9 next`), or touch the prim for a menu.

| Command        | Description                                   |
|----------------|-----------------------------------------------|
| `on` / `off`   | Show or hide the hovertext                    |
| `play` / `pause` | Resume or pause the timer                   |
| `next`         | Next song (random if shuffle is on)           |
| `prev`         | Restart the song, or go back if under 3s in   |
| `goto N`       | Jump to song number N                         |
| `list`         | Print the playlist to owner chat              |
| `shuffle`      | Toggle shuffle                                |
| `color NAME`   | `purple`, `red`, `white`, `blue`, `green`, `pink` |

## Notes

- `llSetText` is limited to 254 bytes. Fraktur letters take 4 bytes each in
  UTF-8, so very long titles fall back to a plain two-line layout automatically.
- Change `CH` at the top of the script to use a different chat channel.

## License

MIT
