using UnityEngine;
using Verse;

namespace SqueakyRatkin;

// Compiled into each mutually exclusive 1.7 host. Navigation stays with the caller.
internal static class VoiceSettingsView
{
    private const float FingerY = 0.515f; // Fingertip in RottyPointing, measured from the top.
    private static Texture2D? rotty;

    public static bool Draw(Rect area, ref bool enabled, bool managed, bool unavailable = false)
    {
        var toggle = new Rect(area.x, area.y, area.width, 30f);
        Widgets.CheckboxLabeled(toggle, (managed ? "SR_StandaloneSwitch" : "SR_EnableVoice").Translate(),
            ref enabled, disabled: managed);
        const float headerSpace = 48f;
        if (managed)
            Widgets.Label(new Rect(area.x, toggle.yMax, area.width, headerSpace), "SR_Managed".Translate());

        if (rotty == null)
            rotty = ContentFinder<Texture2D>.Get("UI/SqueakyRatkin/RottyPointing", reportFailure: false);

        // Leave room above the ears. The cropped right and bottom edges meet the frame.
        const float headroom = 14f;
        float center = area.center.y;
        float maxHeight = (center - toggle.yMax - headerSpace - headroom) / FingerY;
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
        string intro = (managed ? "SR_Assign" : "SR_OptionalUs").Translate();
        float introHeight = Text.CalcHeight(intro, textWidth);
        Widgets.Label(new Rect(left, button.y - 18f - introHeight, textWidth, introHeight), intro);

        float y = button.yMax + 18f;
        if (unavailable)
            Widgets.Label(left, ref y, textWidth, "SR_Unavailable".Translate());
        Widgets.Label(left, ref y, textWidth, (managed ? "SR_Restore" : "SR_Assign").Translate());

        GameFont previous = Text.Font;
        try
        {
            Text.Font = GameFont.Medium;
            return Widgets.ButtonText(button, (managed ? "SR_OpenUs" : "SR_FindUs").Translate());
        }
        finally
        {
            Text.Font = previous;
        }
    }
}
