//
//  DIContainer+Preview.swift
//  DependencyInjectionPreview
//
//  Created by Kyeongmo Yang on 9/17/25.
//

import DependencyInjection

public typealias DIContainer = DependencyInjection.DIContainer
public typealias DIEnvironment = DependencyInjection.DIEnvironment

public extension DIContainer {
    static let preview: DIContainer = {
        DIContainer(assemblies: [PreviewAssembly()])
    }()
}
