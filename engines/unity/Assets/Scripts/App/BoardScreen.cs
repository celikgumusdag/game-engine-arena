using System.Collections;
using UnityEngine;

/// <summary>The board. Match holds the rules; this screen shows them and passes on what is pressed.</summary>
public sealed class BoardScreen : MonoBehaviour
{
    Match match;
    Label status;
    Transform marks;

    public void Begin(Mode mode)
    {
        match = new Match(mode);
        var theme = Look.Theme;
        status = Look.AddLabel(transform, 360, 47, "", theme.text.status, theme.colors.text, 1);
        for (var i = 0; i < 9; i++)
        {
            var cell = i;
            Look.AddArea(transform, Area(i), "cell", "cellHover", () => Press(cell), 1);
        }
        Look.AddButton(transform, new Rect(100, 632, 252, 64), "Menu", () => Arena.Open<MenuScreen>());
        Look.AddButton(transform, new Rect(368, 632, 252, 64), "Play again", Restart);
        Restart();
    }

    static Rect Area(int cell)
    {
        var board = Look.Theme.board;
        var pitch = board.cell + board.gap;
        return new Rect(board.x + cell % 3 * pitch, board.y + cell / 3 * pitch, board.cell, board.cell);
    }

    static Vector3 Center(int cell) => Look.Place(Area(cell).center.x, Area(cell).center.y);

    void Update()
    {
        if (Input.GetKeyDown(KeyCode.Escape)) Arena.Open<MenuScreen>();
        for (var i = 0; i < 9; i++)
        {
            if (Input.GetKeyDown(KeyCode.Alpha1 + i)) Press(i);
        }
    }

    void Restart()
    {
        // Also drops a computer move that was still waiting.
        StopAllCoroutines();
        if (marks != null) Destroy(marks.gameObject);
        marks = Look.Add(transform, "Marks", Vector3.zero).transform;
        match.Restart();
        status.Text = match.Status;
    }

    void Press(int cell)
    {
        if (!match.Play(cell)) return;
        ShowMove(cell);
        if (match.IsComputerTurn) StartCoroutine(Answer());
    }

    IEnumerator Answer()
    {
        yield return new WaitForSeconds(Look.Theme.time.computer / 1000);
        ShowMove(match.PlayComputer());
    }

    void ShowMove(int cell)
    {
        status.Text = match.Status;
        StartCoroutine(GrowMark(cell));
        if (match.Line != null) StartCoroutine(GrowLine(Center(match.Line[0]), Center(match.Line[2])));
    }

    IEnumerator GrowMark(int cell)
    {
        var mark = Look.AddMark(marks, match.Board[cell], Center(cell), Look.Theme.board.mark, 3).transform;
        var full = mark.localScale;
        for (var time = 0f; time < 1; time += Time.deltaTime * 1000 / Look.Theme.time.mark)
        {
            // Grows a little too far and comes back.
            var left = 1 - time;
            mark.localScale = full * (1 - 2.7f * left * left * left + 1.7f * left * left);
            yield return null;
        }
        mark.localScale = full;
    }

    IEnumerator GrowLine(Vector3 from, Vector3 to)
    {
        var theme = Look.Theme;
        var line = Look.Add(marks, "Line", Vector3.zero).AddComponent<LineRenderer>();
        line.sharedMaterial = marks.GetComponentInChildren<SpriteRenderer>().sharedMaterial;
        line.startColor = line.endColor = Look.Color(theme.colors.line);
        line.widthMultiplier = theme.board.line;
        line.numCapVertices = 8;
        line.sortingOrder = 4;
        for (var time = 0f; time < 1; time += Time.deltaTime * 1000 / theme.time.line)
        {
            line.SetPositions(new[] { from, Vector3.Lerp(from, to, time) });
            yield return null;
        }
        line.SetPositions(new[] { from, to });
    }
}
