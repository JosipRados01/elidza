# Weapon Upgrade Card Flow

## Complete Flow Diagram

```
1. LEVEL UP TRIGGERED
   └─> LevelUpManager.trigger_level_up("level_up")
       └─> CardPool.get_event_cards(3, "level_up")
           └─> CardPool.get_level_up_choices(3)
               ├─> Creates dynamic weapon cards via create_weapon_upgrade_card()
               ├─> Creates dynamic Tarik weapon cards via create_tarik_weapon_upgrade_card()
               └─> Returns array of 3 cards with category field

2. DISPLAY CARDS
   └─> LevelUpUI.show_level_up(cards, "level_up")
       └─> Displays cards in UI buttons

3. USER SELECTS WEAPON UPGRADE CARD
   └─> LevelUpUI.select_card(index)
       └─> Gets selected card from card_choices
       └─> Calls CardPool.apply_levelup_selection(selection)
           └─> CardPool._level_up_card(category, card_dict)
               ├─> Detects weapon upgrade card (id == "upgrade_current_weapon")
               └─> Calls card_dict["apply"].call()
                   └─> CardPool.upgrade_current_weapon()
                       └─> GameData.player.get_current_weapon()
                       └─> current_weapon.levelUp()
                           ├─> weapon_level += 1
                           ├─> GameData.set_weapon_level(weapon_name, weapon_level)
                           └─> on_level_up() (virtual method override)

4. WEAPON SWAP (uses current weapon level)
   └─> Player.weapon_change(new_weapon_name, is_ranged)
       ├─> Gets current weapon level from current_weapon.get_weapon_level()
       ├─> Calculates target level directly: current_level + random(-1, 0, 1), clamped to 1-10
       │   └─> Variance applied inline, no GameData lookup needed
       ├─> Spawns new weapon
       └─> new_weapon.set_to_level(target_level)
           └─> Calls levelUp() multiple times to reach target_level
               └─> Each levelUp() saves to GameData.set_weapon_level()

5. WEAPON LEVEL PERSISTENCE
   └─> GameData stores weapon levels separately for player and Tarik
       ├─> weapon_levels = { "player": {}, "tarik": {} }
       ├─> set_weapon_level(weapon_name, level, owner) - saves weapon level for owner
       ├─> get_weapon_level(weapon_name, owner) - retrieves saved level (default 1)
       └─> increment_weapon_level(weapon_name, owner) - for upgrade cards
   
6. WEAPON OWNERSHIP
   └─> BaseWeapon has weapon_owner property ("player" or "tarik")
       ├─> Set by Tarik.equip_weapon() → weapon_owner = "tarik"
       ├─> Set by josip_lik.equip_weapon() → weapon_owner = "player"
       └─> Used by load_weapon_level() and levelUp() for separate tracking
   
6. WEAPON LOAD (on spawn)
   └─> BaseWeapon._ready()
       └─> load_weapon_level()
           └─> GameData.get_weapon_level(weapon_name, weapon_owner)
               └─> Returns saved level for this owner or default (1)
```

## Key Components

### CardPool.create_weapon_upgrade_card()
- Checks if player has a weapon
- Gets current weapon level
- Returns empty dict if weapon at max level (10)
- Creates dynamic card with current level info

### CardPool.upgrade_current_weapon()
- Gets player's current weapon
- Calls weapon.levelUp()
- This is the apply function for weapon upgrade cards

### BaseWeapon.levelUp()
- Increments weapon_level
- Saves to GameData.set_weapon_level()
- Calls on_level_up() for special effects
- Prints damage calculation

### BaseWeapon.load_weapon_level()
- Called in _ready()
- Loads saved level from GameData
- Defaults to 1 if no save

## Weapon Level Swap Logic

### How It Works
The new weapon level is **always** calculated from the **currently equipped** weapon's level:

1. **Player has Thompson at level 4**
   - Swap to Pixel AK → Pixel AK gets level 4 ±1 (3, 4, or 5)

2. **Level up Pixel AK to level 9**
   - Swap back to Thompson → Thompson gets level 9 ±1 (8, 9, or 10)
   - **Previous Thompson level of 4 is ignored**

3. **Key principle**: Current weapon's level is the baseline for all swaps
   - No lookup of target weapon's previous level
   - Simple inline calculation: `clamp(current_level + randi() % 3 - 1, 1, 10)`
   - GameData just stores levels, doesn't calculate swaps

### Implementation
```gdscript
# In Player.weapon_change() and Tarik.equip_weapon()
var current_weapon_level = current_weapon.get_weapon_level()  # Read current
var variance = randi() % 3 - 1  # -1, 0, or 1
var target_level = clamp(current_weapon_level + variance, 1, 10)  # Apply variance
new_weapon.set_to_level(target_level)  # Set new weapon to calculated level
```

### GameData Functions
- `get_weapon_level(name, owner)` - Returns stored level for owner (for persistence)
- `set_weapon_level(name, level, owner)` - Stores a weapon level for owner
- `increment_weapon_level(name, owner)` - For upgrade cards
- Owner parameter: "player" or "tarik" - keeps their weapon levels separate

**Why Separate Tracking?**
Player and Tarik can both use the same weapons (e.g., pixel_ak), but they level them up independently. Without separate tracking, they would overwrite each other's levels.

## Expected Log Output (When Working)

```
[CardPool:create_weapon_upgrade_card] Creating card for pixel_ak at level 5
[LevelUpUI] show_level_up mode=level_up cards_count=3
[LevelUpUI:select_card] ===== CARD SELECTED =====
[LevelUpUI:select_card] Card: Nadogradi Pixel AK-47 (upgrade_current_weapon)
[LevelUpUI:select_card] Mode: level_up
[LevelUpUI:select_card] Calling CardPool.apply_levelup_selection
[CardPool:apply_levelup_selection] Card: Nadogradi Pixel AK-47 (upgrade_current_weapon) in category: player_weapon
[CardPool:_level_up_card] This is a weapon upgrade card, calling apply function directly
[CardPool:upgrade_current_weapon] Called
[CardPool:upgrade_current_weapon] Current weapon: pixel_ak
[CardPool:upgrade_current_weapon] Calling levelUp() on pixel_ak
[BaseWeapon:levelUp] pixel_ak upgraded from level 5 to level 6
[BaseWeapon:levelUp] pixel_ak damage is now 45 (base: 20 + 25)
[BaseWeapon:levelUp] on_level_up() called for pixel_ak
[CardPool:upgrade_current_weapon] Successfully upgraded weapon

# Weapon swap logs
[Player] Swapping from pixel_thompson (level 10) to pixel_ak at level 9 (variance: -1)
[BaseWeapon:set_to_level] Setting pixel_ak from level 1 to level 9
[BaseWeapon:set_to_level] Applied 8 level-ups to pixel_ak, now at level 9
```

## Common Issues to Check

1. **Card not appearing in level-up menu**
   - Check if weapon level < 10
   - Check if create_weapon_upgrade_card() returns non-empty dict
   - Check get_level_up_choices() includes weapon in pool

2. **Apply function not called**
   - Check _level_up_card() detects weapon upgrade card ID
   - Check card_dict has "apply" field with Callable
   - Check apply_levelup_selection() is called (not apply_chest_selection)

3. **Level not incrementing**
   - Check BaseWeapon.levelUp() is actually called
   - Check GameData.set_weapon_level() is saving
   - Check weapon_level variable increments

4. **Level not carrying over correctly on weapon swap**
   - Check current_weapon.get_weapon_level() returns correct level
   - Check variance calculation is applied correctly
   - Check target_level is being passed to set_to_level()
   - Verify new weapon starts at calculated level, not stored level

5. **UI not updating or showing wrong info**
   - Weapon upgrade cards include level info in description (e.g., "na nivo 6/10")
   - UI should NOT add extra "[Level X/Y]" for weapon cards (they're special)
   - Check show_level_up() logs to see what text is being set
   - Check that button.text is actually updating
   - Verify card_choices array contains the right data

## UI Display Behavior

**Regular Cards (player/Tarik upgrades):**
```
Name: "Ćevap S Vezom [Level 3/10]"
Description: "Increase max HP by 20."
```

**Weapon Upgrade Cards:**
```
Name: "Nadogradi Pixel AK-47"
Description: "Nadogradi Pixel AK-47 na nivo 6/10 (šteta: 45)"
```
Note: Level info is already in the description, no extra [Level X/Y] added
