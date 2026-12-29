// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "MacSCPDeps",
    platforms: [
        .macOS(.v15),
    ],
    products: [
        .library(
            name: "MacSCPDeps",
            targets: ["MacSCPDeps"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.8.1"),
        .package(url: "https://github.com/apple/swift-nio.git", from: "2.80.0"),
        .package(url: "https://github.com/native-macos-apps/aws-sdk-swift-s3.git", from: "1.8.56"),
        .package(url: "https://github.com/apple/swift-nio-ssh.git", from: "0.9.0"),
        .package(url: "https://github.com/migueldeicaza/SwiftTerm.git", from: "1.2.0"),
        .package(url: "https://github.com/tree-sitter/swift-tree-sitter", exact: "0.25.0"),
        .package(url: "https://github.com/tree-sitter/tree-sitter-json", exact: "0.24.8"),
        .package(url: "https://github.com/tree-sitter/tree-sitter-bash", exact: "0.25.1"),
        .package(url: "https://github.com/iliaskarim/tree-sitter-yaml", revision: "36c673c7f3f0da95e8e300b0875a3b8c12e4fee6"),
    ],
    targets: [
        .target(
            name: "MacSCPDeps",
            dependencies: [
                .product(name: "Sparkle", package: "Sparkle"),
                .product(name: "NIOCore", package: "swift-nio"),
                .product(name: "NIOPosix", package: "swift-nio"),
                .product(name: "AWSS3", package: "aws-sdk-swift-s3"),
                .product(name: "NIOSSH", package: "swift-nio-ssh"),
                .product(name: "SwiftTerm", package: "SwiftTerm"),
                .product(name: "SwiftTreeSitter", package: "swift-tree-sitter"),
                .product(name: "TreeSitterJSON", package: "tree-sitter-json"),
                .product(name: "TreeSitterBash", package: "tree-sitter-bash"),
                .product(name: "TreeSitterYAML", package: "tree-sitter-yaml"),
            ]
        ),
    ]
)
