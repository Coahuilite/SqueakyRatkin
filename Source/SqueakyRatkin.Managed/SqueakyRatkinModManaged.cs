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
        var listing = new Listing_Standard();
        listing.Begin(inRect);
        bool standalone = false;
        Widgets.CheckboxLabeled(listing.GetRect(30f), "SR_StandaloneSwitch".Translate(), ref standalone, disabled: true);
        listing.GapLine();
        listing.Label("SR_Managed".Translate());
        listing.Label("SR_Assign".Translate());
        listing.Gap();
        bool open = listing.ButtonText("SR_OpenUs".Translate(), widthPct: 0.4f);
        if (unavailable) listing.Label("SR_Unavailable".Translate());
        listing.Gap();
        listing.Label("SR_Restore".Translate());
        listing.End();
        if (!open) return;

        // Resolve on click so both load orders and language reloads use the current mod handle.
        var us = LoadedModManager.ModHandles.FirstOrDefault(mod =>
            string.Equals(mod.Content?.PackageIdPlayerFacing, "coahuilite.universalsqueaker", StringComparison.OrdinalIgnoreCase)
            && !string.IsNullOrEmpty(mod.SettingsCategory()));
        unavailable = us == null;
        if (us != null) Find.WindowStack.Add(new Dialog_ModSettings(us));
    }
}
