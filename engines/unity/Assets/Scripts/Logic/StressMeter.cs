using System;
using System.Collections.Generic;

/// <summary>Decides how many marks the stress test shows, from the time each frame takes.</summary>
public sealed class StressMeter
{
    readonly double growth, step, limit;
    readonly List<double> frames = new List<double>();
    // Milliseconds left in which the scene may still be loading.
    double warmup;
    // A step that fails is repeated, because a hiccup of the computer is not the limit of the engine.
    readonly int tries;
    int failed;

    public int Count { get; private set; }
    public int Score { get; private set; }
    public bool Done { get; private set; }
    public double Elapsed { get; private set; }
    /// <summary>The number of marks of every finished step, and the frames per second it reached.</summary>
    public List<int> Counts { get; } = new List<int>();
    public List<int> Fps { get; } = new List<int>();

    public StressMeter(int start, double growth, double warmup, double step, double limit, int tries)
    {
        Count = start;
        this.growth = growth;
        this.warmup = warmup;
        this.step = step;
        this.limit = limit;
        this.tries = tries;
    }

    public void AddFrame(double ms)
    {
        if (Done) return;
        if (warmup > 0)
        {
            warmup -= ms;
            return;
        }
        frames.Add(ms);
        Elapsed += ms;
        if (Elapsed < step) return;
        frames.Sort();
        var slowestAllowed = frames[(int)Math.Ceiling(frames.Count * 0.95) - 1];
        var reached = (int)Math.Round(frames.Count * 1000 / Elapsed);
        frames.Clear();
        Elapsed = 0;
        if (slowestAllowed >= limit && ++failed < tries) return;
        Counts.Add(Count);
        Fps.Add(reached);
        if (slowestAllowed >= limit)
        {
            Done = true;
            return;
        }
        failed = 0;
        Score = Count;
        Count = (int)Math.Ceiling(Count * growth);
    }
}
