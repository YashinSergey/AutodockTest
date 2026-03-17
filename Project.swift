//
//  Project.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import ProjectDescription

let project = Project(
    name: "AutodocTest",
    options: .options(
        automaticSchemesOptions: .enabled()
    ),
    settings: .settings(
        base: [
            "SWIFT_VERSION": "5.0",
            "IPHONEOS_DEPLOYMENT_TARGET": "16.0",
            "TARGETED_DEVICE_FAMILY": "1,2",
            "CODE_SIGN_STYLE": "Automatic",
            "DEVELOPMENT_TEAM": "",
            "CURRENT_PROJECT_VERSION": "1",
            "MARKETING_VERSION": "1.0",
            "GENERATE_INFOPLIST_FILE": "NO"
        ]
    ),
    targets: [
        .target(
            name: "AutodocTest",
            destinations: .iOS,
            product: .app,
            bundleId: "com.autodoc.test",
            deploymentTargets: .iOS("16.0"),
            infoPlist: .file(path: "AutodocTest/Resources/Info.plist"),
            sources: ["AutodocTest/**/*.swift"],
            resources: [
                "AutodocTest/Resources/Assets.xcassets"
            ]
        )
    ]
)
