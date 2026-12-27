//===----------------------------------------------------------------------===//
//
// This source file is part of the swift-hitch open source project
//
// Copyright (c) 2026 the swift-hitch project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//

import SwiftUI
import UIKit

/// Scrolls the list and opens rows by itself, the same way every time.
///
/// Launch with `--play` to use it. It runs inside the app, so unlike a UI test it does not turn
/// accessibility on or read the view hierarchy after every action. It is not a finger either:
/// there are no touches, and `Hitch.markInteraction` measures from one, so the rows it opens are
/// not marked. Use the app by hand for the `open.detail` figures.
@MainActor
final class Autoplay: NSObject {
  static let isRequested = ProcessInfo.processInfo.arguments.contains("--play")

  private static let rounds = 6
  /// Points per second at the start of each fling. A negative one scrolls back up.
  private static let flings: [CGFloat] = [7000, 7000, -5000]
  private static let flingLength = 1.5
  /// How fast a fling slows down, per second. That of `UIScrollView.DecelerationRate.normal`.
  private static let friction = 2.0

  private weak var scrollView: UIScrollView?
  private var startOffset: CGFloat = 0
  private var speed: CGFloat = 0
  private var startTime: CFTimeInterval?
  private var completion: CheckedContinuation<Void, Never>?

  /// Plays the whole sequence, which takes about 45 seconds.
  static func run(path: Binding<[Int]>) async {
    // The display must stay on, and no one touches it.
    UIApplication.shared.isIdleTimerDisabled = true
    defer { UIApplication.shared.isIdleTimerDisabled = false }
    await pause(2)
    let player = Autoplay()
    for _ in 0..<rounds {
      for speed in flings {
        guard let list = findList() else { return }
        await player.fling(list, speed: speed)
        await pause(0.2)
      }
      guard let list = findList() else { return }
      let rows = list.indexPathsForVisibleItems.map(\.item).sorted()
      guard !rows.isEmpty else { return }
      path.wrappedValue.append(rows[rows.count / 2])
      await pause(1.2)
      path.wrappedValue.removeAll()
      await pause(0.8)
    }
  }

  private func fling(_ scrollView: UIScrollView, speed: CGFloat) async {
    self.scrollView = scrollView
    self.speed = speed
    startOffset = scrollView.contentOffset.y
    startTime = nil
    let link = CADisplayLink(target: self, selector: #selector(step))
    let fastest = Float(scrollView.window?.screen.maximumFramesPerSecond ?? 60)
    link.preferredFrameRateRange = CAFrameRateRange(
      minimum: min(60, fastest), maximum: fastest, preferred: fastest)
    await withCheckedContinuation { continuation in
      completion = continuation
      link.add(to: .main, forMode: .common)
    }
  }

  /// The position depends on the time and not on the number of frames, as in a real fling: a
  /// late frame is followed by a larger step.
  @objc private func step(_ link: CADisplayLink) {
    let start = startTime ?? link.targetTimestamp
    startTime = start
    let elapsed = link.targetTimestamp - start
    if let scrollView {
      let top = -scrollView.adjustedContentInset.top
      let bottom =
        scrollView.contentSize.height + scrollView.adjustedContentInset.bottom
        - scrollView.bounds.height
      let travelled = speed / Self.friction * (1 - exp(-Self.friction * elapsed))
      scrollView.contentOffset.y = min(max(startOffset + travelled, top), max(top, bottom))
    }
    if elapsed >= Self.flingLength || scrollView == nil {
      link.invalidate()
      completion?.resume()
      completion = nil
    }
  }

  private static func pause(_ seconds: Double) async {
    try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
  }

  /// SwiftUI draws a `List` with a collection view.
  private static func findList() -> UICollectionView? {
    let windows = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
    return windows.lazy.compactMap(findList(in:)).first
  }

  private static func findList(in view: UIView) -> UICollectionView? {
    if let list = view as? UICollectionView { return list }
    return view.subviews.lazy.compactMap(findList(in:)).first
  }
}
