//
//  TestBundle.swift
//  Test
//
//  Created by Kyeongmo Yang on 9/28/25.
//  Copyright © 2025 gaeng2y. All rights reserved.
//

import SwiftUI
import WidgetKit

@main
struct TestBundle: WidgetBundle {
    var body: some Widget {
        Test()
        TestControl()
        TestLiveActivity()
    }
}
