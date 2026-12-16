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
    public var puppetState: DogPuppetState = .normal
    public var interactionState: DogInteractionState? = nil
    
    public init(
        dog: Dog,
        mood: DogMood = .cheerful,
        size: CGFloat = 120,
        isAnimated: Bool = true,
        puppetState: DogPuppetState = .normal,
        interactionState: DogInteractionState? = nil
    ) {
        self.dog = dog
        self.mood = mood
        self.size = size
        self.isAnimated = isAnimated
        self.puppetState = puppetState
        self.interactionState = interactionState
    }
    
    public var body: some View {
        if dog.is3DCollectible {
            Image("CorgiMiniatureDollhouse")
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: size * 0.18, style: .continuous))
                .shadow(color: Color.black.opacity(0.12), radius: 4, y: 2)
        } else {
            DogVectorArtView(
                dog: dog,
                mood: mood,
                size: size,
                isAnimated: isAnimated,
                puppetState: puppetState,
                interactionState: interactionState
            )
        }
    }
}
