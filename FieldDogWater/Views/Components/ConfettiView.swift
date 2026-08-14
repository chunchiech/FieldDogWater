//
//  ConfettiView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct ConfettiPiece: Identifiable {
    public let id = UUID()
    public var x: CGFloat
    public var y: CGFloat
    public var size: CGFloat
    public var color: Color
    public var rotation: Double
    public var speed: CGFloat
}

public struct ConfettiView: View {
    @State private var pieces: [ConfettiPiece] = []
    @State private var timerActive = false
    
    private let colors: [Color] = [
        AppTheme.riceGold,
        AppTheme.freshSprout,
        AppTheme.waterBlue,
        AppTheme.terracotta,
        Color.pink,
        Color.purple,
        Color.orange
    ]
    
    public var body: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(pieces) { piece in
                    Circle()
                        .fill(piece.color)
                        .frame(width: piece.size, height: piece.size)
                        .position(x: piece.x, y: piece.y)
                        .rotationEffect(.degrees(piece.rotation))
                }
            }
            .onAppear {
                generatePieces(in: proxy.size)
            }
        }
        .allowsHitTesting(false)
    }
    
    private func generatePieces(in size: CGSize) {
        var newPieces: [ConfettiPiece] = []
        for _ in 0..<45 {
            let piece = ConfettiPiece(
                x: CGFloat.random(in: 20...max(20, size.width - 20)),
                y: CGFloat.random(in: -50...size.height * 0.3),
                size: CGFloat.random(in: 6...12),
                color: colors.randomElement() ?? AppTheme.riceGold,
                rotation: Double.random(in: 0...360),
                speed: CGFloat.random(in: 2...6)
            )
            newPieces.append(piece)
        }
        self.pieces = newPieces
        
        withAnimation(.easeOut(duration: 2.2)) {
            for i in self.pieces.indices {
                self.pieces[i].y += size.height * 0.85
                self.pieces[i].x += CGFloat.random(in: -40...40)
                self.pieces[i].rotation += Double.random(in: 180...720)
            }
        }
    }
}
