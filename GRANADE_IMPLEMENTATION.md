# Tarik Granade Ability Implementation

## Overview
Tarik now has a granade throwing ability that can be unlocked via cards and leveled up. The granade explodes on contact with enemies, dealing area damage with falloff.

## Files Created/Modified

### New Files
- **`scripts/weapons/granade.gd`** - Granade projectile script with explosion logic

### Modified Files
1. **`scenes/weapons/granade.tscn`** - Attached granade script to existing scene
2. **`scripts/systems/gameData.gd`** - Uses existing `card_levels` system to track ability level
3. **`scripts/systems/cardPool.gd`** - Added "Tarikova Granata" card and `tarikEquipGranade()` function
4. **`scripts/components/tarik.gd`** - Added granade throwing logic and cooldown system

## How It Works

### Granade Mechanics
- **Base Damage**: 50 (scales +10 per level)
- **Explosion Radius**: 75 units (scales +5 per level)
- **Damage Falloff**: 100% at center, 50% at edge
- **Knockback**: 500 units
- **Visual Effects**: Orange/red particle explosion
- **Perspective Scaling**: Scales with Y position like other game objects

### Tarik Throwing Logic
- **Cooldown**: 8 seconds between throws
- **Range**: Uses same shooting range as weapons (1800 units)
- **Priority**: Checks granade throw after weapon attack
- **Targeting**: Throws at nearest enemy

### Leveling System
- **Initial Unlock**: Card appears in chests (acquisition: "both")
- **Max Level**: 10
- **Per Level Bonuses**:
  - +10 damage
  - +5 explosion radius
- **Tracked in**: `GameData.card_levels["tarik_upgrades:tarik_granade"]`

## Data Structure

### Using Existing Card System
The granade ability leverages the existing `card_levels` and `unlocked_cards` infrastructure:

```gdscript
# Card level tracking (already exists in GameData)
GameData.card_levels["tarik_upgrades:tarik_granade"] = 0  # 0 = not picked yet, 1-10 = ability level

# Card unlocking (already exists in GameData)
GameData.unlocked_cards["tarik_upgrades"] = ["tarik_granade", ...]
```

**How it works:**
- When the card is picked the first time: `card_levels` goes from 0 → 1 (ability unlocked)
- Each subsequent pick: `card_levels` increments (ability levels up)
- `can_throw_granade()` checks if `card_level > 0` (ability is unlocked)
- Granade damage/radius scale with the `card_level` value

**Benefits:**
- No new data structures needed
- Consistent with other upgradeable cards (player stats, Tarik stats)
- Automatically handled by existing save/load systems
- Works seamlessly with CardPool's level-up logic

## Card Details
```gdscript
{
    "id": "tarik_granade",
    "name": "Tarikova Granata",
    "description": "Tarik baca granate na neprijatelje - eksplozivna područna šteta!",
    "apply": tarikEquipGranade,
    "cost": 150,
    "acquisition": "both",  // Appears in chests, levelable via level-ups
    "levelable": true,
    "max_level": 10
}
```

## Testing
The granade card is pre-unlocked in `GameData.unlocked_cards["tarik_upgrades"]` for easy testing.

To test:
1. Start a new run
2. Open a chest or level up
3. Select "Tarikova Granata" card
4. Tarik will throw granades every 8 seconds at enemies
5. Level it up to increase damage and explosion radius

## Future Improvements (Optional)
- Add explosion sound effect (placeholder exists in code)
- Adjust cooldown time based on level
- Add visual arc trajectory for thrown granade
- Add screen shake on explosion
- Implement different granade types (fire, ice, etc.)
- Add charge-up mechanics for bigger explosions
