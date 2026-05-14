# atellier-ffmpeg-build

Source code and build script for the static `ffmpeg` binary bundled inside the
[atellier macOS app](https://github.com/starlit-cartographer/atellier-swift).

This repository exists to satisfy the **LGPL-2.1 source-distribution
obligation** for the ffmpeg build shipped with atellier. If you have a
copy of atellier-the-Mac-app and want to inspect, modify, or rebuild
the ffmpeg binary inside it, the materials in this repository are exactly
what produced that binary.

## Posture (concrete)

- We bundle a **static LGPL-2.1 build** of ffmpeg — no `--enable-gpl`,
  no x264/x265/libfdk_aac, no non-free codecs.
- About-box credit inside atellier links here.
- This repository's tags match atellier-swift's release tags: e.g.
  atellier-swift `v0.5.0` ships the ffmpeg built from this repo's `v0.5.0`
  tag.

This mirrors what HandBrake, OBS, Permute, Aiko, and MacWhisper all ship.

## What atellier uses ffmpeg for

The atellier pipeline calls ffmpeg for HLS muxing (combining split
video + audio streams from Vimeo-style adaptive ladders), audio
extraction for whisper.cpp / WhisperKit transcription, and frame
extraction at LLM-decided milestone timestamps. Encoder is `-c copy`
99% of the time — no transcoding, no codec wars.

## Build

```bash
./build.sh                      # builds universal .tar.gz into ./dist/
./build.sh --version 7.1        # pin a different ffmpeg version
./build.sh --arch arm64         # single-arch build (default: universal)
```

Requires Xcode Command Line Tools and `pkg-config`. Build takes ~15 minutes
for a universal build on an M4 Max.

## Configure flags (from atellier's locked decisions)

```
--disable-shared --enable-static
--disable-gpl --disable-nonfree
--enable-protocol=https,hls,file,tcp,tls
--enable-demuxer=hls,mov,mp4,matroska
--enable-muxer=mp4,mov
--enable-decoder=h264,aac,mp3,opus
--enable-encoder=aac,pcm_s16le
--enable-parser=h264,aac
--enable-bsf=aac_adtstoasc
--disable-doc --disable-debug
```

The full configure step lives in `build.sh`. Touching it should be a
deliberate change — anything that produces a different binary than the
one shipped with atellier breaks the LGPL "same source as bundled"
guarantee. Tag a new version when you do.

## Compliance

When you redistribute atellier-the-Mac-app, you must also link to (or
otherwise make available) this repository — atellier's About box does
this for you. If you build atellier from source, the build script
pulls the corresponding tag of this repo as a submodule or
[`git clone`](https://github.com/starlit-cartographer/atellier-ffmpeg-build),
runs the configure / make steps, and embeds the resulting binary into
the app bundle.

## License

- The build infrastructure (`build.sh`, this README, the GitHub Actions
  workflow) is **CC0** — public domain.
- The ffmpeg source code produced inside `./build/ffmpeg-<version>/` by
  `build.sh` retains its upstream **LGPL-2.1** license.
- Both notices ship in atellier's About box.

## Related

- [atellier-swift](https://github.com/starlit-cartographer/atellier-swift) —
  the macOS app that consumes the built ffmpeg.
- [atellier (Python pipeline)](https://github.com/starlit-cartographer/atellier) —
  the upstream Python pipeline that produces the rendered lessons the Swift
  app reads.
