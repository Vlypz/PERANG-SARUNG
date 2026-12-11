using System;
using UnityEngine;

namespace PerangSarung
{
    public enum CharacterLifeState
    {
        Alive = 0,
        KnockedDown = 1,
        Eliminated = 2
    }

    public enum ArmorTier
    {
        None = 0,
        Tier1 = 1,
        Tier2 = 2,
        Tier3 = 3
    }

    /// <summary>
    /// Non-graphic, match-only health and armor state. This class contains game rules,
    /// not real-world fighting or injury guidance.
    /// </summary>
    public sealed class PlayerVitals : MonoBehaviour
    {
        [Header("Match identity")]
        [SerializeField] private MatchMode matchMode = MatchMode.Squad;
        [SerializeField] private int teamId;

        [Header("Health")]
        [SerializeField, Min(1)] private float maximumHealth = 200f;
        [SerializeField, Min(1)] private float knockdownHealth = 100f;
        [SerializeField, Min(1)] private float knockdownTimeoutSeconds = 90f;
        [SerializeField, Min(1)] private float reviveHealth = 50f;

        [Header("Armor")]
        [SerializeField] private ArmorTier armorTier = ArmorTier.None;
        [SerializeField, Min(0)] private float armorDurability = 100f;
        [SerializeField, Min(1)] private float maximumArmorDurability = 100f;

        private float currentHealth;
        private float currentKnockdownHealth;
        private float knockdownTimeRemaining;
        private bool reviveLocked;

        public event Action<PlayerVitals> StateChanged;
        public event Action<PlayerVitals> HealthChanged;
        public event Action<PlayerVitals> DamageReceived;

        public CharacterLifeState State { get; private set; } = CharacterLifeState.Alive;
        public float CurrentHealth { get { return currentHealth; } }
        public float MaximumHealth { get { return maximumHealth; } }
        public float ArmorDurability { get { return armorDurability; } }
        public ArmorTier CurrentArmorTier { get { return armorTier; } }
        public int TeamId { get { return teamId; } }
        public MatchMode Mode { get { return matchMode; } }
        public int DamageSequence { get; private set; }
        public float KnockdownTimeRemaining { get { return knockdownTimeRemaining; } }

        private void Awake()
        {
            currentHealth = maximumHealth;
            currentKnockdownHealth = knockdownHealth;
            armorDurability = Mathf.Clamp(armorDurability, 0f, maximumArmorDurability);
        }

        private void Update()
        {
            if (State != CharacterLifeState.KnockedDown || reviveLocked)
                return;

            knockdownTimeRemaining -= Time.deltaTime;
            if (knockdownTimeRemaining <= 0f)
                Eliminate();
        }

        public void Configure(MatchMode mode, int assignedTeamId, ArmorTier startingArmor = ArmorTier.None)
        {
            matchMode = mode;
            teamId = assignedTeamId;
            EquipArmor(startingArmor, maximumArmorDurability);
        }

        public void EquipArmor(ArmorTier tier, float durability = 100f)
        {
            armorTier = tier;
            armorDurability = tier == ArmorTier.None
                ? 0f
                : Mathf.Clamp(durability, 0f, maximumArmorDurability);
        }

        /// <summary>Applies abstract in-game points. Armor reduces the amount.</summary>
        public void ApplyGameDamage(float points)
        {
            if (points <= 0f || State == CharacterLifeState.Eliminated)
                return;

            DamageSequence++;
            DamageReceived?.Invoke(this);

            if (State == CharacterLifeState.KnockedDown)
            {
                currentKnockdownHealth = Mathf.Max(0f, currentKnockdownHealth - points);
                if (currentKnockdownHealth <= 0f)
                    Eliminate();
                return;
            }

            float reduction = GetArmorReduction();
            float absorbed = points * reduction;
            float remaining = points - absorbed;

            if (absorbed > 0f)
            {
                armorDurability = Mathf.Max(0f, armorDurability - absorbed * 0.75f);
                if (armorDurability <= 0f)
                    armorTier = ArmorTier.None;
            }

            currentHealth = Mathf.Max(0f, currentHealth - remaining);
            HealthChanged?.Invoke(this);

            if (currentHealth <= 0f)
            {
                if (matchMode == MatchMode.Solo)
                    Eliminate();
                else
                    EnterKnockdown();
            }
        }

        /// <summary>Zone pressure bypasses armor and remains a separate game rule.</summary>
        public void ApplyZonePressure(float points)
        {
            if (points <= 0f || State != CharacterLifeState.Alive)
                return;

            DamageSequence++;
            currentHealth = Mathf.Max(0f, currentHealth - points);
            HealthChanged?.Invoke(this);

            if (currentHealth <= 0f)
            {
                if (matchMode == MatchMode.Solo)
                    Eliminate();
                else
                    EnterKnockdown();
            }
        }

        public void RestoreHealth(float points)
        {
            if (points <= 0f || State != CharacterLifeState.Alive)
                return;

            currentHealth = Mathf.Min(maximumHealth, currentHealth + points);
            HealthChanged?.Invoke(this);
        }

        private float GetArmorReduction()
        {
            if (armorDurability <= 0f)
                return 0f;

            float baseReduction;
            switch (armorTier)
            {
                case ArmorTier.Tier1: baseReduction = 0.15f; break;
                case ArmorTier.Tier2: baseReduction = 0.30f; break;
                case ArmorTier.Tier3: baseReduction = 0.45f; break;
                default: baseReduction = 0f; break;
            }

            float durabilityRatio = maximumArmorDurability <= 0f
                ? 0f
                : armorDurability / maximumArmorDurability;

            return Mathf.Clamp01(baseReduction * durabilityRatio);
        }

        private void EnterKnockdown()
        {
            if (State != CharacterLifeState.Alive)
                return;

            State = CharacterLifeState.KnockedDown;
            currentHealth = 0f;
            currentKnockdownHealth = knockdownHealth;
            knockdownTimeRemaining = knockdownTimeoutSeconds;
            reviveLocked = false;
            StateChanged?.Invoke(this);
        }

        public bool TryBeginRevive()
        {
            if (matchMode == MatchMode.Solo ||
                State != CharacterLifeState.KnockedDown ||
                reviveLocked)
                return false;

            reviveLocked = true;
            return true;
        }

        public void CancelRevive()
        {
            if (State == CharacterLifeState.KnockedDown)
                reviveLocked = false;
        }

        public bool CompleteRevive()
        {
            if (State != CharacterLifeState.KnockedDown || !reviveLocked)
                return false;

            State = CharacterLifeState.Alive;
            currentHealth = Mathf.Clamp(reviveHealth, 1f, maximumHealth);
            currentKnockdownHealth = knockdownHealth;
            knockdownTimeRemaining = 0f;
            reviveLocked = false;
            HealthChanged?.Invoke(this);
            StateChanged?.Invoke(this);
            return true;
        }

        public void Eliminate()
        {
            if (State == CharacterLifeState.Eliminated)
                return;

            State = CharacterLifeState.Eliminated;
            currentHealth = 0f;
            currentKnockdownHealth = 0f;
            reviveLocked = false;
            StateChanged?.Invoke(this);
        }

        public void ResetForNewMatch(MatchMode mode, int assignedTeamId)
        {
            matchMode = mode;
            teamId = assignedTeamId;
            State = CharacterLifeState.Alive;
            currentHealth = maximumHealth;
            currentKnockdownHealth = knockdownHealth;
            knockdownTimeRemaining = 0f;
            reviveLocked = false;
            DamageSequence = 0;
            HealthChanged?.Invoke(this);
            StateChanged?.Invoke(this);
        }
    }
}
