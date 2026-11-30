# Roblox Madden RNG Project

A game combining RNG elements to pull football players and then playing with them in a Madden-styled game.

## The Problem

I like football, but I haven't really gotten into Madden. I've been reluctant to pay for it. I also like Roblox games involving spinning for characters to use within the games. There is nothing that combines both of these in Roblox.

## How It Works

Players collect football players through RNG mechanics, similar to rolling in other Roblox RNG games. Each player has different rarities based on their ratings and position.

Players use their collections to build teams and compete against other players in Madden-style football matches. By playing matches, they earn in-game currency that can be used to roll for more players and improve their teams.

The game currently includes:

- RNG player collection
- Player inventories and team rosters
- Matchmaking and coin flips
- Football gameplay with passing, catching, handoffs, and tackling
- Match timers and scoring

![System diagram](docs/System-Diagram.png)

## Tech Stack

- **Language:** Luau
- **Roblox Services:** 
  - DataStoreService
  - ReplicatedStorage
  - Players
  - RunService
  - PhysicsService
- **External tools:**
  - Roblox Studio
  - Visual Studio Code
  - GitHub
  - draw.io

## Setup

Follow these steps to download and open the game in Roblox Studio.

1. Download and install [Roblox Studio](https://create.roblox.com/).
2. Go to the [GitHub repository](https://github.com/506Skywalker/Roblox-Madden-RNG-project).
3. Click the green **Code** button.
4. Select **Download ZIP**.
5. Extract the downloaded ZIP file to a location on your computer.
6. Open Roblox Studio.
7. Click **File → Open from File**.
8. Navigate to the extracted project folder and select `Football-RNG.rbxl`.
9. The game should now open in Roblox Studio.

You can now explore the project and run the game using the **Play** button in Roblox Studio.

## Usage

You can play the current build of the game here: https://www.roblox.com/games/101278318008705/Football-RNG#!/game-instances

**Example Input:**
- A player uses the RNG system to roll for a football player.
- A player selects players from their collection to build a roster.
- Players enter matchmaking to start a football game.

**Example Output:**
- The RNG system awards a football player based on the game's rarity mechanics.
- The selected roster is used in a football match.
- The match produces a result based on gameplay, including scoring and the final score.

## Roadmap

- [ ] Add more players
- [ ] Play against AI mode
- [ ] More accurate simulations
- [X] Better visuals: Improved field design and better UI visuals
- [ ] Better animations
- [ ] Stat showcasing and menu/rankings

## Demo

Video walkthrough: https://youtu.be/ud3meo5rluM

## Author

Luke Lafnitzegger, [GitHub](https://github.com/506Skywalker).
