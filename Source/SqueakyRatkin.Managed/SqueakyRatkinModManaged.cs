using System;
using System.Linq;
using RimWorld;
using UnityEngine;
using Verse;

namespace SqueakyRatkin;

// Loaded instead of the standalone host. This launcher never opens SR settings or binds to US.
public sealed class SqueakyRatkinModManaged(ModContentPack content) : Mod(content)
{
    private bool unavailable;

    public override string SettingsCategory() => "SR_Title".Translate();

    public override void DoSettingsWindowContents(Rect inRect)
    {
        bool standalone = false;
        if (!VoiceSettingsView.Draw(inRect, ref standalone, managed: true, unavailable)) return;

        // Resolve on click so both load orders and language reloads use the current mod handle.
        var us = LoadedModManager.ModHandles.FirstOrDefault(mod =>
            string.Equals(mod.Content?.PackageIdPlayerFacing, "coahuilite.universalsqueaker", StringComparison.OrdinalIgnoreCase)
            && !string.IsNullOrEmpty(mod.SettingsCategory()));
        unavailable = us == null;
        if (us != null) Find.WindowStack.Add(new Dialog_ModSettings(us));
    }
}
