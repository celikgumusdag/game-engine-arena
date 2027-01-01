# Unity version

Built and played on GitHub by the workflow **Unity**, for Windows, Linux and browsers. It needs only a free Unity account: see [Building Unity and Unreal Engine on GitHub](../../README.md#building-unity-and-unreal-engine-on-github).

## Run and measure

Install Unity 6000.7.1f1 with the modules "Windows Build Support" and "Web Build Support", open `engines/unity`, and press Play. To measure, from the root of the repository:

```powershell
.\bench\measure.ps1 unity -Results results\devices\my-pc -Command 'C:\Program Files\Unity\Hub\Editor\6000.7.1f1\Editor\Unity.exe'
```

## Test the rules

```bash
dotnet run --project engines/unity/Tests~/Logic -- shared/rules-cases.json
```
