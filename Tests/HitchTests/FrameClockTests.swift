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

import HitchAnalysis
import HitchRecording
import Testing

@testable import Hitch

@Suite struct FrameClockTests {
  /// The frames of a display link whose callbacks each announce the next one and are followed
  /// by it after the given number of milliseconds.
  private func frames(_ callbacks: [(announces: Double, takes: Double)]) -> [FrameClock.Frame] {
    var clock = FrameClock()
    var now = 100.0
    var frames: [FrameClock.Frame] = []
    for (announces, takes) in callbacks {
      if let frame = clock.tick(timestamp: now, targetTimestamp: now + announces / 1000) {
        frames.append(frame)
      }
      now += takes / 1000
    }
    if let frame = clock.tick(timestamp: now, targetTimestamp: now) { frames.append(frame) }
    return frames
  }

  private func hitches(in frames: [FrameClock.Frame]) throws -> Int {
    var recorded = Recording.Frames()
    for frame in frames { recorded.append(interval: frame.interval, expected: frame.expected) }
    return try #require(FrameStatistics(recorded)).hitchCount
  }

  @Test func theFirstCallbackIsNotAFrame() {
    var clock = FrameClock()
    #expect(clock.tick(timestamp: 5, targetTimestamp: 5.01) == nil)
    #expect(clock.tick(timestamp: 5.01, targetTimestamp: 5.02) != nil)
  }

  /// Every frame here arrives when it was announced. Judged against the announcement that
  /// follows it, the last slow frame before the display sped up counted as a hitch.
  @Test func aDisplayThatChangesItsRateIsNotHitching() throws {
    let frames = frames([
      (16, 16), (16, 16), (8, 8), (8, 8), (8, 8), (16, 16), (16, 16), (8, 8), (8, 8),
    ])
    #expect(frames.map { $0.expected.rounded() } == [16, 16, 8, 8, 8, 16, 16, 8, 8])
    #expect(try hitches(in: frames) == 0)
  }

  /// The other side of the same mistake: a frame that missed its time just before the display
  /// slowed down was taken for a slow frame.
  @Test func aLateFrameBeforeTheDisplaySlowsDownCounts() throws {
    let frames = frames([(8, 8), (8, 16), (16, 16), (16, 16)])
    #expect(try hitches(in: frames) == 1)
  }

  @Test func aPauseIsNotAFrame() {
    var clock = FrameClock()
    _ = clock.tick(timestamp: 5, targetTimestamp: 5.01)
    clock.reset()
    #expect(clock.tick(timestamp: 60, targetTimestamp: 60.01) == nil)
  }

  @Test func aTargetInThePastIsUnknown() {
    var clock = FrameClock()
    _ = clock.tick(timestamp: 5, targetTimestamp: 4)
    #expect(clock.tick(timestamp: 5.01, targetTimestamp: 5.02)?.expected == 0)
  }
}
