// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

//
//  EmberWidgetBundle.swift
//  EmberWidget
//
//  Created by Morning Light Development LLC on 2026-08-04.
//

import WidgetKit
import SwiftUI

@main
struct EmberWidgetBundle: WidgetBundle {
    var body: some Widget {
        EmberHomeWidget()
        if #available(iOS 16.1, *) {
            DownloadActivityWidget()
        }
    }
}
