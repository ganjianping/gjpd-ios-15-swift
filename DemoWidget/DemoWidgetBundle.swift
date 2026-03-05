//
//  DemoWidgetBundle.swift
//  DemoWidget
//
//  Created by Gan Jianping on 4/3/26.
//

import WidgetKit
import SwiftUI

@main
struct DemoWidgetBundle: WidgetBundle {
    var body: some Widget {
        DemoWidget()
        DemoWidgetControl()
        DemoWidgetLiveActivity()
    }
}
