using UnityEngine;

/// <summary>One mark of the stress test, with its own speed and spin.</summary>
public sealed class Mark : MonoBehaviour
{
    Vector2 speed;
    float spin;

    public void Prepare(Theme.Stress settings)
    {
        transform.localPosition = new Vector3(Random.Range(-Arena.Edge.x, Arena.Edge.x), Random.Range(-Arena.Edge.y, Arena.Edge.y));
        var direction = Random.Range(0, 2 * Mathf.PI);
        speed = new Vector2(Mathf.Cos(direction), Mathf.Sin(direction)) * Random.Range(settings.speed[0], settings.speed[1]);
        spin = Random.Range(settings.spin[0], settings.spin[1]);
    }

    void Update()
    {
        var place = transform.localPosition + (Vector3)speed * Time.deltaTime;
        // Turn toward the inside instead of flipping, so that a mark never sticks to an edge.
        if (Mathf.Abs(place.x) > Arena.Edge.x) speed.x = -Mathf.Sign(place.x) * Mathf.Abs(speed.x);
        if (Mathf.Abs(place.y) > Arena.Edge.y) speed.y = -Mathf.Sign(place.y) * Mathf.Abs(speed.y);
        transform.localPosition = place;
        transform.Rotate(0, 0, spin * Time.deltaTime);
    }
}
