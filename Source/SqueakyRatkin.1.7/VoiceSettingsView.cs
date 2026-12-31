using UnityEngine;
using Verse;

namespace SqueakyRatkin;

// Compiled into each mutually exclusive 1.7 host. Navigation stays with the caller.
internal static class VoiceSettingsView
{
    private const float FingerY = 0.515f; // Fingertip in RottyPointing, measured from the top.
    private static readonly Color Gold = new Color32(242, 208, 145, 255);
    private static readonly Color Muted = new Color32(179, 190, 195, 255);
    private static Texture2D? rotty;

    public static bool Draw(Rect area, ref bool enabled, bool managed, bool unavailable = false)
    {
        var header = new Rect(area.x, area.y, area.width, 58f);
        DrawStatus(header, ref enabled, managed);

        if (rotty == null)
            rotty = ContentFinder<Texture2D>.Get("UI/SqueakyRatkin/RottyPointing", reportFailure: false);

        // Leave room above the ears. The cropped right and bottom edges meet the frame.
        const float headroom = 14f;
        float center = area.center.y;
        float maxHeight = (center - header.yMax - 20f - headroom) / FingerY;
        float height = Mathf.Min(maxHeight, area.width * 0.46f);
        float width = rotty == null ? 0f : height * rotty.width / rotty.height;
        float top = center - height * FingerY;
        var panel = new Rect(area.x, top - headroom, area.width, height + headroom + 1f);
        Widgets.DrawMenuSection(panel);
        if (rotty != null)
            Widgets.DrawTextureFitted(new Rect(panel.xMax - width - 1f, top, width, height), rotty, 1f);

        const float padding = 28f;
        float left = panel.x + padding;
        float textWidth = panel.width - width - padding * 2f;
        const float buttonHeight = 60f;
        var button = new Rect(left, center - buttonHeight / 2f, textWidth, buttonHeight);
        string heading = (managed ? "SR_AssignHeading" : "SR_OptionalHeading").Translate();
        string intro = (managed ? "SR_Assigned" : "SR_OptionalUs").Translate();
        float introHeight = Text.CalcHeight(intro, textWidth);
        float introTop = button.y - 22f - introHeight;
        using (new TextBlock(GameFont.Medium, managed ? Gold : Color.white))
        {
            float headingHeight = Text.CalcHeight(heading, textWidth);
            Widgets.Label(new Rect(left, introTop - 10f - headingHeight, textWidth, headingHeight), heading);
        }
        using (new TextBlock(managed ? Muted : Color.white))
            Widgets.Label(new Rect(left, introTop, textWidth, introHeight), intro);

        float y = button.yMax + 22f;
        if (managed)
        {
            Step(left, ref y, textWidth, "1", "SR_Search".Translate("SR_Title".Translate().Colorize(Gold)));
            Step(left, ref y, textWidth, "2", "SR_Assign".Translate("SR_AssignButton".Translate().Colorize(Gold)));
            float footer = panel.yMax + 14f;
            using (new TextBlock(unavailable ? Gold : Muted))
                Widgets.Label(area.x, ref footer, area.width, (unavailable ? "SR_Unavailable" : "SR_Restore").Translate());
        }
        else
        {
            using (new TextBlock(Muted))
                Widgets.Label(left, ref y, textWidth, "SR_AfterInstall".Translate());
        }

        if (managed)
        {
            using (new TextBlock(GameFont.Medium))
                return Widgets.ButtonText(button, "SR_OpenUs".Translate());
        }

        // Workshop discovery is optional. Keep its hit area without competing with the active switch.
        string search = "SR_FindUs".Translate();
        float margin = Mathf.Max(0f, (button.width - Text.CalcSize(search).x) / 2f);
        using (new TextBlock(GameFont.Small))
            return Widgets.ButtonTextSubtle(button, search, textLeftMargin: margin);
    }

    private static void DrawStatus(Rect header, ref bool enabled, bool managed)
    {
        if (managed)
        {
            // The saved standalone value is unknown here. A red X would imply that voices are off.
            string label = "SR_StandaloneSwitch".Translate();
            float width = Text.CalcSize(label).x + 40f;
            var toggle = new Rect(header.xMax - width, header.y, width, header.height);
            using (new TextBlock(Muted))
                Widgets.CheckboxLabeled(toggle, label, ref enabled, disabled: true, texUnchecked: Widgets.CheckboxPartialTex);
            header.xMax = toggle.x - 16f;
            using (new TextBlock(GameFont.Medium, TextAnchor.MiddleLeft))
                Widgets.Label(header, "SR_Managed".Translate());
            return;
        }

        var active = new Rect(header.x, header.y, header.width, 32f);
        using (new TextBlock(GameFont.Medium, Gold))
            Widgets.CheckboxLabeled(active, "SR_EnableVoice".Translate(), ref enabled);
        using (new TextBlock(enabled ? Muted : Gold))
            Widgets.Label(new Rect(header.x, active.yMax, header.width, header.height - active.height),
                (enabled ? "SR_StandaloneOn" : "SR_StandaloneOff").Translate());
    }

    private static void Step(float left, ref float y, float width, string number, TaggedString text)
    {
        const float indent = 30f;
        float height = Mathf.Max(28f, Text.CalcHeight(text, width - indent));
        using (new TextBlock(TextAnchor.MiddleLeft, Muted))
            Widgets.Label(new Rect(left, y, indent, height), number + ".");
        // Keep TaggedString through drawing so the highlighted term survives.
        using (new TextBlock(TextAnchor.MiddleLeft))
            Widgets.Label(new Rect(left + indent, y, width - indent, height), text);
        y += height + 6f;
    }
}
