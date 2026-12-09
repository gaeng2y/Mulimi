//
//  DIContainer+Preview.swift
//  DependencyInjectionPreview
//
//  Created by Kyeongmo Yang on 9/17/25.
//

import DependencyInjectionImplement
import DependencyInjectionModel

public typealias DIContainer = DependencyInjectionImplement.DIContainer
public typealias DIEnvironment = DependencyInjectionModel.DIEnvironment

public extension DIContainer {
    static let preview: DIContainer = {
        DIContainer(assemblies: [PreviewAssembly()])
    }()
}
