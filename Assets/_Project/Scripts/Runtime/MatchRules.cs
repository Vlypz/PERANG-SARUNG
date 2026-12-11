using System;

namespace PerangSarung
{
    public enum MatchMode
    {
        Solo = 0,
        Duo = 1,
        Squad = 2
    }

    public enum BotPolicy
    {
        Disabled = 0,
        FillOpenSlots = 1
    }

    [Serializable]
    public sealed class MatchRules
    {
        public const int MaximumPlayers = 50;

        public MatchMode Mode { get; private set; }
        public BotPolicy Bots { get; private set; }
        public bool UsesDynamicSafeZone { get; private set; }

        public int TeamSize
        {
            get
            {
                switch (Mode)
                {
                    case MatchMode.Duo: return 2;
                    case MatchMode.Squad: return 4;
                    default: return 1;
                }
            }
        }

        private MatchRules(MatchMode mode, BotPolicy bots, bool dynamicSafeZone)
        {
            Mode = mode;
            Bots = bots;
            UsesDynamicSafeZone = dynamicSafeZone;
        }

        public static MatchRules Create(MatchMode mode, bool botsEnabled = false)
        {
            return new MatchRules(
                mode,
                botsEnabled ? BotPolicy.FillOpenSlots : BotPolicy.Disabled,
                true);
        }

        public int GetMaximumTeamCount()
        {
            return (int)Math.Ceiling((double)MaximumPlayers / TeamSize);
        }
    }
}
