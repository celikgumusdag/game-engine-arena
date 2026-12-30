# Unity version

Written without a Unity license: the rules are tested and the scripts compile against the API of Unity 2021.3, but the game has never run.

## Get the license on Windows

1. Install Unity Hub and sign in.
2. Open **Preferences > Licenses > Add > Get a free personal license**.
3. Open `C:\ProgramData\Unity\Unity_lic.ulf` in Notepad and copy everything. The folder may be hidden.
4. In the repository, open **Settings > Secrets and variables > Actions** and create three secrets:
   - `UNITY_LICENSE`: what you copied
   - `UNITY_EMAIL` and `UNITY_PASSWORD`: your Unity account

From then on, the **Unity** workflow builds the Windows and browser versions. For the first time, open its latest run on the Actions page and choose **Re-run all jobs**.

## Run and measure

Install Unity 6000.7.1f1 with the modules "Windows Build Support" and "Web Build Support", open `engines/unity`, and press Play. To measure, from the root of the repository:

```powershell
.\bench\measure.ps1 unity -Command 'C:\Program Files\Unity\Hub\Editor\6000.7.1f1\Editor\Unity.exe'
```

## Test the rules

```bash
dotnet run --project engines/unity/Tests~/Logic -- shared/rules-cases.json
```
