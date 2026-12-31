using System.IO;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;

/// <summary>Builds the game from the command line: -executeMethod Builder.Windows or Builder.Web.</summary>
public static class Builder
{
    const string Scene = "Assets/Main.unity";

    [MenuItem("Game Engine Arena/Build for Windows")]
    public static void Windows() => Build(BuildTarget.StandaloneWindows64, "windows/game-engine-arena-unity.exe");

    [MenuItem("Game Engine Arena/Build for Linux")]
    public static void Linux() => Build(BuildTarget.StandaloneLinux64, "linux/game-engine-arena-unity");

    [MenuItem("Game Engine Arena/Build for browsers")]
    public static void Web()
    {
        PlayerSettings.WebGL.template = "PROJECT:Arena";
        // Works on servers that do not announce compressed files, such as GitHub Pages.
        PlayerSettings.WebGL.decompressionFallback = true;
        Build(BuildTarget.WebGL, "web");
    }

    static void Build(BuildTarget target, string output)
    {
        PlayerSettings.fullScreenMode = FullScreenMode.Windowed;
        PlayerSettings.resizableWindow = true;
        PlayerSettings.SplashScreen.backgroundColor = new Color32(0x14, 0x1a, 0x2e, 0xff);
        // The game makes everything itself, so its scene is empty.
        EditorSceneManager.SaveScene(EditorSceneManager.NewScene(NewSceneSetup.EmptyScene), Scene);

        var path = Path.GetFullPath(Path.Combine(Application.dataPath, "../../../build/unity", output));
        var report = BuildPipeline.BuildPlayer(new[] { Scene }, path, target, BuildOptions.None);
        if (report.summary.result == BuildResult.Succeeded) return;
        if (Application.isBatchMode) EditorApplication.Exit(1);
        else Debug.LogError("The build failed.");
    }
}
