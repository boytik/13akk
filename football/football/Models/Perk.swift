import Foundation

struct Perk: Identifiable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let cost: Int
    let bonusSkill: Int
    let bonusFame: Int
    let bonusMoney: Int
    let bonusMorale: Int
    let scoreMultiplier: Double

    static let all: [Perk] = [
        Perk(id: "street_legs",      title: "Street Legs",        description: "Start every run with +10 Skill",
             icon: "figure.run",      cost: 5,  bonusSkill: 10, bonusFame: 0,  bonusMoney: 0,  bonusMorale: 0,  scoreMultiplier: 1.0),
        Perk(id: "fan_favourite",    title: "Fan Favourite",      description: "Start with +10 Fame",
             icon: "star.fill",       cost: 5,  bonusSkill: 0,  bonusFame: 10, bonusMoney: 0,  bonusMorale: 0,  scoreMultiplier: 1.0),
        Perk(id: "side_hustle",      title: "Side Hustle",        description: "Start with +10 Money",
             icon: "banknote.fill",   cost: 5,  bonusSkill: 0,  bonusFame: 0,  bonusMoney: 10, bonusMorale: 0,  scoreMultiplier: 1.0),
        Perk(id: "mental_strength",  title: "Mental Strength",    description: "Start with +10 Morale",
             icon: "brain.fill",      cost: 5,  bonusSkill: 0,  bonusFame: 0,  bonusMoney: 0,  bonusMorale: 10, scoreMultiplier: 1.0),
        Perk(id: "all_rounder",      title: "All-Rounder",        description: "Start with +5 to all resources",
             icon: "4.square.fill",   cost: 15, bonusSkill: 5,  bonusFame: 5,  bonusMoney: 5,  bonusMorale: 5,  scoreMultiplier: 1.0),
        Perk(id: "point_chaser",     title: "Point Chaser",       description: "All cards give 20% more score",
             icon: "chart.line.uptrend.xyaxis", cost: 20, bonusSkill: 0, bonusFame: 0, bonusMoney: 0, bonusMorale: 0, scoreMultiplier: 1.2),
        Perk(id: "grinder",          title: "Grinder",            description: "Start with +15 Skill but -10 Morale",
             icon: "dumbbell.fill",   cost: 10, bonusSkill: 15, bonusFame: 0,  bonusMoney: 0,  bonusMorale: -10, scoreMultiplier: 1.0),
        Perk(id: "media_darling",    title: "Media Darling",      description: "Start with +15 Fame but -10 Money",
             icon: "camera.fill",     cost: 10, bonusSkill: 0,  bonusFame: 15, bonusMoney: -10, bonusMorale: 0, scoreMultiplier: 1.0),
        Perk(id: "legend_bonus",     title: "Legend Bonus",       description: "All cards give 50% more score",
             icon: "trophy.fill",     cost: 50, bonusSkill: 0,  bonusFame: 0,  bonusMoney: 0,  bonusMorale: 0,  scoreMultiplier: 1.5),
        Perk(id: "street_king",      title: "Street King",        description: "Start with +20 Skill and +10 Fame",
             icon: "crown.fill",      cost: 30, bonusSkill: 20, bonusFame: 10, bonusMoney: 0,  bonusMorale: 0,  scoreMultiplier: 1.0),
    ]
}
