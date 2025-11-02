# Tarik Granade Ability Implementation

## Overview
Tarik now has a granade throwing ability that can be unlocked via cards and leveled up. The granade flies in an arc and explodes on landing (or contact with enemies), dealing area damage with distance-based falloff.

## Files Created/Modified

### New Files
- **`scripts/weapons/granade.gd`** - Granade projectile script with arc trajectory and explosion logic
- **`scenes/weapons/granade.tscn`** - Granade scene with sprite and collision (explosion area created programmatically)

### Modified Files
1. **`scripts/systems/gameData.gd`** - Uses existing `card_levels` system to track ability level
2. **`scripts/systems/cardPool.gd`** - Added "Tarikova Granata" card and `tarikEquipGranade()` function
3. **`scripts/components/tarik.gd`** - Added granade throwing logic and cooldown system

## How It Works

### Granade Mechanics
- **Base Damage**: 50 (scales +10 per level)
- **Base Explosion Radius**: 300 units (scales +20 per level)
- **Damage Falloff**: 100% at center, 50% at edge (linear interpolation)
- **Knockback**: 500 units
- **Arc Trajectory**: Physics-based parabolic flight with gravity (980 px/s²)
- **Explosion Trigger**: Detonates when reaching target Y position or on contact with enemies
- **Visual Effects**: 200 orange/red particles with fade-out (0.3s-0.5s), large scale (10-25)
- **Perspective Scaling**: Scales with Y position like other game objects (0.8-2.5 scale)
- **Max Lifetime**: 5 seconds before auto-despawn

### Technical Implementation
- **Programmatic Explosion Area**: Each granade creates its own `Area2D` for explosion detection in `_ready()`, preventing state issues between multiple granades
- **Physics Timing**: Uses `await get_tree().create_timer(0.05).timeout` to ensure explosion area is fully registered by physics engine before damage queries
- **Collision Layers**: 
  - Granade body: layer 0, mask 256 (detects enemy hurtboxes for early detonation)
  - Explosion area: layer 0, mask 256 (queries enemy hurtboxes for damage)

### Tarik Throwing Logic
- **Cooldown**: 2 seconds between throws
- **Range**: Uses same shooting range as weapons (1800 units)
- **Priority**: Checks granade throw opportunity in `_physics_process()` before other actions
- **Targeting**: Throws at nearest enemy's position
- **Spawn Position**: Offset 250 units above Tarik (simulates hand position)
- **Auto-Equipped**: Ability is automatically granted and leveled to 1 on first run for testing

### Leveling System
- **Initial Unlock**: Card appears in chests (acquisition: "both")
- **Max Level**: 10
- **Per Level Bonuses**:
  - +10 damage (Level 1: 50, Level 10: 140)
  - +20 explosion radius (Level 1: 320, Level 10: 500)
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
The granade ability is auto-equipped on game start for testing purposes (automatically granted and leveled to 1 in `tarik.gd`).

To test:
1. Start a new run
2. Tarik will immediately start throwing granades every 2 seconds at enemies
3. Observe arc trajectory and explosion effects
4. Open a chest or level up to find "Tarikova Granata" card
5. Select it to level up the ability (increases damage and explosion radius)
6. Watch the explosion radius grow with each level

**Debug Features:**
- Console prints for granade spawn, arc calculation, and explosion detection
- Visual explosion radius can be seen in debug mode
- Particle count and scaling for dramatic visual feedback

## Future Improvements (Optional)
- Add explosion sound effect (placeholder exists in code, needs audio file)
- Adjust cooldown time based on level (currently fixed at 2s)
- Add different granade types (fire, ice, poison, cluster)
- Add screen shake on explosion
- Implement charge-up mechanics for bigger explosions
- Add trajectory preview line
- Allow manual aiming (currently auto-targets nearest enemy)
- Add bounce mechanics before explosion
- Implement granade count/ammo system instead of cooldown
