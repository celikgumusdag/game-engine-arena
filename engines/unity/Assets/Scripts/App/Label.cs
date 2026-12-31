using UnityEngine;

/// <summary>Text that stays sharp: the font is drawn at the size it has on screen.</summary>
public sealed class Label : MonoBehaviour
{
    TextMesh mesh;
    float size;
    int shownSize;

    public string Text
    {
        set => mesh.text = value;
    }

    public void Show(string text, Font font, float pixels, Color color, int order)
    {
        mesh = gameObject.AddComponent<TextMesh>();
        mesh.font = font;
        mesh.text = text;
        mesh.color = color;
        mesh.anchor = TextAnchor.MiddleCenter;
        mesh.alignment = TextAlignment.Center;
        var renderer = GetComponent<MeshRenderer>();
        renderer.sharedMaterial = font.material;
        renderer.sortingOrder = order;
        size = pixels;
        Fit();
    }

    void Update() => Fit();

    void Fit()
    {
        var onScreen = Mathf.Max(1, Mathf.RoundToInt(size * Arena.PixelsPerUnit));
        if (onScreen == shownSize) return;
        shownSize = onScreen;
        mesh.fontSize = onScreen;
        // A text mesh is a tenth of its font size in world units.
        mesh.characterSize = 10 * size / onScreen;
    }
}
