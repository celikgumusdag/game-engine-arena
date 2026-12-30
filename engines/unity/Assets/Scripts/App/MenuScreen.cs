using System.Collections;
using UnityEngine;

public sealed class MenuScreen : MonoBehaviour
{
    void Start()
    {
        var theme = Look.Theme;
        Look.AddLabel(transform, 360, 129, "Tic Tac Toe", theme.text.title, theme.colors.text, 1, Look.Bold);
        Look.AddLabel(transform, 360, 189, "Unity " + Bench.EngineVersion, theme.text.small, theme.colors.muted, 1);
        AddMode(250, "Two players", Mode.TwoPlayers);
        AddMode(342, "Easy", Mode.Easy);
        AddMode(434, "Hard", Mode.Hard);
        Look.AddButton(transform, new Rect(180, 556, 360, 76), "Stress test", () => Arena.Open<StressScreen>());
        if (Bench.IsReady) StartCoroutine(ReportReady());
    }

    void AddMode(float y, string text, Mode mode) =>
        Look.AddButton(transform, new Rect(180, y, 360, 76), text, () => Arena.Open<BoardScreen>().Begin(mode));

    IEnumerator ReportReady()
    {
        yield return new WaitForEndOfFrame();
        Bench.Save("ready");
    }
}
