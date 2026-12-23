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

/// The version of this package. The recorder stores it in every recording, and
/// `hitch --version` prints it.
package enum LibraryVersion {
  package static let current = "0.2.0-dev"
}
