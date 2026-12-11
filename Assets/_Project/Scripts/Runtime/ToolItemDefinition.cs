using UnityEngine;

namespace PerangSarung
{
    // Only non-weapon tools and support equipment are represented in this catalog.
    public enum ToolCategory
    {
        Medical,
        Recovery,
        Carry,
        Navigation,
        Observation,
        Communication,
        Utility,
        Protection
    }

    public enum ItemRarity
    {
        Common,
        Uncommon,
        Rare,
        Epic,
        Legendary,
        Mythic
    }

    [CreateAssetMenu(menuName = "PERANG SARUNG/Loot Tool", fileName = "ToolItem")]
    public sealed class ToolItemDefinition : ScriptableObject
    {
        public string itemId;
        public string displayName;
        public ToolCategory category;
        public ItemRarity rarity;
        [Min(0.1f)] public float weight = 1f;
        [Min(1)] public int maxStack = 1;
        [Min(0f)] public float effectValue;
        [TextArea] public string description;
    }
}
