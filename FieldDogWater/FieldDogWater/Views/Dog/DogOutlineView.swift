//
//  DogOutlineView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/9/29.
//

import SwiftUI

public struct ContourDogShape: Shape {
    public let earType: DogEarType
    public var isCorgi: Bool = false
    
    public init(earType: DogEarType, isCorgi: Bool = false) {
        self.earType = earType
        self.isCorgi = isCorgi
    }
    
    public func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let cx = rect.midX
        let cy = rect.midY
        
        var path = Path()
        
        let bottomY = cy + h * 0.40
        let pawTopY = cy + h * 0.32
        
        path.move(to: CGPoint(x: cx, y: bottomY))
        
        // Left front paw
        path.addLine(to: CGPoint(x: cx - w * 0.08, y: bottomY))
        path.addQuadCurve(to: CGPoint(x: cx - w * 0.15, y: bottomY - h * 0.04), control: CGPoint(x: cx - w * 0.15, y: bottomY))
        path.addLine(to: CGPoint(x: cx - w * 0.15, y: pawTopY))
        
        // Left body curve up
        path.addQuadCurve(to: CGPoint(x: cx - w * 0.28, y: cy + h * 0.14), control: CGPoint(x: cx - w * 0.28, y: cy + h * 0.26))
        path.addQuadCurve(to: CGPoint(x: cx - w * 0.24, y: cy - h * 0.02), control: CGPoint(x: cx - w * 0.29, y: cy + h * 0.06))
        
        // Neck to left cheek
        path.addQuadCurve(to: CGPoint(x: cx - w * 0.23, y: cy - h * 0.11), control: CGPoint(x: cx - w * 0.26, y: cy - h * 0.06))
        
        // Left ear
        switch earType {
        case .prick:
            let earTipX = cx - w * (isCorgi ? 0.25 : 0.21)
            let earTipY = cy - h * (isCorgi ? 0.44 : 0.40)
            path.addQuadCurve(to: CGPoint(x: earTipX, y: earTipY), control: CGPoint(x: cx - w * 0.28, y: cy - h * 0.26))
            path.addQuadCurve(to: CGPoint(x: cx - w * 0.08, y: cy - h * 0.27), control: CGPoint(x: cx - w * 0.13, y: earTipY + h * 0.06))
        case .floppy:
            path.addQuadCurve(to: CGPoint(x: cx - w * 0.28, y: cy - h * 0.20), control: CGPoint(x: cx - w * 0.26, y: cy - h * 0.16))
            path.addQuadCurve(to: CGPoint(x: cx - w * 0.24, y: cy + h * 0.02), control: CGPoint(x: cx - w * 0.30, y: cy - h * 0.08))
            path.addQuadCurve(to: CGPoint(x: cx - w * 0.18, y: cy - h * 0.16), control: CGPoint(x: cx - w * 0.20, y: cy - h * 0.06))
            path.addLine(to: CGPoint(x: cx - w * 0.10, y: cy - h * 0.25))
        case .semiPrick:
            path.addQuadCurve(to: CGPoint(x: cx - w * 0.23, y: cy - h * 0.32), control: CGPoint(x: cx - w * 0.26, y: cy - h * 0.22))
            path.addLine(to: CGPoint(x: cx - w * 0.16, y: cy - h * 0.22))
            path.addQuadCurve(to: CGPoint(x: cx - w * 0.08, y: cy - h * 0.26), control: CGPoint(x: cx - w * 0.11, y: cy - h * 0.27))
        case .round:
            path.addQuadCurve(to: CGPoint(x: cx - w * 0.25, y: cy - h * 0.32), control: CGPoint(x: cx - w * 0.28, y: cy - h * 0.22))
            path.addQuadCurve(to: CGPoint(x: cx - w * 0.10, y: cy - h * 0.28), control: CGPoint(x: cx - w * 0.18, y: cy - h * 0.36))
        }
        
        // Crown between ears
        let crownY = cy - h * (earType == .floppy ? 0.26 : (earType == .round ? 0.28 : (earType == .semiPrick ? 0.26 : 0.27)))
        let crownRightX = cx + w * (earType == .floppy ? 0.10 : (earType == .semiPrick ? 0.08 : (earType == .round ? 0.10 : 0.08)))
        path.addQuadCurve(to: CGPoint(x: crownRightX, y: crownY), control: CGPoint(x: cx, y: cy - h * 0.29))
        
        // Right ear
        switch earType {
        case .prick:
            let earTipX = cx + w * (isCorgi ? 0.25 : 0.21)
            let earTipY = cy - h * (isCorgi ? 0.44 : 0.40)
            path.addQuadCurve(to: CGPoint(x: earTipX, y: earTipY), control: CGPoint(x: cx + w * 0.13, y: earTipY + h * 0.06))
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.23, y: cy - h * 0.11), control: CGPoint(x: cx + w * 0.28, y: cy - h * 0.26))
        case .floppy:
            path.addLine(to: CGPoint(x: cx + w * 0.18, y: cy - h * 0.16))
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.24, y: cy + h * 0.02), control: CGPoint(x: cx + w * 0.20, y: cy - h * 0.06))
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.28, y: cy - h * 0.20), control: CGPoint(x: cx + w * 0.30, y: cy - h * 0.08))
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.23, y: cy - h * 0.11), control: CGPoint(x: cx + w * 0.26, y: cy - h * 0.16))
        case .semiPrick:
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.16, y: cy - h * 0.22), control: CGPoint(x: cx + w * 0.11, y: cy - h * 0.27))
            path.addLine(to: CGPoint(x: cx + w * 0.23, y: cy - h * 0.32))
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.23, y: cy - h * 0.11), control: CGPoint(x: cx + w * 0.26, y: cy - h * 0.22))
        case .round:
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.25, y: cy - h * 0.32), control: CGPoint(x: cx + w * 0.18, y: cy - h * 0.36))
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.23, y: cy - h * 0.11), control: CGPoint(x: cx + w * 0.28, y: cy - h * 0.22))
        }
        
        // Right cheek to neck
        path.addQuadCurve(to: CGPoint(x: cx + w * 0.24, y: cy - h * 0.02), control: CGPoint(x: cx + w * 0.26, y: cy - h * 0.06))
        
        // Right flank to tail
        if isCorgi {
            // Corgi little bobtail
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.28, y: cy + h * 0.14), control: CGPoint(x: cx + w * 0.29, y: cy + h * 0.06))
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.34, y: cy + h * 0.10), control: CGPoint(x: cx + w * 0.32, y: cy + h * 0.08))
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.28, y: cy + h * 0.20), control: CGPoint(x: cx + w * 0.34, y: cy + h * 0.16))
        } else {
            // Rural dog happy curved tail
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.27, y: cy + h * 0.10), control: CGPoint(x: cx + w * 0.28, y: cy + h * 0.04))
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.44, y: cy - h * 0.04), control: CGPoint(x: cx + w * 0.37, y: cy + h * 0.08))
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.48, y: cy - h * 0.08), control: CGPoint(x: cx + w * 0.46, y: cy - h * 0.07))
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.36, y: cy + h * 0.18), control: CGPoint(x: cx + w * 0.44, y: cy + h * 0.06))
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.26, y: cy + h * 0.22), control: CGPoint(x: cx + w * 0.31, y: cy + h * 0.21))
        }
        
        // Right flank to right front paw
        path.addQuadCurve(to: CGPoint(x: cx + w * 0.15, y: pawTopY), control: CGPoint(x: cx + w * 0.24, y: cy + h * 0.30))
        path.addLine(to: CGPoint(x: cx + w * 0.15, y: bottomY - h * 0.04))
        path.addQuadCurve(to: CGPoint(x: cx + w * 0.08, y: bottomY), control: CGPoint(x: cx + w * 0.15, y: bottomY))
        path.addLine(to: CGPoint(x: cx, y: bottomY))
        
        path.closeSubpath()
        return path
    }
}

public struct DogOutlineView: View {
    public let earType: DogEarType
    public var isCorgi: Bool = false
    public var size: CGFloat = 76
    
    // User requested specs:
    // Outline color: #C9DDE0, opacity: 0.85, lineWidth: 1.6, dash: [4, 4]
    private let strokeColor = Color(hex: "C9DDE0").opacity(0.85)
    private let strokeStyle = StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round, dash: [4, 4])
    private let subtleStyle = StrokeStyle(lineWidth: 1.3, lineCap: .round, lineJoin: .round, dash: [3, 3])
    
    public init(earType: DogEarType, isCorgi: Bool = false, size: CGFloat = 76) {
        self.earType = earType
        self.isCorgi = isCorgi
        self.size = size
    }
    
    public init(dog: Dog, size: CGFloat = 76) {
        self.earType = dog.earType
        self.isCorgi = (dog.id == "dog_corgi_miniature")
        self.size = size
    }
    
    public var body: some View {
        ZStack {
            // Main continuous contour outline (transparent interior)
            ContourDogShape(earType: earType, isCorgi: isCorgi)
                .stroke(strokeColor, style: strokeStyle)
            
            // Subtle Collar Arc
            Path { path in
                let cx = size * 0.5
                let cy = size * 0.54
                path.move(to: CGPoint(x: cx - size * 0.15, y: cy))
                path.addQuadCurve(to: CGPoint(x: cx + size * 0.15, y: cy), control: CGPoint(x: cx, y: cy + size * 0.05))
            }
            .stroke(strokeColor, style: subtleStyle)
            
            // Subtle Nose
            Path { path in
                let cx = size * 0.5
                let cy = size * 0.44
                path.move(to: CGPoint(x: cx - size * 0.035, y: cy))
                path.addLine(to: CGPoint(x: cx + size * 0.035, y: cy))
                path.addLine(to: CGPoint(x: cx, y: cy + size * 0.026))
                path.closeSubpath()
            }
            .stroke(strokeColor, style: StrokeStyle(lineWidth: 1.4, lineCap: .round, lineJoin: .round))
            
            // Subtle Eyes
            HStack(spacing: size * 0.17) {
                Circle()
                    .stroke(strokeColor, style: StrokeStyle(lineWidth: 1.4))
                    .frame(width: size * 0.035, height: size * 0.035)
                Circle()
                    .stroke(strokeColor, style: StrokeStyle(lineWidth: 1.4))
                    .frame(width: size * 0.035, height: size * 0.035)
            }
            .offset(y: -size * 0.10)
            
            // Inner ear line for prick ears
            if earType == .prick {
                Path { path in
                    let cx = size * 0.5
                    let cy = size * 0.5
                    path.move(to: CGPoint(x: cx - size * 0.13, y: cy - size * 0.22))
                    path.addLine(to: CGPoint(x: cx - size * 0.19, y: cy - (isCorgi ? size * 0.38 : size * 0.34)))
                    path.move(to: CGPoint(x: cx + size * 0.13, y: cy - size * 0.22))
                    path.addLine(to: CGPoint(x: cx + size * 0.19, y: cy - (isCorgi ? size * 0.38 : size * 0.34)))
                }
                .stroke(strokeColor, style: subtleStyle)
            }
        }
        .frame(width: size, height: size)
    }
}
