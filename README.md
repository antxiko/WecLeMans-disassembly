# WEC Le Mans - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **WEC Le Mans** (Imagine Software, 1988) for the MSX, a tape.

- **100 %** of the binary explained: 14,463 bytes of code and 37,344 of named data; not one byte unassigned.
- **41.7 %** of the instructions commented, 676 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The whole circuit, with its bends, hills and checkpoints: [THE CIRCUIT](docs/THE-CIRCUIT.md).
- How the road is drawn: [HOW THE TRACK IS DRAWN](docs/HOW-THE-TRACK-IS-DRAWN.md).
- The bonus that pays ten times what it says, and other bugs: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the tape or running it on our own emulator.

The site: <https://antxiko.github.io/WecLeMans-disassembly/>
(in Spanish: <https://antxiko.github.io/WecLeMans-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `weclemans.tsx` (sha1 `4bd4106a...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
