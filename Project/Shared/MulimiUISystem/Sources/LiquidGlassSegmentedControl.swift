//
//  LiquidGlassSegmentedControl.swift
//  MulimiUISystem
//
//  Created by Codex on 4/19/26.
//

import SwiftUI

public struct LiquidGlassSegment<Value: Hashable>: Identifiable {
    public let value: Value
    public let title: String

    public var id: Value {
        value
    }

    public init(value: Value, title: String) {
        self.value = value
        self.title = title
    }
}

public struct LiquidGlassSegmentedControl<Value: Hashable>: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Binding private var selection: Value
    private let title: String
    private let segments: [LiquidGlassSegment<Value>]

    public init(
        _ title: String,
        selection: Binding<Value>,
        segments: [LiquidGlassSegment<Value>]
    ) {
        self.title = title
        self._selection = selection
        self.segments = segments
    }

    public var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            picker
                .pickerStyle(.menu)
                .labelsHidden()
                .font(.body)
                .buttonStyle(.glass)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            picker
                .pickerStyle(.segmented)
                .controlSize(.large)
        }
    }

    private var picker: some View {
        Picker(title, selection: $selection) {
            ForEach(segments) { segment in
                Text(segment.title)
                    .tag(segment.value)
            }
        }
    }
}
