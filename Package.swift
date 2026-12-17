// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "senegal-numero-d-identification-national-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsSenegalNumeroDIdentificationNational", targets: ["PublicProjectsSenegalNumeroDIdentificationNational"]),
    ],
    targets: [
        .target(name: "PublicProjectsSenegalNumeroDIdentificationNational", path: "implementations/swift/Sources/PublicProjectsSenegalNumeroDIdentificationNational"),
        .testTarget(name: "PublicProjectsSenegalNumeroDIdentificationNationalTests", dependencies: ["PublicProjectsSenegalNumeroDIdentificationNational"], path: "implementations/swift/Tests/PublicProjectsSenegalNumeroDIdentificationNationalTests"),
    ]
)
