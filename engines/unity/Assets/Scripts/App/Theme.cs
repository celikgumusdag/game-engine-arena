using System;

/// <summary>The contents of theme.json, which every engine shares. The names match the file.</summary>
[Serializable]
public sealed class Theme
{
    public float block;
    public int[] window;
    public Colors colors;
    public BoardLayout board;
    public TextSizes text;
    public Times time;
    public Stress stress;

    [Serializable]
    public sealed class Colors
    {
        public string background, cell, cellHover, text, muted, x, o, line, button, buttonHover;
    }

    [Serializable]
    public sealed class BoardLayout
    {
        public float x, y, cell, gap, radius, mark, line;
    }

    [Serializable]
    public sealed class TextSizes
    {
        public float title, status, button, small;
    }

    /// <summary>In milliseconds.</summary>
    [Serializable]
    public sealed class Times
    {
        public float mark, line, computer;
    }

    [Serializable]
    public sealed class Stress
    {
        public int start, runs, fps, tries;
        public float growth, warmup, step, limit, size;
        public float[] speed, spin;
    }
}
