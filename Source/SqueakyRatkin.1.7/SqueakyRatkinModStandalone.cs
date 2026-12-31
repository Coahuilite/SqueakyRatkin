using System;
using System.Linq;
using RimWorld;
using UniversalSqueaker.Hosting;
using UniversalSqueaker.Sdk;
using UnityEngine;
using Verse;

namespace SqueakyRatkin;

public sealed class SqueakyRatkinModStandalone : Mod
{
    private const string VoiceDef = "SR_OfficialExample_Race";
    private readonly UsClient client;
    private readonly SqueakyRatkinSettingsStandalone? settings;
    private UsPack? voice;
    private bool reportedMissingVoice;

    public SqueakyRatkinModStandalone(ModContentPack content) : base(content)
    {
        client = new UsClient(UsHost.Attach(content));
        if (!client.Accepted)
        {
            Log.Warning($"[Squeaky Ratkin] {client.Failure}");
            return;
        }

        settings = GetSettings<SqueakyRatkinSettingsStandalone>();
        try
        {
            client.OnCatalog(Configure);
        }
        catch (Exception ex)
        {
            voice = null;
            Log.Warning($"[Squeaky Ratkin] CatalogRegistrationFailed: {ex.GetType().Name}");
        }
    }

    private void Configure(UsCatalog catalog)
    {
        voice = catalog.Packs.FirstOrDefault(p => p.PackageId == client.PackageId && p.DefName == VoiceDef);
        if (voice == null)
        {
            if (!reportedMissingVoice) Log.Warning($"[Squeaky Ratkin] VoicePackMissing: {VoiceDef}");
            reportedMissingVoice = true;
            return;
        }
        if (settings != null) Publish(voice, settings.Enabled);
    }

    private bool Publish(UsPack pack, bool enabled)
    {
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
        bool enabled = settings.Enabled;
        bool search = VoiceSettingsView.Draw(inRect, ref enabled, managed: false);
        if (search) Application.OpenURL("https://steamcommunity.com/workshop/browse/?appid=294100&searchtext=Universal%20Squeaker");
        if (enabled == settings.Enabled) return;

        if (Publish(voice, enabled)) settings.Enabled = enabled;
        else Messages.Message("SR_ChangeFailed".Translate(), MessageTypeDefOf.RejectInput, false);
    }

    public override void WriteSettings()
    {
        if (CanEdit && Scribe.mode == LoadSaveMode.Inactive) base.WriteSettings();
    }
}

public sealed class SqueakyRatkinSettingsStandalone : ModSettings
{
    public bool Enabled = true;

    public override void ExposeData() => Scribe_Values.Look(ref Enabled, "enabled", true);
}
