import Foundation

struct Achievement: Codable, Identifiable {
    let id: String
    let title: String
    let description: String
    var isUnlocked: Bool
    var unlockedDate: Date?

    static let all: [Achievement] = [
        // Career progression
        Achievement(id: "first_run",          title: "First Kick",           description: "Complete your first run",                       isUnlocked: false),
        Achievement(id: "reach_local",        title: "Local Hero",           description: "Reach the Local Club stage",                    isUnlocked: false),
        Achievement(id: "reach_academy",      title: "Academy Boy",          description: "Reach the Academy stage",                       isUnlocked: false),
        Achievement(id: "reach_pro",          title: "Going Pro",            description: "Reach the Pro Club stage",                      isUnlocked: false),
        Achievement(id: "reach_stardom",      title: "Football Legend",      description: "Reach Stardom — you made it!",                  isUnlocked: false),
        Achievement(id: "reach_stardom_twice",title: "Double Legend",        description: "Reach Stardom in two different runs",            isUnlocked: false),

        // Run milestones
        Achievement(id: "5_runs",             title: "Never Give Up",        description: "Complete 5 runs",                               isUnlocked: false),
        Achievement(id: "runs_10",            title: "Determined",           description: "Complete 10 runs",                              isUnlocked: false),
        Achievement(id: "runs_25",            title: "Veteran",              description: "Complete 25 runs",                              isUnlocked: false),
        Achievement(id: "runs_50",            title: "Seasoned Pro",         description: "Complete 50 runs",                              isUnlocked: false),
        Achievement(id: "runs_100",           title: "Legend of the Game",   description: "Complete 100 runs",                             isUnlocked: false),

        // Score milestones
        Achievement(id: "score_50",           title: "First Steps",          description: "Score 50 points in a run",                      isUnlocked: false),
        Achievement(id: "score_100",          title: "Promising Talent",     description: "Score 100 points in a run",                     isUnlocked: false),
        Achievement(id: "score_250",          title: "On the Rise",          description: "Score 250 points in a run",                     isUnlocked: false),
        Achievement(id: "score_500",          title: "Rising Star",          description: "Score 500 points in a single run",              isUnlocked: false),
        Achievement(id: "score_750",          title: "Superstar",            description: "Score 750 points in a run",                     isUnlocked: false),
        Achievement(id: "score_1000",         title: "Hall of Fame",         description: "Score 1000 points in a single run",             isUnlocked: false),
        Achievement(id: "score_1500",         title: "Elite",                description: "Score 1500 points in a run",                    isUnlocked: false),
        Achievement(id: "score_2000",         title: "Greatest of All Time", description: "Score 2000 points in a run",                    isUnlocked: false),

        // Cards played
        Achievement(id: "cards_10",           title: "Quick Study",          description: "Play 10 cards in one run",                      isUnlocked: false),
        Achievement(id: "cards_25",           title: "Journeyman",           description: "Play 25 cards in one run",                      isUnlocked: false),
        Achievement(id: "50_cards",           title: "Card Shark",           description: "Play 50 cards in a single run",                 isUnlocked: false),
        Achievement(id: "cards_75",           title: "Marathon Man",         description: "Play 75 cards in one run",                      isUnlocked: false),
        Achievement(id: "cards_100",          title: "Centurion",            description: "Play 100 cards in one run",                     isUnlocked: false),

        // Resource peaks at run end
        Achievement(id: "end_skill_80",       title: "Master Technician",    description: "End a run with Skill above 80",                 isUnlocked: false),
        Achievement(id: "end_fame_80",        title: "Celebrity Status",     description: "End a run with Fame above 80",                  isUnlocked: false),
        Achievement(id: "end_money_80",       title: "Rich Player",          description: "End a run with Money above 80",                 isUnlocked: false),
        Achievement(id: "end_morale_80",      title: "Passionate",           description: "End a run with Morale above 80",                isUnlocked: false),
        Achievement(id: "end_skill_100",      title: "Technical Perfection", description: "End a run with Skill at 100",                   isUnlocked: false),
        Achievement(id: "end_fame_100",       title: "Global Superstar",     description: "End a run with Fame at 100",                    isUnlocked: false),
        Achievement(id: "end_money_100",      title: "Football Billionaire", description: "End a run with Money at 100",                   isUnlocked: false),
        Achievement(id: "end_morale_100",     title: "Unbreakable Spirit",   description: "End a run with Morale at 100",                  isUnlocked: false),

        // Balance
        Achievement(id: "balanced",           title: "The Complete Player",  description: "Keep all resources above 30 for 20 cards",      isUnlocked: false),
        Achievement(id: "end_all_50",         title: "Well Rounded",         description: "End a run with all resources above 50",         isUnlocked: false),
        Achievement(id: "end_all_60",         title: "In the Zone",          description: "End a run with all resources above 60",         isUnlocked: false),

        // Win conditions
        Achievement(id: "win_any",            title: "Champion",             description: "Win the game by reaching Stardom",              isUnlocked: false),
        Achievement(id: "win_all_50",         title: "Perfect Victor",       description: "Win with all resources above 50",               isUnlocked: false),
        Achievement(id: "win_score_1200",     title: "Elite Champion",       description: "Win with a final score above 1200",             isUnlocked: false),
        Achievement(id: "win_cards_50",       title: "Long Season",          description: "Win having played 50 or more cards",            isUnlocked: false),
        Achievement(id: "win_low_resource",   title: "Against All Odds",     description: "Win with any resource below 20",                isUnlocked: false),

        // Loss types
        Achievement(id: "lost_skill",         title: "Wasted Potential",     description: "Lost due to Skill dropping to zero",            isUnlocked: false),
        Achievement(id: "lost_fame",          title: "Forgotten",            description: "Lost due to Fame dropping to zero",             isUnlocked: false),
        Achievement(id: "lost_money",         title: "Broke",                description: "Lost due to Money dropping to zero",            isUnlocked: false),
        Achievement(id: "lost_morale",        title: "Burned Out",           description: "Lost due to Morale dropping to zero",           isUnlocked: false),
        Achievement(id: "all_losses",         title: "Seen It All",          description: "Experience every type of elimination",          isUnlocked: false),

        // Special
        Achievement(id: "resource_90",        title: "Peak Performance",     description: "End a run with any resource at 90 or above",    isUnlocked: false),
        Achievement(id: "high_score_lost",    title: "Tragic Hero",          description: "Score 700+ points without winning",             isUnlocked: false),
        Achievement(id: "early_loss",         title: "Cold Start",           description: "Lose within your first 5 cards",                isUnlocked: false),
        Achievement(id: "long_game",          title: "Going the Distance",   description: "Play 40+ cards and score above 400",            isUnlocked: false),
        Achievement(id: "collector_5",        title: "Achievement Hunter",   description: "Unlock 5 achievements",                         isUnlocked: false),
    ]
}
