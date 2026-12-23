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

extension String {
  /// The text with the characters that could control a terminal or start a new line written out.
  ///
  /// Recordings and goals can come from someone else. Joiners, direction marks and the other
  /// invisible characters that ordinary text uses are kept. Those that reorder the text around
  /// them are written out.
  var printable: String {
    unicodeScalars.reduce(into: "") { result, scalar in
      let isEscaped =
        switch scalar.properties.generalCategory {
        case .control, .lineSeparator, .paragraphSeparator: true
        default:
          (0x202A...0x202E).contains(scalar.value) || (0x2066...0x2069).contains(scalar.value)
        }
      if isEscaped {
        result += "\\u{\(String(scalar.value, radix: 16))}"
      } else {
        result.unicodeScalars.append(scalar)
      }
    }
  }
}

/// A file that does not hold what it should. The reason can quote the file.
struct UnreadableFile: Error, CustomStringConvertible {
  var path: String
  var reason: String

  var description: String { "\(path): \(reason)".printable }
}

/// Loads a file named on the command line.
func load<Value>(_ path: String, with load: (URL) throws -> Value) throws -> Value {
  do {
    return try load(URL(fileURLWithPath: path))
  } catch let error as DecodingError {
    throw UnreadableFile(path: path, reason: String(describing: error))
  }
}
