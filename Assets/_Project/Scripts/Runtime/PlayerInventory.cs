using System;
using System.Collections.Generic;
using UnityEngine;

namespace PerangSarung
{
    [Serializable]
    public sealed class InventoryEntry
    {
        public ToolItemDefinition item;
        [Min(0)] public int amount;
    }

    public sealed class PlayerInventory : MonoBehaviour
    {
        [SerializeField, Min(1f)] private float maximumWeight = 30f;
        [SerializeField] private List<InventoryEntry> entries = new List<InventoryEntry>();

        public event Action InventoryChanged;

        public IReadOnlyList<InventoryEntry> Entries { get { return entries; } }
        public float CurrentWeight
        {
            get
            {
                float total = 0f;
                for (int i = 0; i < entries.Count; i++)
                {
                    if (entries[i].item != null)
                        total += entries[i].item.weight * entries[i].amount;
                }
                return total;
            }
        }

        public bool TryAdd(ToolItemDefinition item, int amount = 1)
        {
            if (item == null || amount <= 0)
                return false;

            if (CurrentWeight + item.weight * amount > maximumWeight)
                return false;

            InventoryEntry existing = entries.Find(entry => entry.item == item);
            if (existing != null)
            {
                if (existing.amount + amount > item.maxStack)
                    return false;

                existing.amount += amount;
            }
            else
            {
                if (amount > item.maxStack)
                    return false;

                entries.Add(new InventoryEntry { item = item, amount = amount });
            }

            InventoryChanged?.Invoke();
            return true;
        }

        public bool TryUse(string itemId, PlayerVitals owner)
        {
            if (string.IsNullOrWhiteSpace(itemId) || owner == null)
                return false;

            InventoryEntry entry = entries.Find(candidate =>
                candidate.item != null && candidate.item.itemId == itemId);

            if (entry == null || entry.amount <= 0)
                return false;

            ToolItemDefinition item = entry.item;
            if (item.category != ToolCategory.Medical &&
                item.category != ToolCategory.Recovery)
                return false;

            if (owner.State != CharacterLifeState.Alive ||
                owner.CurrentHealth >= owner.MaximumHealth ||
                item.effectValue <= 0f)
                return false;

            owner.RestoreHealth(item.effectValue);
            entry.amount--;

            if (entry.amount <= 0)
                entries.Remove(entry);

            InventoryChanged?.Invoke();
            return true;
        }
    }

    [RequireComponent(typeof(Collider))]
    public sealed class LootPickup : MonoBehaviour
    {
        [SerializeField] private ToolItemDefinition item;
        [SerializeField, Min(1)] private int amount = 1;

        public void Configure(ToolItemDefinition definition, int stack = 1)
        {
            item = definition;
            amount = Mathf.Max(1, stack);
        }

        private void Reset()
        {
            Collider hitbox = GetComponent<Collider>();
            hitbox.isTrigger = true;
        }

        private void OnTriggerEnter(Collider other)
        {
            PlayerInventory inventory = other.GetComponentInParent<PlayerInventory>();
            if (inventory != null && inventory.TryAdd(item, amount))
                Destroy(gameObject);
        }
    }
}
