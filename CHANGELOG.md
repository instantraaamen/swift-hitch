# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-12-27

### Added

- An example app, `Examples/HitchExample`, to try `hitch record` and `hitch compare` with. Launched with `--play`, it scrolls by itself.
- The recorder stores its version in the recording, and `hitch compare` warns when the versions differ. Recordings made with 0.1.0 can still be read, and show as `0.1.0 or earlier`.

### Changed

- The recorder's display link follows the display up to its highest refresh rate. It used to be called at 60 to 80 Hz on a 120 Hz iPhone while the display refreshed faster under a scroll, so shorter delays went unseen. The recorder is called more often while the display runs faster, up to twice as often. Figures recorded on such a device are not comparable with those of 0.1.0.

### Fixed

- `hitch record` replaced a file, or a whole directory, that had the name of the recording. The app chooses that name. The command now fails and leaves what is there.
- `hitch report` and `hitch compare` write control characters in names and values out instead of sending them to the terminal.
- A frame is judged against the interval the display had announced for it, not the one it announced afterwards. When the display sped up, the last frame before the change counted as a hitch although it was on time, and when it slowed down, a late frame could go uncounted.

## [0.1.0] - 2026-11-13

### Added

- `Hitch`, an in-app recorder of display link intervals and named durations.
- `HitchSignposter`, which emits signposts and records the same intervals.
- Tags, to keep apart durations that share a name but are not comparable.
- A count of intervals that were begun and never ended.
- `Hitch.markInteraction`, which measures from a touch to its handler and the frames that follow, over a window of time.
- The conditions of a recording: display refresh rate, build configuration, thermal state, Low Power Mode and battery state.
- `hitch record`, which launches the app, collects the recording and stores the label and git commit with it.
- `hitch report` and `hitch compare`, with medians across runs, a noise threshold, goals, and a check that the recordings are comparable.
- Detection of durations that fall into two groups.
- Separate products for the recorder (`Hitch`), the file format (`HitchRecording`) and the analysis (`HitchAnalysis`).

[Unreleased]: https://github.com/instantraaamen/swift-hitch/compare/0.2.0...HEAD
[0.2.0]: https://github.com/instantraaamen/swift-hitch/compare/0.1.0...0.2.0
[0.1.0]: https://github.com/instantraaamen/swift-hitch/releases/tag/0.1.0
