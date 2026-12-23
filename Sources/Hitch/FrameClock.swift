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

import Foundation

/// Turns the callbacks of a display link into frame intervals.
///
/// A callback says when the next one is due. That is the interval the next frame has to be
/// judged against, so each interval is paired with what the callback before it announced.
/// Pairing it with what the callback at its end announces looks the same while the display
/// keeps its rate. When the rate goes up, it turns a frame that was on time into a late one:
/// the last 16.7 ms frame before a change from 60 to 120 Hz is not late by 8.3 ms.
struct FrameClock {
  /// One frame, in milliseconds.
  struct Frame: Equatable {
    var interval: Double
    /// The interval the display had announced, or `0` when it announced none.
    var expected: Double
  }

  private var previous: (timestamp: TimeInterval, target: TimeInterval)?

  /// Takes one callback, with times in seconds.
  ///
  /// - Returns: The frame that ended with this callback, or `nil` for the first callback after
  ///   the start or a ``reset()``.
  mutating func tick(timestamp: TimeInterval, targetTimestamp: TimeInterval) -> Frame? {
    defer { previous = (timestamp, targetTimestamp) }
    guard let previous else { return nil }
    return Frame(
      interval: (timestamp - previous.timestamp) * 1000,
      expected: max((previous.target - previous.timestamp) * 1000, 0))
  }

  /// Forgets the last callback, so that a pause is not taken for a long frame.
  mutating func reset() {
    previous = nil
  }
}
