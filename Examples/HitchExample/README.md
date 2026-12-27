# HitchExample

A list of 2000 rows, each with a picture that takes a few milliseconds to draw. It is here so that you can run `hitch record` and `hitch compare` from start to finish before putting `Hitch` into your own app.

The app has two ways of drawing the pictures:

- launched with `--slow`, it draws them on the main thread. Scrolling hitches.
- launched without it, it draws them in the background.

That gives a "before" and an "after" without building twice.

## Run it

Open `HitchExample.xcodeproj`, choose your team under Signing & Capabilities, and run the app on a device once so that it is installed. Then, from the root of this repository:

```sh
xcrun devicectl list devices   # shows the identifier of the device

swift run hitch record --device <UDID> --bundle-id com.example.HitchExample --label before -- --slow
swift run hitch record --device <UDID> --bundle-id com.example.HitchExample --label after
```

If you changed the bundle identifier to sign the app, pass that one. In each recording scroll the list the same way and open a few rows, then press Return in the terminal. Record each side three times, and compare:

```sh
swift run hitch compare \
  --before hitch-recordings/before-*.json \
  --after hitch-recordings/after-*.json
```

Without a device, `--simulator booted` in place of `--device <UDID>` runs the same flow. Simulator figures say little about a device.

## Let it scroll by itself

With `--play` the app scrolls the list and opens six rows on its own, the same way every time. Keep the device unlocked, leave it alone, and press Return once the list has stopped, after about 45 seconds:

```sh
swift run hitch record --device <UDID> --bundle-id com.example.HitchExample --label before -- --play --slow
swift run hitch record --device <UDID> --bundle-id com.example.HitchExample --label after -- --play
```

The app moves its own list, so no test runner is involved and accessibility stays off. It is still not a finger. There are no touches, so the `open.detail` figures are missing, and the display is asked for its highest refresh rate during every fling. For your own app, a sequence like this suits a comparison of two builds; use the app by hand to learn how it does in use.

## What it showed

Three runs of each with `--play`, taken in turns, on an iPhone 18 Pro with iOS 27.3.1, a release build:

```
median of 3 run(s) before, 3 run(s) after
metric                    before  after  change  noise    verdict
detail.load[miss].p50        112    129   +16.6    4.5  regressed
frame.max                    135   87.5   -47.5   30.7   improved
hitchTimeRatio              91.1    9.6   -81.5    6.0   improved
longFrameCount               6.0    0.0    -6.0    0.0   improved
thumbnail.load[miss].p50     8.8   10.0    +1.1    0.4  regressed
thumbnail.load[miss].p95    17.0   18.1    +1.1    0.4  regressed
```

- The hitch time ratio fell from 91.1 ms/s to 9.6 ms/s. On the main thread every picture takes its time from the scroll, and a fast scroll asks for several in one frame.
- The six frames over 100 ms are gone. There was one for each row opened, while the large picture of the detail screen was drawn on the main thread.
- `thumbnail.load[miss]` and `detail.load[miss]` went *up* a little. The scroll is smoother all the same, because that time is no longer spent on the main thread. A duration alone does not say how a screen feels; read it next to the frame figures.
- 9.6 ms/s is not zero. Moving the drawing off the main thread removed the largest cause of the hitches, not all of them.

Every run loaded 435 thumbnails that were not cached, which is why the noise of `hitchTimeRatio` is only 6.0. Runs made by hand differ far more from each other. Your figures will differ; the direction should not.

## Where the calls are

- `HitchExampleApp.swift` starts the recorder.
- `Pictures.swift` wraps the loading of a picture in a `HitchSignposter` interval, tagged `hit`, `miss`, or `joined` when it waited for a picture already being drawn.
- `ItemList.swift` marks the tap that opens the detail screen.

`Autoplay.swift` is what `--play` runs. It makes no calls to `Hitch`.

The Xcode project is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen). After changing `project.yml`, run `xcodegen generate` in this directory.
