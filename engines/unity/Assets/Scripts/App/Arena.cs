using UnityEngine;

/// <summary>Starts the game without a prepared scene, keeps the camera in shape and switches screens.</summary>
public sealed class Arena : MonoBehaviour
{
    static Arena instance;
    Camera view;
    GameObject screen;

    /// <summary>Screen pixels per pixel of the look.</summary>
    public static float PixelsPerUnit { get; private set; } = 1;

    /// <summary>Half of the visible world.</summary>
    public static Vector2 Edge { get; private set; }

    public static Vector2 Pointer => instance.view.ScreenToWorldPoint(Input.mousePosition);

    [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
    static void Begin() => new GameObject("Arena").AddComponent<Arena>();

    /// <summary>Replaces the screen that is open.</summary>
    public static T Open<T>() where T : MonoBehaviour
    {
        if (instance.screen != null) Destroy(instance.screen);
        instance.screen = new GameObject(typeof(T).Name);
        return instance.screen.AddComponent<T>();
    }

    void Awake()
    {
        instance = this;
        Look.Load();
        // The same conditions as in the other engines: at most 60 frames per second, without waiting for the screen.
        QualitySettings.vSyncCount = 0;
        Application.targetFrameRate = Look.Theme.stress.fps;
        Application.runInBackground = true;

        view = new GameObject("View").AddComponent<Camera>();
        view.transform.position = Vector3.back * 10;
        view.orthographic = true;
        view.clearFlags = CameraClearFlags.SolidColor;
        view.backgroundColor = Look.Color(Look.Theme.colors.background);
        FitView();

        if (Bench.IsStress) Open<StressScreen>();
        else Open<MenuScreen>();
    }

    void Update() => FitView();

    /// <summary>Shows the 720x720 square in the middle, as large as the window allows.</summary>
    void FitView()
    {
        PixelsPerUnit = Mathf.Min(Screen.width, Screen.height) / Look.Theme.block;
        Edge = new Vector2(Screen.width, Screen.height) / PixelsPerUnit / 2;
        view.orthographicSize = Edge.y;
    }
}
