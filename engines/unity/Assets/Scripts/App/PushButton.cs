using System;
using UnityEngine;

/// <summary>A box that lights up under the pointer and can be pressed.</summary>
public sealed class PushButton : MonoBehaviour
{
    SpriteRenderer box;
    Vector2 size;
    Color normal, hover;
    Action pressed;

    public void Prepare(SpriteRenderer renderer, Vector2 area, Color normalColor, Color hoverColor, Action action)
    {
        box = renderer;
        size = area;
        normal = normalColor;
        hover = hoverColor;
        pressed = action;
    }

    void Update()
    {
        var offset = Arena.Pointer - (Vector2)transform.position;
        var inside = Mathf.Abs(offset.x) <= size.x / 2 && Mathf.Abs(offset.y) <= size.y / 2;
        box.color = inside ? hover : normal;
        if (inside && Input.GetMouseButtonDown(0)) pressed();
    }
}
