using System;
using UnityEngine;

namespace PerangSarung
{
    [Serializable]
    public struct SafeZonePhase
    {
        [Min(0f)] public float waitSeconds;
        [Min(0.1f)] public float shrinkSeconds;
        [Range(0.2f, 0.95f)] public float radiusMultiplier;
        [Min(0f)] public float outsideDamagePerSecond;
    }

    /// <summary>
    /// Server-ready safe-zone rules. In this local foundation it simulates the zone
    /// on the active scene; multiplayer authority must later move to the match server.
    /// </summary>
    public sealed class DynamicSafeZone : MonoBehaviour
    {
        [SerializeField, Min(5f)] private float startingRadius = 220f;
        [SerializeField, Min(3f)] private float minimumRadius = 12f;
        [SerializeField] private SafeZonePhase[] phases =
        {
            new SafeZonePhase { waitSeconds = 35f, shrinkSeconds = 35f, radiusMultiplier = 0.72f, outsideDamagePerSecond = 2f },
            new SafeZonePhase { waitSeconds = 25f, shrinkSeconds = 30f, radiusMultiplier = 0.68f, outsideDamagePerSecond = 4f },
            new SafeZonePhase { waitSeconds = 20f, shrinkSeconds = 25f, radiusMultiplier = 0.62f, outsideDamagePerSecond = 7f },
            new SafeZonePhase { waitSeconds = 15f, shrinkSeconds = 20f, radiusMultiplier = 0.55f, outsideDamagePerSecond = 10f },
            new SafeZonePhase { waitSeconds = 10f, shrinkSeconds = 18f, radiusMultiplier = 0.48f, outsideDamagePerSecond = 14f }
        };

        public LineRenderer ZoneLine { get; set; }
        public Vector3 CurrentCenter { get; private set; }
        public float CurrentRadius { get; private set; }

        private int phaseIndex;
        private float phaseTimer;
        private float damageTimer;
        private float phaseStartRadius;
        private float phaseTargetRadius;
        private Vector3 phaseStartCenter;
        private Vector3 phaseTargetCenter;
        private bool isShrinking;

        private void Start()
        {
            StartMatch(transform.position);
        }

        public void ConfigureDeveloperTestValues(float radius, float smallestRadius)
        {
            startingRadius = Mathf.Max(5f, radius);
            minimumRadius = Mathf.Clamp(smallestRadius, 3f, startingRadius);
        }

        public void StartMatch(Vector3 center)
        {
            CurrentCenter = center;
            CurrentRadius = startingRadius;
            phaseIndex = 0;
            phaseTimer = 0f;
            damageTimer = 0f;
            isShrinking = false;
            UpdateZoneLine();
        }

        private void Update()
        {
            AdvanceZone(Time.deltaTime);
            ApplyOutsidePressure(Time.deltaTime);
            UpdateZoneLine();
        }

        private void AdvanceZone(float deltaTime)
        {
            if (phases == null || phases.Length == 0 || phaseIndex >= phases.Length)
                return;

            SafeZonePhase phase = phases[phaseIndex];

            if (!isShrinking)
            {
                phaseTimer += deltaTime;
                if (phaseTimer < phase.waitSeconds)
                    return;

                phaseTimer = 0f;
                isShrinking = true;
                phaseStartRadius = CurrentRadius;
                phaseTargetRadius = Mathf.Max(minimumRadius, CurrentRadius * phase.radiusMultiplier);
                phaseStartCenter = CurrentCenter;

                Vector2 offset = UnityEngine.Random.insideUnitCircle * (CurrentRadius * 0.28f);
                phaseTargetCenter = CurrentCenter + new Vector3(offset.x, 0f, offset.y);
            }
            else
            {
                phaseTimer += deltaTime;
                float t = Mathf.Clamp01(phaseTimer / Mathf.Max(0.1f, phase.shrinkSeconds));
                CurrentRadius = Mathf.Lerp(phaseStartRadius, phaseTargetRadius, t);
                CurrentCenter = Vector3.Lerp(phaseStartCenter, phaseTargetCenter, t);

                if (t >= 1f)
                {
                    phaseIndex++;
                    phaseTimer = 0f;
                    isShrinking = false;
                }
            }
        }

        private void ApplyOutsidePressure(float deltaTime)
        {
            damageTimer += deltaTime;
            if (damageTimer < 1f)
                return;

            float step = damageTimer;
            damageTimer = 0f;
            float damage = GetOutsideDamagePerSecond() * step;
            if (damage <= 0f)
                return;

            PlayerVitals[] players = FindObjectsOfType<PlayerVitals>();
            for (int i = 0; i < players.Length; i++)
            {
                PlayerVitals player = players[i];
                if (player == null || player.State != CharacterLifeState.Alive)
                    continue;

                Vector3 flatPosition = player.transform.position;
                flatPosition.y = CurrentCenter.y;

                if (Vector3.Distance(flatPosition, CurrentCenter) > CurrentRadius)
                    player.ApplyZonePressure(damage);
            }
        }

        private float GetOutsideDamagePerSecond()
        {
            if (phases == null || phases.Length == 0)
                return 0f;

            int activeIndex = Mathf.Clamp(phaseIndex, 0, phases.Length - 1);
            return phases[activeIndex].outsideDamagePerSecond;
        }

        private void UpdateZoneLine()
        {
            if (ZoneLine == null)
                return;

            const int segments = 72;
            ZoneLine.positionCount = segments;
            for (int i = 0; i < segments; i++)
            {
                float angle = i * Mathf.PI * 2f / segments;
                Vector3 point = CurrentCenter + new Vector3(
                    Mathf.Cos(angle) * CurrentRadius,
                    0.15f,
                    Mathf.Sin(angle) * CurrentRadius);
                ZoneLine.SetPosition(i, point);
            }
        }

        public bool IsInside(Vector3 worldPosition)
        {
            worldPosition.y = CurrentCenter.y;
            return Vector3.Distance(worldPosition, CurrentCenter) <= CurrentRadius;
        }
    }
}
