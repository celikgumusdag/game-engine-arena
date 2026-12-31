using UnrealBuildTool;

public class GameEngineArenaEditorTarget : TargetRules
{
	public GameEngineArenaEditorTarget(TargetInfo Target) : base(Target)
	{
		Type = TargetType.Editor;
		DefaultBuildSettings = BuildSettingsVersion.Latest;
		IncludeOrderVersion = EngineIncludeOrderVersion.Latest;
		ExtraModuleNames.Add("GameEngineArena");
	}
}
