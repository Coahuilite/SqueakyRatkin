using UniversalSqueaker;
using UniversalSqueaker.Hosting;
using UnityEngine;
using Verse;

namespace SqueakyRatkin;

public sealed class RatkinVoiceMod : Mod
{
    private readonly UsHostBinding service;
    private readonly RatkinVoiceSettings? settings;

    public RatkinVoiceMod(ModContentPack content) : base(content)
    {
        service = UsHost.Attach(content);
        if (!service.IsAccepted || service.IsManaged) return;

        settings = GetSettings<RatkinVoiceSettings>();
        // US binds native audio on its second pass through the growing startup queue.
        LongEventHandler.ExecuteWhenFinished(() => LongEventHandler.ExecuteWhenFinished(() =>
        {
            // An asynchronous event can still hold the write lock while draining callbacks.
            if (LongEventHandler.ShouldWaitForEvent)
                LongEventHandler.QueueLongEvent(() => { }, null, false, null, forceHideUI: true, callback: ApplyPreference);
            else
                ApplyPreference();
        }));
    }

    private bool CanEdit => settings != null && !service.IsManaged && service.CanWriteSettings;

    private void ApplyPreference()
    {
        if (CanEdit) UsHostPacks.SetEnabled("SR_OfficialExample_Race", settings!.Enabled);
    }

    public override string SettingsCategory() => CanEdit ? "SR_Title".Translate() : "";

    public override void DoSettingsWindowContents(Rect inRect)
    {
        if (!CanEdit) return;
        var listing = new Listing_Standard();
        listing.Begin(inRect);
        bool previous = settings!.Enabled;
        listing.CheckboxLabeled("SR_EnableVoice".Translate(), ref settings.Enabled);
        listing.End();
        if (previous != settings.Enabled) ApplyPreference();
    }

    public override void WriteSettings()
    {
        if (CanEdit) base.WriteSettings();
    }
}

public sealed class RatkinVoiceSettings : ModSettings
{
    public bool Enabled = true;

    public override void ExposeData() => Scribe_Values.Look(ref Enabled, "enabled", true);
}
