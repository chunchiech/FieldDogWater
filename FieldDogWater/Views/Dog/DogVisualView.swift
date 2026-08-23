//
//  DogVisualView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/23.
//

import SwiftUI

public struct DogVisualView: View {
    public let dog: Dog
    public var mood: DogMood = .cheerful
    public var size: CGFloat = 120
    public var isAnimated: Bool = true
    
    public init(
        dog: Dog,
        mood: DogMood = .cheerful,
        size: CGFloat = 120,
        isAnimated: Bool = true
    ) {
        self.dog = dog
        self.mood = mood
        self.size = size
        self.isAnimated = isAnimated
    }
    
    public var body: some View {
        if dog.isChibi3DStyle {
            Image(dog.assetImageName)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: size * 0.18, style: .continuous))
                .shadow(color: Color.black.opacity(0.12), radius: size * 0.05, y: size * 0.025)
        } else {
            DogVectorArtView(
                dog: dog,
                mood: mood,
                size: size,
                isAnimated: isAnimated
            )
        }
    }
}
