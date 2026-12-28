using System.Linq;
using RimWorld;
using UniversalSqueaker.Hosting;
using UniversalSqueaker.Sdk;
using UnityEngine;
using Verse;

namespace SqueakyRatkin;

public sealed class RatkinVoiceMod : Mod
{
    private const string VoiceDef = "SR_OfficialExample_Race";
    private readonly UsClient client;
    private readonly RatkinVoiceSettings? settings;
    private UsPack? voice;

    public RatkinVoiceMod(ModContentPack content) : base(content)
    {
        // This assembly is mounted only without the official US product.
        client = new UsClient(UsHost.Attach(content));
        if (!client.Accepted)
        {
            Log.Warning($"[Squeaky Ratkin] {client.Failure}");
            return;
        }

        settings = GetSettings<RatkinVoiceSettings>();
        // The first publication makes our domain ready. Waiting for Ready here would deadlock it.
        client.OnCatalog(Configure);
    }

    private void Configure(UsCatalog catalog)
    {
        voice = catalog.Packs.FirstOrDefault(p => p.PackageId == client.PackageId && p.DefName == VoiceDef);
        if (voice != null && settings != null) Publish(voice, settings.Enabled);
    }

    private bool Publish(UsPack pack, bool enabled)
    {
        // Use the catalog's canonical key and exact target. An empty row deselects this pack.
        var selection = new UsSelection
        {
            Family = pack.Family, Namespace = pack.Namespace, Target = pack.Target, Child = pack.Child,
            Keys = enabled ? [pack.Key] : []
        };
        var snapshot = new UsSnapshot { Selections = [selection] };
        string failure = client.Publish(snapshot);
        if (failure.Length == 0) return true;
        Log.Warning($"[Squeaky Ratkin] {failure}");
        return false;
    }

    private bool CanEdit => voice != null && settings != null && client.Ready && client.CanWrite;

    public override string SettingsCategory() => CanEdit ? "SR_Title".Translate() : "";

    public override void DoSettingsWindowContents(Rect inRect)
    {
        if (!CanEdit || settings == null || voice == null) return;
        var listing = new Listing_Standard();
        listing.Begin(inRect);
        bool enabled = settings.Enabled;
        listing.CheckboxLabeled("SR_EnableVoice".Translate(), ref enabled);
        listing.End();
        if (enabled == settings.Enabled) return;

        if (Publish(voice, enabled)) settings.Enabled = enabled;
        else Messages.Message("SR_ChangeFailed".Translate(), MessageTypeDefOf.RejectInput, false);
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
