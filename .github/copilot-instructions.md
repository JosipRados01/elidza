# Elidza - Godot Game Development Instructions

## Project Overview
Elidza is a top-down survival action game built in Godot 4.4 featuring a player character fighting waves of enemies with upgradeable weapons and stats. The game uses a roguelike progression system with persistent upgrades between runs.

## Architecture Patterns

### Core Systems Architecture
- **GameData** (`scripts/systems/gameData.gd`): Global autoload singleton managing player stats, upgrades, currency, run data, and card unlock tracking. Includes run-scoped APIs (`grant_run_card()`, `has_run_card()`, `increment_card_level()`) and `has_unowned_unlocked_cards()` for chest spawn logic
- **LevelUpManager** (`scripts/systems/levelUpManager.gd`): Handles level-up UI and card selection system. `trigger_level_up(mode)` accepts explicit "level_up" or "chest" mode parameters
- **CardPool** (`scripts/systems/cardPool.gd`): Manages upgrade cards with acquisition metadata ("level_up", "chest", "both") and separate selection pools. Weapon swap cards are repeatable; ability cards are one-time per run
- **Card Unlock System**: Persistent progression where players purchase cards with earned currency to unlock them for future runs
- **Chest System**: Automatic spawning system with increasing intervals that stops when no unlocked ability cards remain unowned

### Scene/Script Organization
```
scenes/               # .tscn scene files
├── components/       # Reusable components (dasher, tarik sprites, Tarik companion)  
├── enemies/          # Enemy scene instances
├── levels/           # Game levels (main Game.tscn)
├── player/           # Player character scenes
├── ui/               # User interface screens
└── weapons/          # Weapon scene files

scripts/              # .gd script files (mirrors scenes/ structure)
├── systems/          # Core game systems and managers
├── player/           # Player behavior and controls  
├── enemies/          # Enemy AI and behaviors
├── weapons/          # Weapon mechanics
└── ui/               # UI controllers

assets/ui/            # UI theme resources
└── minimalist_theme.tres  # Dark minimalist theme with consistent styling
```

### Key Conventions

#### Weapon System Architecture
- **BaseWeapon**: Abstract base class with common functionality (cooldown, damage, effects)
  - **Weapon Leveling**: Built-in `weapon_level`, `damage_per_level`, and `levelUp()` system
  - **Level Persistence**: GameData stores weapon levels separately for player and Tarik via `weapon_owner` property
  - **Swap Variance**: Every weapon swap takes current weapon's level and applies random -1/0/+1 variance for the new weapon
  - **Effective Damage**: `get_effective_damage()` combines base damage, level scaling, and player stats
  - **Virtual Methods**: Override `on_level_up()` for weapon-specific upgrade effects
- **RangedWeapon**: Extends BaseWeapon, handles bullets, burst fire, spread patterns
- **MeleeWeapon**: Extends BaseWeapon, handles hitboxes and knockback
- **WeaponRegistry**: Autoload singleton managing weapon scenes and metadata
- **Weapon Progression**: 10-level upgrade system with unique effects per weapon type
- **Dynamic Upgrades**: CardPool generates "Upgrade Current Weapon" cards based on equipped weapons
- Weapon swapping via `WeaponRegistry.get_weapon_scene(weapon_name)` instead of hardcoded paths

#### Enemy Behavior Pattern
- All enemies extend `CharacterBody2D` and join `"enemies"` group
- Standard AI: chase player with repulsion-based separation (`get_repulsion_vector()`)
- Perspective scaling system: enemies scale based on Y position (92-1140 range, 0.8-2.5 scale)
- Death tracking in `GameData.run_data` (e.g., `klosara_ubijeno`, `dashera_ubijeno`)

#### Player Stats & Upgrades
```gdscript
# Stats are calculated in apply_upgrades(), never modify BASE_STATS directly
GameData.player_stats.health = BASE_STATS.health + (upgrades.max_hp * 20)
GameData.player_stats.melee_speed = BASE_STATS.melee_speed * pow(1.10, upgrades.melee_weapon_level)
```

#### Input System
- Movement: WASD (`move_left`, `move_right`, `move_up`, `move_down`)  
- Attack: Left mouse (`attack`)
- Weapon swap: Right mouse (`swap_weapons`)
- Y-axis movement artificially slowed (`direction.y *= 0.6`) for game feel

### Critical Development Patterns

#### Scaling & Perspective
- Universal perspective scaling for Y-position depth: `lerp(min_scale, max_scale, (y - min_y) / (max_y - min_y))`
- Applied to player, enemies, and spawned objects like pigeons
- Y bounds: 92-1140, typical scale ranges: 0.8-2.5

#### Audio Integration  
- Sound effects stored in `assets/audio/sfx/` with `.mp3.import` files
- Randomized pitch/volume: `pitch_scale = randf_range(0.95, 1.05)`
- Death sounds duplicated and added to scene tree to persist after enemy cleanup

#### Scene Node Referencing
Use `%NodeName` syntax for unique name references instead of `$NodeName`:
```gdscript
%PlayerHealthBar.value = health  # Preferred
%KlosarDetektor.monitoring = true  # Reliable across scene structure changes
```

#### UI Theme & Font System
- **Minimalist Theme** (`assets/ui/minimalist_theme.tres`): Dark theme with consistent styling
- **Font Constants**: Defined in UI scripts for maintainable typography:
  ```gdscript
  const FONT_SMALL = 20        # Card descriptions, secondary info
  const FONT_REGULAR = 22      # Card titles, status labels  
  const FONT_MEDIUM = 24       # Tab buttons (matches theme default)
  const FONT_LARGE = 26        # Section headers
  const FONT_XLARGE = 28       # Action buttons, important text  
  const FONT_DISPLAY = 30      # Money display, prominent info
  ```
- **Helper Function**: `apply_font_size(node: Control, size_constant: int)` for consistent application
- **ScrollContainer Padding**: Use MarginContainer inside ScrollContainer for internal padding

#### Collision Layer System
Godot's physics layers are used for entity interaction and damage systems:
- **Layer 1 (2^0 = 1)**: Not used
- **Layer 2 (2^1 = 2)**: Enemy CharacterBody2D collision (movement/physics)
- **Layer 3 (2^2 = 4)**: Player movement collision
- **Layer 9 (2^8 = 256)**: Enemy hurtboxes (receive damage from player attacks)
- **Layer 10 (2^9 = 512)**: Enemy detection areas (for enemy-to-enemy repulsion)

**Common Collision Patterns:**
```gdscript
# Player bullets: hit enemy hurtboxes only
collision_layer = 0, collision_mask = 256

# Enemy CharacterBody2D: collide with walls and player
collision_layer = 2, collision_mask = 12  # (4 + 8 = walls + player)

# Enemy hurtboxes: receive damage from player weapons
collision_layer = 256, collision_mask = 0

# Melee weapon hitboxes: hit enemy hurtboxes
collision_layer = 0, collision_mask = 256
```

#### Weapon Upgrade System
- **Individual Weapon Progression**: Each weapon instance tracks its own level (1-10)
- **Dynamic Card Generation**: CardPool detects current weapons and creates upgrade cards
- **Upgrade Mechanics**: `weapon.levelUp()` increases level and triggers `on_level_up()` effects
- **Damage Scaling**: `base_damage + (level * damage_per_level)` for consistent progression
- **Companion Integration**: Tarik weapons upgrade independently via `upgrade_tarik_weapon()`
- **Level Caps**: Weapons max at level 10, cards only appear when upgrades available
- **Weapon-Specific Effects**: Each weapon type has unique progression (damage, rate, spread, etc.)

**Example Weapon Progression Pattern:**
```gdscript
func on_level_up():
    match weapon_level:
        2: burst_count = 2
        4: damage_per_level += 2  
        6: cooldown *= 0.9
        8: spread_angle *= 0.8
        10: burst_count = 4; damage_per_level += 5
```

#### Run-Based Progression
- Currency earned from kills: `klosara_ubijeno * 3 + dashera_ubijeno * 5`
- Persistent upgrades cost scaling: `base_cost + (current_level * multiplier)`
- XP system with exponential requirements: `xp_needed *= 1.2` per level

#### Card Unlock & Upgrade System
- **UpgradesMenu** (`scenes/ui/UpgradesMenu.tscn`): Pre-run card purchasing interface with three categories
- **Card Categories**: Player upgrades, Tarik upgrades, and new weapons
- **Dual Acquisition System**: 
  - **Chest Cards** (`acquisition: "chest"` or `"both"`): New abilities, weapon swaps, and stat upgrades offered from map chests
    - Player stat upgrades appear once per run in chests until picked
    - After picking from chest, stat upgrades move to level-up pool for upgrading
    - Weapon swaps remain repeatable (can change weapons multiple times)
    - Tarik weapon equips are repeatable (can re-equip different weapons)
  - **Level-Up Cards** (`acquisition: "level_up"` or `"both"`): Ability upgrades for owned cards via XP progression
    - Only shows cards already owned in current run that are levelable
    - Includes player/Tarik stat upgrades picked from chests
    - Includes dynamic weapon upgrade cards for equipped weapons
- **Card Acquisition Modes**:
  - `"chest"`: Only appears in chests (e.g., Tarik weapon equips)
  - `"level_up"`: Only appears in level-ups (currently unused pattern)
  - `"both"`: Appears in chests until picked, then appears in level-ups for upgrading (all stat upgrades use this)
- **Dynamic Card Generation**: CardPool creates context-aware upgrade cards:
  - "Upgrade Current Weapon" cards for both player and Tarik when weapons are upgradeable
  - Weapon swap cards (repeatable) for changing equipped weapons
  - Traditional stat upgrade cards with Bosnian cultural names
- **Progression Flow**: Chests for breadth (collect abilities) → Level-ups for depth (upgrade abilities)
- **Category Balance**: Card selection prioritizes one from each category when possible (weapon → Tarik → player)
- **Currency**: Bosnian Marks (KM) earned from enemy kills, spent on unlocking cards
- **Persistent Progression**: Unlocked cards become available in future runs via LevelUpManager
- **GameData Integration**: `unlock_card()`, `is_card_unlocked()`, and `unlocked_cards` tracking
- **Companion Upgrades**: Tarik has independent weapon progression and upgrade paths

### Development Workflow

#### Adding New Enemies
1. Create scene in `scenes/enemies/`, script in `scripts/enemies/`
2. Extend `CharacterBody2D`, add to `"enemies"` group in `_ready()`
3. Implement `take_damage(damage, knockback_direction, knockback_amount)`
4. Add death tracking variable to `GameData.run_data` and `BASE_RUN_DATA`
5. Include perspective scaling and repulsion-based movement

#### Adding New Weapons
1. Create scene in `scenes/weapons/`, script extending `RangedWeapon` or `MeleeWeapon`
2. Override `setup_weapon()` to configure weapon properties (damage, cooldown, burst, spread)
3. Implement `on_level_up()` for weapon-specific upgrade progression (10 levels recommended)
4. Register in `WeaponRegistry.weapon_data` with scene path and type
5. Add to `GameData.BASE_STATS.current_*_weapon` options if needed
6. Create upgrade card in `CardPool` using `swap_to_weapon(weapon_name)`
7. Dynamic upgrade cards will automatically generate for new weapons when equipped

#### Godot-Specific Practices
- Use `call_deferred()` for scene changes and node operations that need to wait for physics
- Autoload singletons (`GameData`, `LevelUpManager`) for cross-scene persistence  
- `queue_free()` enemies after death, but duplicate audio nodes to persist sounds
- Prefer `get_tree().current_scene.add_child()` for runtime spawning

#### Chest Spawning & Level-Up Flow
- **Automatic Chest Spawning**: Game spawns chests periodically with increasing intervals (20s initial, +15s increment, 120s max)
- **Smart Spawn Logic**: Chests stop spawning when no unlocked ability cards remain unowned in current run (weapon swaps excluded from this check)
- **Chest Behavior**: 
  - Opens on player contact, shows particle burst effect
  - Waits 0.5s then displays level-up UI in "chest" mode
  - Offers 3 unlocked-but-unowned cards in preferred order: weapon → Tarik → player
  - Closes and fades after selection or UI dismissal
- **Level-Up UI** (`scenes/ui/level_up.tscn`): 
  - Vertical button layout for card choices
  - Persistent "Heal & Skip" button that restores 50 HP and acts as fallback option
  - Dual-mode operation: "level_up" for owned card upgrades, "chest" for new card grants
- **Mode Separation**: `LevelUpManager.trigger_level_up(mode)` ensures level-ups only show owned levelable cards, chests only show unowned unlocked cards

#### CardPool Architecture Updates
- **Acquisition Metadata**: Each card has "acquisition" field ("level_up", "chest", "both") determining where it appears
  - `"chest"`: Only in chests (Tarik weapon equips, player weapon swaps)
  - `"both"`: In chests until picked, then in level-ups for upgrading (all stat upgrades)
  - `"level_up"`: Only in level-ups (currently unused pattern)
- **Card Selection Logic**: Uses `.is_empty()` checks instead of `.size() > 0` for proper dictionary validation
- **Category Prioritization**: Guarantees one card from each type when possible (weapon → Tarik → player)
- **Repeatability Logic**: 
  - Weapon swap cards remain in chest pool after selection (repeatable)
  - Tarik weapon equips remain in chest pool after selection (repeatable)
  - Player/Tarik stat upgrades appear once in chests, then move to level-up pool
- **Run-Scoped APIs**: Integration with GameData run tracking (`grant_run_card()`, `has_run_card()`, etc.)
- **Explicit Mode Handling**: `get_event_cards(amount, mode)` requires explicit "chest" or "level_up" parameter
- **All Stat Cards Levelable**: Player and Tarik stat upgrades all have `levelable: true` with max_level 5-10

### Local Cultural Context
Game features Bosnian cultural references in card names and descriptions (e.g., "Ćevap S Vezom", "Baščaršijska Oštrica"). When adding content, maintain this local flavor and humor style.