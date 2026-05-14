# Licenses

## Build infrastructure (this repository)

The build infrastructure in this repository (`build.sh`, `README.md`, this
`LICENSE.md`, the GitHub Actions workflow under `.github/workflows/`) is
released under **Creative Commons CC0 1.0 Universal — public domain**.

To the extent possible under law, the authors have dedicated the build
infrastructure to the public domain. See
<https://creativecommons.org/publicdomain/zero/1.0/> for the full deed.

## ffmpeg source code (downloaded by `build.sh`)

The ffmpeg source code that `build.sh` downloads from `ffmpeg.org` is
licensed under the **GNU Lesser General Public License version 2.1**
(LGPL-2.1) — see the full license at <https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html>
and inside the downloaded source tarball as `COPYING.LGPLv2.1`.

When `atellier-the-Mac-app` redistributes the static ffmpeg binary built by
this repository, the LGPL-2.1 source-distribution obligation is satisfied by
the public availability of this repository plus the upstream
`ffmpeg.org/releases/` tarball that `build.sh` fetches at the version tag
shipped.

This is the same LGPL posture HandBrake, OBS, Permute, Aiko, and MacWhisper
ship under.

## What this means in practice

If you have a copy of `atellier-the-Mac-app` and want to inspect, modify,
or rebuild its bundled ffmpeg:

1. Clone this repository at the tag matching your atellier-the-Mac-app
   release (e.g. `v0.5.0`).
2. Run `./build.sh`.
3. Your output binary at `dist/ffmpeg` is bit-identical (up to build
   environment) to the one inside atellier's app bundle.

To modify ffmpeg under LGPL-2.1:

1. Edit the configure flags or apply your own patches.
2. Rebuild via `./build.sh`.
3. Swap the modified binary into atellier's `Contents/MacOS/ffmpeg` (you may
   need to re-sign the app for Gatekeeper after this).
