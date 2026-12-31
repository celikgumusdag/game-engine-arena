using System;
using System.IO;
using UnityEngine;

/// <summary>
/// Talks to the measuring script through two environment variables:
/// ARENA_MODE is "ready" to write ready.json once the menu is on screen, or "stress" to run the
/// stress test, write stress.json and quit. ARENA_OUTPUT is the folder for those files.
/// </summary>
public static class Bench
{
    [Serializable]
    sealed class Result
    {
        public string engine;
        public int[] scores;
        public int[] counts;
        public int[] fps;
    }

    static readonly string Mode = Environment.GetEnvironmentVariable("ARENA_MODE");

    public static bool IsReady => Mode == "ready";
    public static bool IsStress => Mode == "stress";

    /// <summary>Unity 6.7 calls itself 6000.7.1f1.</summary>
    public static string EngineVersion
    {
        get
        {
            var parts = Application.unityVersion.Split('.');
            return int.Parse(parts[0]) / 1000 + "." + parts[1];
        }
    }

    public static void Save(string name, int[] scores = null, StressMeter lastRun = null)
    {
        var result = new Result { engine = EngineVersion, scores = scores, counts = lastRun?.Counts.ToArray(), fps = lastRun?.Fps.ToArray() };
        // Written under another name first, so that nobody reads half a file.
        var path = Path.Combine(Environment.GetEnvironmentVariable("ARENA_OUTPUT"), name + ".json");
        File.WriteAllText(path + ".tmp", JsonUtility.ToJson(result));
        File.Delete(path);
        File.Move(path + ".tmp", path);
    }
}
