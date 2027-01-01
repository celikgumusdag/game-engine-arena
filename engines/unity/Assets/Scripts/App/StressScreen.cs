using System.Collections.Generic;
using UnityEngine;

/// <summary>Adds moving, spinning marks until frames take too long. Every mark is an object of its own.</summary>
public sealed class StressScreen : MonoBehaviour
{
    readonly List<int> scores = new List<int>();
    StressMeter meter;
    Label status;
    Transform marks;
    int shown;

    void Start()
    {
        var theme = Look.Theme;
        // The panel stays at the top of the window, whatever its shape.
        var top = theme.block / 2 - Arena.Edge.y;
        Look.AddBox(transform, new Rect(120, top + 16, 480, 72), theme.colors.cell, 10);
        status = Look.AddLabel(transform, 360, top + 52, "", theme.text.button, theme.colors.text, 11);
        if (!Bench.IsStress)
        {
            Look.AddButton(transform, new Rect(234, 632, 252, 64), "Menu", () => Arena.Open<MenuScreen>());
        }
        StartRun();
    }

    void StartRun()
    {
        if (marks != null) Destroy(marks.gameObject);
        marks = Look.Add(transform, "Marks", Vector3.zero).transform;
        shown = 0;
        Random.InitState(scores.Count + 1);
        var settings = Look.Theme.stress;
        meter = new StressMeter(settings.start, settings.growth, settings.warmup, settings.step, settings.limit, settings.tries);
        AddMarks();
    }

    void AddMarks()
    {
        var settings = Look.Theme.stress;
        for (; shown < meter.Count; shown++)
        {
            var player = shown % 2 == 0 ? Cell.X : Cell.O;
            Look.AddMark(marks, player, Vector3.zero, settings.size, 1).gameObject.AddComponent<Mark>().Prepare(settings);
        }
        var steps = meter.Fps.Count;
        status.Text = shown + " marks" + (steps > 0 ? ", " + meter.Fps[steps - 1] + " fps" : "");
    }

    void Update()
    {
        if (Input.GetKeyDown(KeyCode.Escape) && !Bench.IsStress) Arena.Open<MenuScreen>();
        if (meter.Done) return;
        meter.AddFrame(Time.unscaledDeltaTime * 1000.0);
        if (!meter.Done)
        {
            if (shown < meter.Count) AddMarks();
            return;
        }
        scores.Add(meter.Score);
        status.Text = "Score: " + meter.Score + ", " + meter.Fps[meter.Fps.Count - 1] + " fps at " + meter.Count;
        if (!Bench.IsStress) return;
        if (scores.Count < Look.Theme.stress.runs)
        {
            StartRun();
            return;
        }
        Bench.Save("stress", scores.ToArray(), meter);
        Application.Quit();
    }
}
