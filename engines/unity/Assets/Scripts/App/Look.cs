using System;
using UnityEngine;

/// <summary>
/// Loads the shared look and makes the things on screen with it. Places are pixels of the 720x720
/// square, counted from its top left. One pixel is one unit in the world.
/// </summary>
public static class Look
{
    public static Theme Theme { get; private set; }
    public static Sprite X { get; private set; }
    public static Sprite O { get; private set; }
    public static Font Medium { get; private set; }
    public static Font Bold { get; private set; }
    static Sprite box;

    public static void Load()
    {
        Theme = JsonUtility.FromJson<Theme>(Resources.Load<TextAsset>("theme").text);
        X = LoadSprite("x", 0);
        O = LoadSprite("o", 0);
        box = LoadSprite("box", Theme.board.radius);
        Medium = Resources.Load<Font>("Rubik-Medium");
        Bold = Resources.Load<Font>("Rubik-Bold");
    }

    static Sprite LoadSprite(string name, float border)
    {
        var texture = Resources.Load<Texture2D>(name);
        var area = new Rect(0, 0, texture.width, texture.height);
        return Sprite.Create(texture, area, Vector2.one / 2, 1, 0, SpriteMeshType.FullRect, Vector4.one * border);
    }

    public static Color Color(string hex)
    {
        ColorUtility.TryParseHtmlString(hex, out var color);
        return color;
    }

    public static Vector3 Place(float x, float y) => new Vector3(x - Theme.block / 2, Theme.block / 2 - y);

    public static GameObject Add(Transform parent, string name, Vector3 position)
    {
        var item = new GameObject(name);
        item.transform.SetParent(parent, false);
        item.transform.localPosition = position;
        return item;
    }

    public static SpriteRenderer AddBox(Transform parent, Rect area, string color, int order)
    {
        var renderer = Add(parent, "Box", Place(area.center.x, area.center.y)).AddComponent<SpriteRenderer>();
        renderer.sprite = box;
        renderer.drawMode = SpriteDrawMode.Sliced;
        renderer.size = area.size;
        renderer.color = Color(color);
        renderer.sortingOrder = order;
        return renderer;
    }

    public static SpriteRenderer AddMark(Transform parent, Cell player, Vector3 position, float size, int order)
    {
        var renderer = Add(parent, "Mark", position).AddComponent<SpriteRenderer>();
        renderer.sprite = player == Cell.X ? X : O;
        renderer.transform.localScale = Vector3.one * (size / renderer.sprite.rect.width);
        renderer.sortingOrder = order;
        return renderer;
    }

    /// <summary>Text around its middle.</summary>
    public static Label AddLabel(Transform parent, float x, float y, string text, float size, string color, int order, Font font = null)
    {
        var label = Add(parent, "Label", Place(x, y)).AddComponent<Label>();
        label.Show(text, font != null ? font : Medium, size, Color(color), order);
        return label;
    }

    public static PushButton AddButton(Transform parent, Rect area, string text, Action pressed, int order = 10)
    {
        var button = AddArea(parent, area, "button", "buttonHover", pressed, order);
        AddLabel(parent, area.center.x, area.center.y, text, Theme.text.button, Theme.colors.text, order + 1);
        return button;
    }

    /// <summary>A box that can be pressed: a button without its text, or a cell of the board.</summary>
    public static PushButton AddArea(Transform parent, Rect area, string color, string hoverColor, Action pressed, int order)
    {
        var colors = Theme.colors;
        var isButton = color == "button";
        var renderer = AddBox(parent, area, isButton ? colors.button : colors.cell, order);
        var button = renderer.gameObject.AddComponent<PushButton>();
        button.Prepare(renderer, area.size, Color(isButton ? colors.button : colors.cell),
            Color(hoverColor == "buttonHover" ? colors.buttonHover : colors.cellHover), pressed);
        return button;
    }
}
