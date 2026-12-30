using UnrealBuildTool;

public class GameEngineArenaTarget : TargetRules
{
	public GameEngineArenaTarget(TargetInfo Target) : base(Target)
	{
		Type = TargetType.Game;
		DefaultBuildSettings = BuildSettingsVersion.Latest;
		IncludeOrderVersion = EngineIncludeOrderVersion.Latest;
		ExtraModuleNames.Add("GameEngineArena");
	}
}
