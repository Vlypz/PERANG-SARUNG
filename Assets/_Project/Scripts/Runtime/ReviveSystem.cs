using System;
using System.Collections;
using UnityEngine;

namespace PerangSarung
{
    /// <summary>
    /// Teammate revive flow for Duo and Squad. The caller can wire this to a UI button
    /// or an interaction prompt when the production HUD is added.
    /// </summary>
    public sealed class ReviveSystem : MonoBehaviour
    {
        [SerializeField, Min(0.1f)] private float reviveDurationSeconds = 6f;
        [SerializeField, Min(0.5f)] private float interactionRange = 2.5f;

        private PlayerVitals reviver;
        private Coroutine activeRoutine;
        private PlayerVitals activeTarget;

        public event Action<PlayerVitals, PlayerVitals> ReviveCompleted;
        public event Action<PlayerVitals, PlayerVitals> ReviveCancelled;

        private void Awake()
        {
            reviver = GetComponent<PlayerVitals>();
        }

        public bool TryStartRevive(PlayerVitals target)
        {
            if (activeRoutine != null || reviver == null || target == null)
                return false;

            if (!CanReviveTarget(target) || !target.TryBeginRevive())
                return false;

            activeTarget = target;
            activeRoutine = StartCoroutine(ReviveRoutine(target));
            return true;
        }

        public void CancelCurrentRevive()
        {
            if (activeRoutine == null)
                return;

            StopCoroutine(activeRoutine);
            activeRoutine = null;
            if (activeTarget != null)
            {
                activeTarget.CancelRevive();
                ReviveCancelled?.Invoke(reviver, activeTarget);
            }
            activeTarget = null;
        }

        private bool CanReviveTarget(PlayerVitals target)
        {
            if (reviver.State != CharacterLifeState.Alive ||
                target.State != CharacterLifeState.KnockedDown ||
                reviver.Mode == MatchMode.Solo ||
                target.Mode == MatchMode.Solo)
                return false;

            if (reviver.TeamId != target.TeamId || reviver.TeamId < 0)
                return false;

            return Vector3.Distance(transform.position, target.transform.position) <= interactionRange;
        }

        private IEnumerator ReviveRoutine(PlayerVitals target)
        {
            int damageSequenceAtStart = reviver.DamageSequence;
            float elapsed = 0f;

            while (elapsed < reviveDurationSeconds)
            {
                bool interrupted =
                    reviver == null ||
                    target == null ||
                    reviver.State != CharacterLifeState.Alive ||
                    reviver.DamageSequence != damageSequenceAtStart ||
                    !CanReviveTarget(target);

                if (interrupted)
                {
                    if (target != null)
                    {
                        target.CancelRevive();
                        ReviveCancelled?.Invoke(reviver, target);
                    }

                    activeRoutine = null;
                    activeTarget = null;
                    yield break;
                }

                elapsed += Time.deltaTime;
                yield return null;
            }

            bool completed = target != null && target.CompleteRevive();
            if (completed)
                ReviveCompleted?.Invoke(reviver, target);
            else if (target != null)
                target.CancelRevive();

            activeRoutine = null;
            activeTarget = null;
        }

        private void OnDisable()
        {
            CancelCurrentRevive();
        }
    }
}
